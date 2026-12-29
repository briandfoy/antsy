use utf8;
use Test::More;

my $class = 'Antsy';
BAIL_OUT( "Bail out! $class did not compile\n" ) unless use_ok( $class );

my %tags = (
	text_color_request     => 'text',
	text_get_color         => 'text',
	text_contrasting_color => 'text',
	text_is_dark           => 'text',
	text_is_light          => 'text',
	bg_color_request       => 'bg',
	bg_get_color           => 'bg',
	bg_contrasting_color   => 'bg',
	bg_is_dark             => 'bg',
	bg_is_light            => 'bg',
	is_dark_background     => 'bg',
	luminance              => 'color',
	contrast_ratio         => 'color',
	readable_color         => 'color',
	palette_color_request  => 'color',
	palette_get_color      => 'color',
	);

my @black  = (   0,   0,   0 );
my @white  = ( 255, 255, 255 );
my @yellow = ( 255, 255,   0 );

my $black_text = "\e[38;2;0;0;0m";
my $white_text = "\e[38;2;255;255;255m";
my $black_bg   = "\e[48;2;0;0;0m";
my $white_bg   = "\e[48;2;255;255;255m";

subtest 'exports' => sub {
	my %exportable = map { $_ => 1 } @Antsy::EXPORT_OK;
	foreach my $name ( sort keys %tags ) {
		ok( defined &{"${class}::$name"}, "$name is defined" );
		ok( $exportable{$name}, "$name is in \@EXPORT_OK" );
		foreach my $tag ( 'all', $tags{$name} ) {
			my $count = grep { $_ eq $name } ( $Antsy::EXPORT_TAGS{$tag} // [] )->@*;
			is( $count, 1, "$name is in :$tag once" );
			}
		}
	};

subtest 'requests' => sub {
	is( Antsy::text_color_request(), "\e]10;?\a", 'text_color_request is OSC 10' );
	is( Antsy::bg_color_request(),   "\e]11;?\a", 'bg_color_request is OSC 11' );
	};

subtest 'reply parser' => sub {
	my $parse = \&Antsy::_parse_color_report;

	my @good = (
		# LABEL                   NUMBER  REPLY                                RGB
		[ '4 digits, BEL',        10, "\e]10;rgb:ffff/8c8c/0000\a",          [ 255, 140, 0 ] ],
		[ '4 digits, ESC \\',     11, "\e]11;rgb:ffff/8c8c/0000\e\\",        [ 255, 140, 0 ] ],
		[ '2 digits',             10, "\e]10;rgb:ff/8c/00\a",                [ 255, 140, 0 ] ],
		[ 'uppercase',            10, "\e]10;rgb:FFFF/8C8C/0000\a",          [ 255, 140, 0 ] ],
		[ 'rounds',               10, "\e]10;rgb:0080/0081/7fff\a",          [ 0, 1, 127 ] ],
		[ 'junk before it',       10, "junk\e]10;rgb:ff/8c/00\a",            [ 255, 140, 0 ] ],
		);
	foreach my $row ( @good ) {
		my( $label, $n, $reply, $rgb ) = @$row;
		is_deeply( [ $parse->( $n, $reply ) ], $rgb, $label );
		}

	my @bad = (
		[ 'no reply',             10, ''                              ],
		[ 'cut off',              10, "\e]10;rgb:ffff/8c8c/00"        ],
		[ 'no terminator',        10, "\e]10;rgb:ffff/8c8c/0000"      ],
		[ 'the other color',      10, "\e]11;rgb:ffff/8c8c/0000\a"    ],
		[ 'not hex',              10, "\e]10;rgb:gggg/8c8c/0000\a"    ],
		);
	foreach my $row ( @bad ) {
		my( $label, $n, $reply ) = @$row;
		is_deeply( [ $parse->( $n, $reply ) ], [], "$label returns the empty list" );
		}
	};

# Stand in for the terminal: record each query, and answer with the next
# reply, or with nothing if there isn't one. The module remembers what
# it learns, so the order of these subtests matters.
my( @asked, @replies );
{
no warnings qw(redefine once);
*Antsy::_ask_terminal = sub { push @asked, $_[0]; shift( @replies ) // '' };
}

subtest 'a silent terminal' => sub {
	@asked = @replies = ();

	is( Antsy::text_contrasting_color(), '', 'text_contrasting_color returns the empty string' );
	is_deeply( \@asked, [ "\e]11;?\a" ], 'it asked for only the background color' );

	is( Antsy::text_contrasting_color(), '', 'a second call returns the empty string' );
	foreach my $name ( qw( bg_is_dark bg_is_light is_dark_background ) ) {
		is_deeply( [ $class->can( $name )->() ], [], "$name returns the empty list" );
		}
	is( scalar @asked, 1, 'none of those asked again' );

	is( Antsy::bg_contrasting_color(), '', 'bg_contrasting_color returns the empty string' );
	is_deeply( [ $class->can( $_ )->() ], [], "$_ returns the empty list" )
		for qw( text_is_dark text_is_light );
	is_deeply( \@asked, [ "\e]11;?\a", "\e]10;?\a" ], 'the text color was asked for once' );
	};

subtest 'the background color' => sub {
	@asked = ();
	@replies = ( "\e]11;rgb:ffff/ffff/ffff\a", "\e]11;rgb:0000/0000/0000\a" );

	is_deeply( [ Antsy::bg_get_color() ], \@white, 'bg_get_color returns the color' );
	is( Antsy::text_contrasting_color(), $black_text, 'black text on white' );
	is( Antsy::bg_is_dark(),         0, 'white is not dark' );
	is( Antsy::is_dark_background(), 0, 'is_dark_background agrees' );
	is( Antsy::bg_is_light(),        1, 'white is light' );
	is( scalar @asked, 1, 'only bg_get_color asked' );

	is_deeply( [ Antsy::bg_get_color() ], \@black, 'bg_get_color asks again' );
	is( Antsy::text_contrasting_color(), $white_text, 'white text on black' );
	is( Antsy::bg_is_dark(),         1, 'black is dark' );
	is( Antsy::is_dark_background(), 1, 'is_dark_background agrees' );
	is( Antsy::bg_is_light(),        0, 'black is not light' );

	is_deeply( [ Antsy::bg_get_color() ], [], 'a refresh with no answer returns the empty list' );
	is( Antsy::text_contrasting_color(), $white_text, 'but the last color is still remembered' );
	is( scalar @asked, 3, 'only the bg_get_color calls asked' );
	};

subtest 'the text color' => sub {
	@asked = ();
	@replies = ( "\e]10;rgb:ffff/ffff/ffff\a", "\e]10;rgb:0000/0000/0000\a" );

	is_deeply( [ Antsy::text_get_color() ], \@white, 'text_get_color returns the color' );
	is( Antsy::bg_contrasting_color(), $black_bg, 'black behind white text' );
	is( Antsy::text_is_dark(),  0, 'white is not dark' );
	is( Antsy::text_is_light(), 1, 'white is light' );

	is_deeply( [ Antsy::text_get_color() ], \@black, 'text_get_color asks again' );
	is( Antsy::bg_contrasting_color(), $white_bg, 'white behind black text' );
	is( Antsy::text_is_dark(),  1, 'black is dark' );
	is( Antsy::text_is_light(), 0, 'black is not light' );
	is_deeply( \@asked, [ ( "\e]10;?\a" ) x 2 ], 'only the text_get_color calls asked' );
	};

subtest 'the palette colors' => sub {
	is( Antsy::palette_color_request( 0 ),   "\e]4;0;?\a",   'palette_color_request is OSC 4' );
	is( Antsy::palette_color_request( 255 ), "\e]4;255;?\a", 'the last color is 255' );

	@asked = ();
	@replies = (
		"\e]4;3;rgb:c7c7/c4c4/0000\a",
		"\e]4;3;rgb:ff/ff/00\e\\",
		"\e]4;33;rgb:0000/0000/ffff\a",
		);
	is_deeply( [ Antsy::palette_get_color( 3 ) ], [ 199, 196, 0 ], 'palette_get_color returns the color' );
	is_deeply( [ Antsy::palette_get_color( 3 ) ], \@yellow, 'palette_get_color asks again' );
	is_deeply( [ Antsy::palette_get_color( 3 ) ], [], 'the answer for another color returns the empty list' );
	is_deeply( [ Antsy::palette_get_color( 3 ) ], [], 'no answer returns the empty list' );
	is_deeply( \@asked, [ ( "\e]4;3;?\a" ) x 4 ], 'every call asked' );

	@replies = ( "\e]4;7;rgb:ffff/ffff/ffff\a" );
	is_deeply( [ Antsy::palette_get_color( '007' ) ], \@white, 'leading zeros do not matter' );

	@asked = ();
	foreach my $bad ( undef, '', -1, 256, 1.5, 'yellow', "3\n" ) {
		my $label = defined $bad ? "<$bad>" : 'undef';
		$label =~ s/\n/\\n/;
		my @warnings;
		local $SIG{__WARN__} = sub { push @warnings, @_ };
		is( Antsy::palette_color_request( $bad ), '', "palette_color_request returns the empty string for $label" );
		is_deeply( [ Antsy::palette_get_color( $bad ) ], [], "palette_get_color returns the empty list for $label" );
		is( scalar @warnings, 2, "each warns once for $label" ) or diag( @warnings );
		}
	is_deeply( \@asked, [], 'it does not ask about a bad color' );
	};

subtest 'the iTerm2 colors' => sub {
	my %numbers = (
		iterm_fg_color => -1,
		iterm_bg_color => -2,
		);
	my @no_color = ( undef, undef, undef );

	# Answer one character at a time, as a terminal does, to check that
	# the pattern recognizes the end of the reply.
	my $finished;
	no warnings qw(redefine);
	local *Antsy::_ask_terminal = sub {
		my( $query, $end ) = @_;
		push @asked, $query;
		my $reply = '';
		foreach my $char ( split //, shift( @replies ) // '' ) {
			$reply .= $char;
			return $reply if $finished = $reply =~ $end;
			}
		$reply;
		};

	foreach my $name ( sort keys %numbers ) {
		my $n    = $numbers{$name};
		my $code = $class->can( $name );
		local $ENV{TERM_PROGRAM} = 'iTerm.app';
		@asked = ();
		foreach my $end ( "\a", "\e\\" ) {
			my $label = $end eq "\a" ? 'BEL' : 'ESC \\';
			@replies = ( "\e]4;$n;rgb:ffff/8c8c/0000$end" );
			is_deeply( $code->(), [ qw( ffff 8c8c 0000 ) ], "$name reads a reply that ends with $label" );
			ok( $finished, "$name stops at $label" );
			}
		is_deeply( $code->(), \@no_color, "$name has no color if there's no answer" );
		is_deeply( \@asked, [ ( "\e]4;$n;?\a" ) x 3 ], "$name sends the right query" );

		$ENV{TERM_PROGRAM} = 'Apple_Terminal';
		my @warnings;
		local $SIG{__WARN__} = sub { push @warnings, @_ };
		is_deeply( $code->(), \@no_color, "$name has no color outside iTerm2" );
		is( scalar @asked, 3, "$name doesn't ask outside iTerm2" );
		is( scalar @warnings, 1, "$name warns once outside iTerm2" ) or diag( @warnings );
		}
	};

sub is_near {
	my( $got, $expected, $label ) = @_;
	ok( abs( $got - $expected ) < 0.001, $label ) or diag( "got $got, expected $expected" );
	}

subtest 'luminance and contrast_ratio' => sub {
	is_near( Antsy::luminance( @black ),       0,      'black' );
	is_near( Antsy::luminance( @white ),       1,      'white' );
	is_near( Antsy::luminance( 255, 0, 0 ),    0.2126, 'red' );
	is_near( Antsy::luminance( 0, 255, 0 ),    0.7152, 'green' );
	is_near( Antsy::luminance( 0, 0, 255 ),    0.0722, 'blue' );

	is_near( Antsy::contrast_ratio( \@black, \@white ),  21,    'black and white' );
	is_near( Antsy::contrast_ratio( \@white, \@black ),  21,    'the order does not matter' );
	is_near( Antsy::contrast_ratio( \@white, \@white ),  1,     'white and white' );
	is_near( Antsy::contrast_ratio( \@yellow, \@white ), 1.074, 'yellow and white' );
	};

# The hue angle in OKLCH, in degrees
sub hue {
	my( undef, $u, $v ) = Antsy::_rgb_to_oklab( @_ );
	atan2( $v, $u ) * 45 / atan2( 1, 1 );
	}

subtest 'readable_color' => sub {
	is_deeply( [ Antsy::readable_color( \@yellow, \@black ) ], \@yellow,
		'a readable color is unchanged' );

	my %colors = (
		yellow => \@yellow,
		red    => [ 255,   0,   0 ],
		green  => [   0, 255,   0 ],
		blue   => [   0,   0, 255 ],
		orange => [ 255, 140,   0 ],
		gray   => [ 128, 128, 128 ],
		);
	my %backgrounds = (
		black         => \@black,
		white         => \@white,
		'middle gray' => [ 118, 118, 118 ],
		'navy'        => [   0,   0, 128 ],
		'solarized'   => [ 253, 246, 227 ],
		);

	foreach my $bg_name ( sort keys %backgrounds ) {
		my $bg = $backgrounds{$bg_name};
		foreach my $name ( sort keys %colors ) {
			my @rgb = Antsy::readable_color( $colors{$name}, $bg );
			my $ratio = Antsy::contrast_ratio( \@rgb, $bg );
			ok( $ratio >= 4.5, "$name on $bg_name is readable" )
				or diag( "@rgb is only $ratio" );
			}
		}

	my @dark_yellow = Antsy::readable_color( \@yellow, \@white );
	ok( Antsy::contrast_ratio( \@dark_yellow, \@white ) < 4.7,
		'yellow on white is only as dark as it needs to be' ) or diag( "@dark_yellow" );
	ok( abs( hue( @dark_yellow ) - hue( @yellow ) ) < 3,
		'yellow on white keeps its hue' ) or diag( "@dark_yellow" );

	my @light_blue = Antsy::readable_color( [ 0, 0, 255 ], \@black );
	ok( Antsy::contrast_ratio( \@light_blue, \@black ) < 4.7,
		'blue on black is only as light as it needs to be' ) or diag( "@light_blue" );
	ok( abs( hue( @light_blue ) - hue( 0, 0, 255 ) ) < 3,
		'blue on black keeps its hue' ) or diag( "@light_blue" );
	};

subtest 'bad colors' => sub {
	my @calls = (
		[ 'luminance( 256, 0, 0 )',    sub { Antsy::luminance( 256, 0, 0 ) } ],
		[ 'luminance( -1, 0, 0 )',     sub { Antsy::luminance( -1, 0, 0 ) } ],
		[ 'luminance( "x", 0, 0 )',    sub { Antsy::luminance( 'x', 0, 0 ) } ],
		[ 'luminance( undef, 0, 0 )',  sub { Antsy::luminance( undef, 0, 0 ) } ],
		[ 'contrast_ratio, 2 values',  sub { Antsy::contrast_ratio( [ 1, 2 ], \@white ) } ],
		[ 'contrast_ratio, not a ref', sub { Antsy::contrast_ratio( \@white, 'red' ) } ],
		[ 'readable_color, bad color', sub { Antsy::readable_color( [ 1, 2, 300 ], \@white ) } ],
		[ 'readable_color, bad bg',    sub { Antsy::readable_color( \@white, [ 1, 2, 300 ] ) } ],
		);
	foreach my $call ( @calls ) {
		my( $label, $code ) = @$call;
		my @warnings;
		local $SIG{__WARN__} = sub { push @warnings, @_ };
		is_deeply( [ $code->() ], [], "$label returns the empty list" );
		is( scalar @warnings, 1, "$label warns once" ) or diag( @warnings );
		}
	};

done_testing();

__END__

=encoding utf8

=head1 NAME

t/color_tools.t - check Antsy's functions for finding useful colors

=head1 SYNOPSIS

	$ prove -l t/color_tools.t

=head1 DESCRIPTION

Checks the functions that ask the terminal for its colors and choose
colors that stand out: that each is exported under the right tag, that
the queries are right, and that the reply parser handles both lengths of
number, both terminators, and bad replies.

Only a real terminal can answer the queries, so the test replaces the
private function that talks to it. That shows that each color is asked
for once and remembered, that C<text_get_color> and C<bg_get_color>
refresh it, and what each function returns when there's no answer. It
doesn't test reading from a real terminal.

It checks the same way that C<palette_get_color> asks every time, and
doesn't ask about a bad color number.

It checks the same way that C<iterm_fg_color> and C<iterm_bg_color>
recognize both terminators, give up when there's no answer, and don't
ask at all outside iTerm2.

It also checks C<luminance> and C<contrast_ratio> against known values,
and that C<readable_color> reaches a contrast of 4.5:1 for several
colors and backgrounds without changing the hue.

=head1 SOURCE AVAILABILITY

This source is in GitHub:

	https://github.com/briandfoy/antsy

=head1 AUTHOR

Claude Opus 5.6 (Anthropic), author

brian d foy, C<< <briandfoy@pobox.com> >>, supervisor

=head1 COPYRIGHT AND LICENSE

Copyright © 2026-2027, brian d foy C<< <briandfoy@pobox.com> >>. All rights reserved.

You may redistribute this under the terms of the Artistic License 2.0.

=cut
