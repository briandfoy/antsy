use utf8;
use Test::More;

my $class = 'Antsy';
BAIL_OUT( "Bail out! $class did not compile\n" ) unless use_ok( $class );

my %tags = (
	text_color_request     => 'text',
	text_get_color         => 'text',
	bg_color_request       => 'bg',
	bg_get_color           => 'bg',
	);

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
# reply, or with nothing if there isn't one.
my( @asked, @replies );
{
no warnings qw(redefine once);
*Antsy::_ask_terminal = sub { push @asked, $_[0]; shift( @replies ) // '' };
}

subtest 'asking the terminal' => sub {
	@replies = ( "\e]11;rgb:ffff/ffff/ffff\a", "\e]10;rgb:0000/0000/0000\a" );

	is_deeply( [ Antsy::bg_get_color() ],   [ 255, 255, 255 ], 'bg_get_color returns the color' );
	is_deeply( [ Antsy::text_get_color() ], [ 0, 0, 0 ],       'text_get_color returns the color' );
	is_deeply( \@asked, [ "\e]11;?\a", "\e]10;?\a" ], 'each one asked for its own color' );

	is_deeply( [ $class->can( $_ )->() ], [], "$_ returns the empty list if there's no answer" )
		for qw( text_get_color bg_get_color );
	};

done_testing();

__END__

=encoding utf8

=head1 NAME

t/color_tools.t - check Antsy's functions for finding useful colors

=head1 SYNOPSIS

	$ prove -l t/color_tools.t

=head1 DESCRIPTION

Checks the functions that ask the terminal for its colors: that each is
exported under the right tag, that the queries are right, and that the
reply parser handles both lengths of number, both terminators, and bad
replies.

Only a real terminal can answer the queries, so the test replaces the
private function that talks to it. It doesn't test reading from a real
terminal.

=head1 SOURCE AVAILABILITY

This source is in GitHub:

	https://github.com/briandfoy/antsy

=head1 AUTHOR

Claude Opus 5.6 (Anthropic), author

brian d foy, C<< <briandfoy@pobox.com> >>, supervisor

=head1 COPYRIGHT AND LICENSE

Copyright © 2026, brian d foy C<< <briandfoy@pobox.com> >>. All rights reserved.

You may redistribute this under the terms of the Artistic License 2.0.

=cut
