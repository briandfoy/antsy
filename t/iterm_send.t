use utf8;
use Test::More;

my $class = 'Antsy';
BAIL_OUT( "Bail out! $class did not compile\n" ) unless use_ok( $class );

my $hidden = 'AddHiddenAnnotation';

my @good = (
	# NAME                        ARGUMENTS                     BETWEEN OSC AND BEL
	[ 'post_notification',         [ 'Build done' ],             '9;Build done' ],
	[ 'post_notification',         [ '4 tests failed' ],         '9;4 tests failed' ],
	[ 'set_current_directory',     [ '/tmp/a b' ],               '1337;CurrentDir=/tmp/a b' ],
	[ 'change_profile',            [ 'Default' ],                '1337;SetProfile=Default' ],
	[ 'start_copy_to_clipboard',   [],                           '1337;CopyToClipboard=' ],
	[ 'start_copy_to_clipboard',   [ 'find' ],                   '1337;CopyToClipboard=find' ],
	[ 'end_copy_to_clipboard',     [],                           '1337;EndCopy' ],
	[ 'change_color_palette',      [ 'fg', 'f0f0f0' ],           '1337;SetColors=fg=f0f0f0' ],
	[ 'change_color_palette',      [ 'br_red', 'p3:f00' ],       '1337;SetColors=br_red=p3:f00' ],
	[ 'change_color_palette',      [ 'badge', 'i:3@0.5' ],       '1337;SetColors=badge=i:3@0.5' ],
	[ 'change_color_palette',      [ 'tab', 'default' ],         '1337;SetColors=tab=default' ],
	[ 'change_color_palette',      [ 'preset', 'Light Mode' ],   '1337;SetColors=preset=Light Mode' ],
	[ 'add_annotation',            [ 'note' ],                   '1337;AddAnnotation=note' ],
	[ 'add_annotation',            [ 'note', 5 ],                '1337;AddAnnotation=5|note' ],
	[ 'add_annotation',            [ 'note', 5, 0, 12 ],         '1337;AddAnnotation=note|5|0|12' ],
	[ 'add_hidden_annotation',     [ 'note' ],                   "1337;$hidden=note" ],
	[ 'add_hidden_annotation',     [ 'note', 5 ],                "1337;$hidden=5|note" ],
	[ 'add_hidden_annotation',     [ 'note', 5, 0, 12 ],         "1337;$hidden=note|5|0|12" ],
	[ 'background_image_file',     [ 'hello' ],                  '1337;SetBackgroundImageFile=aGVsbG8=' ],
	[ 'background_image_file',     [],                           '1337;SetBackgroundImageFile=' ],
	[ 'copy_to_pasteboard',        [ 'hello' ],                  '1337;Copy=:aGVsbG8=' ],
	[ 'copy_to_pasteboard',        [ "\x{e9}" ],                 '1337;Copy=:w6k=' ],
	[ 'copy_to_pasteboard',        [ "\x{263a}" ],               '1337;Copy=:4pi6' ],
	[ 'copy_to_pasteboard',        [ 'a' x 60 ],                 '1337;Copy=:' . 'YWFh' x 20 ],
	[ 'badge',                     [ 'hello' ],                  '1337;SetBadgeFormat=aGVsbG8=' ],
	[ 'badge',                     [ '' ],                       '1337;SetBadgeFormat=' ],
	[ 'set_touchbar_key_labels',   [ 'F1', 'Help' ],             '1337;SetKeyLabel=F1=Help' ],
	[ 'set_touchbar_key_labels',   [ 'F24', 'Quit' ],            '1337;SetKeyLabel=F24=Quit' ],
	[ 'set_touchbar_key_labels',   [ 'status', 'Busy' ],         '1337;SetKeyLabel=status=Busy' ],
	[ 'push_touchbar_key_labels',  [],                           '1337;PushKeyLabels' ],
	[ 'push_touchbar_key_labels',  [ 'mine' ],                   '1337;PushKeyLabels=mine' ],
	[ 'pop_touchbar_key_labels',   [],                           '1337;PopKeyLabels' ],
	[ 'pop_touchbar_key_labels',   [ 'mine' ],                   '1337;PopKeyLabels=mine' ],
	[ 'unicode_version',           [ 9 ],                        '1337;UnicodeVersion=9' ],
	[ 'unicode_version',           [ 'push' ],                   '1337;UnicodeVersion=push' ],
	[ 'unicode_version',           [ 'pop', 'mine' ],            '1337;UnicodeVersion=pop mine' ],
	[ 'post_rich_notification',    [ message => 'hello' ],       '1337;Notification=message=aGVsbG8=' ],
	[ 'post_rich_notification',    [ message => 'hello', title => "\x{e9}" ],
	                                                             '1337;Notification=title=w6k=;message=aGVsbG8=' ],
	[ 'post_rich_notification',    [ image => 'hello', message => 'hello', subtitle => 'hello', title => 'hello' ],
		'1337;Notification=title=aGVsbG8=;subtitle=aGVsbG8=;message=aGVsbG8=;image=aGVsbG8=' ],
	[ 'progress_bar',              [ 0 ],                        '9;4;1;0' ],
	[ 'progress_bar',              [ 50 ],                       '9;4;1;50' ],
	[ 'progress_bar',              [ 100 ],                      '9;4;1;100' ],
	[ 'progress_bar_error',        [],                           '9;4;2' ],
	[ 'progress_bar_error',        [ 75 ],                       '9;4;2;75' ],
	[ 'progress_bar_indeterminate', [],                          '9;4;3' ],
	[ 'progress_bar_paused',       [],                           '9;4;4' ],
	[ 'progress_bar_paused',       [ 25 ],                       '9;4;4;25' ],
	[ 'progress_bar_clear',        [],                           '9;4;0' ],
	[ 'set_user_variable',         [ 'gitBranch', 'hello' ],     '1337;SetUserVar=gitBranch=aGVsbG8=' ],
	[ 'set_user_variable',         [ '_n1', "\x{263a}" ],       '1337;SetUserVar=_n1=4pi6' ],
	[ 'set_user_variable',         [ 'gitBranch', '' ],          '1337;SetUserVar=gitBranch=' ],
	);

# Other terminals understand these too, so they don't check for iTerm2
my @anywhere = (
	[ 'mark_prompt',               [],                           '133;A' ],
	[ 'mark_command_start',        [],                           '133;B' ],
	[ 'mark_command_executed',     [],                           '133;C' ],
	[ 'mark_command_finished',     [ 0 ],                        '133;D;0' ],
	[ 'mark_command_finished',     [ 255 ],                      '133;D;255' ],
	[ 'mark_command_finished',     [],                           '133;D' ],
	[ 'iterm_start_link',          [ 'http://example.com/a;b' ], '8;;http://example.com/a;b' ],
	[ 'iterm_start_link',          [ 'http://example.com/', 'a1' ], '8;id=a1;http://example.com/' ],
	[ 'iterm_end_link',            [],                           '8;;' ],
	);

my @bad = (
	# NAME                        ARGUMENTS
	[ 'post_notification',         [ '4' ]               ],
	[ 'post_notification',         [ '4;1;50' ]          ],
	[ 'start_copy_to_clipboard',   [ 'other' ]           ],
	[ 'change_color_palette',      [ 'pink', 'fff' ]     ],
	[ 'add_annotation',            [ 'a|b' ]             ],
	[ 'add_annotation',            [ 'note', 'x' ]       ],
	[ 'add_annotation',            [ 'note', undef ]     ],
	[ 'add_annotation',            [ 'note', 5, 1 ]      ],
	[ 'add_annotation',            [ 'note', 1, 2, 3, 4 ] ],
	[ 'add_hidden_annotation',     [ 'a|b' ]             ],
	[ 'background_image_file',     [ undef ]             ],
	[ 'copy_to_pasteboard',        [ undef ]             ],
	[ 'badge',                     [ undef ]             ],
	[ 'set_touchbar_key_labels',   [ 'F0', 'Help' ]      ],
	[ 'set_touchbar_key_labels',   [ 'F25', 'Help' ]     ],
	[ 'unicode_version',           [ 10 ]                ],
	[ 'unicode_version',           [ 9, 'mine' ]         ],
	[ 'post_rich_notification',    []                    ],
	[ 'post_rich_notification',    [ body => 'hello' ]   ],
	[ 'post_rich_notification',    [ message => undef ]  ],
	[ 'progress_bar',              [ undef ]             ],
	[ 'progress_bar',              [ '' ]                ],
	[ 'progress_bar',              [ -1 ]                ],
	[ 'progress_bar',              [ 101 ]               ],
	[ 'progress_bar',              [ 33.3 ]              ],
	[ 'progress_bar_error',        [ 101 ]               ],
	[ 'progress_bar_paused',       [ 'half' ]            ],
	[ 'set_user_variable',         [ 'a.b', 'hello' ]    ],
	[ 'set_user_variable',         [ 'a=b', 'hello' ]    ],
	[ 'set_user_variable',         [ '', 'hello' ]       ],
	[ 'set_user_variable',         [ undef, 'hello' ]    ],
	[ 'set_user_variable',         [ 'gitBranch', undef ] ],
	[ 'mark_command_finished',     [ 256 ]               ],
	[ 'mark_command_finished',     [ -1 ]                ],
	[ 'mark_command_finished',     [ 'ok' ]              ],
	[ 'iterm_start_link',          [ undef ]             ],
	[ 'iterm_start_link',          [ 'http://example.com/', 'a;b' ] ],
	[ 'iterm_start_link',          [ 'http://example.com/', 'a:b' ] ],

	# A control character could end the sequence early
	map( { my $text = $_; (
		[ 'post_notification',        [ $text ]          ],
		[ 'set_current_directory',    [ $text ]          ],
		[ 'change_profile',           [ $text ]          ],
		[ 'change_color_palette',     [ 'fg', $text ]    ],
		[ 'add_annotation',           [ $text ]          ],
		[ 'set_touchbar_key_labels',  [ 'F1', $text ]    ],
		[ 'push_touchbar_key_labels', [ $text ]          ],
		[ 'pop_touchbar_key_labels',  [ $text ]          ],
		[ 'unicode_version',          [ 'push', $text ]  ],
		[ 'progress_bar',             [ $text ]          ],
		[ 'set_user_variable',        [ $text, 'hello' ] ],
		[ 'mark_command_finished',    [ $text ]          ],
		[ 'iterm_start_link',         [ $text ]          ],
		[ 'iterm_start_link',         [ 'http://example.com/', $text ] ],
		) } "a\ab", "a\e\\b", "a\nb" ),
	);

# Call a function, and return what it returned and what it warned
sub call {
	my( $term_program, $name, $args ) = @_;
	local $ENV{TERM_PROGRAM} = $term_program;
	my @warnings;
	local $SIG{__WARN__} = sub { push @warnings, @_ };
	my @returned = $class->can( $name )->( @$args );
	return ( \@returned, \@warnings );
	}

sub label {
	my( $name, $args ) = @_;
	my $list = join ', ', map { $_ // 'undef' } @$args;
	$list =~ s/([\x00-\x1f])/ sprintf '\\x%02x', ord $1 /ge;
	$list =~ s/([^\x20-\x7e])/ sprintf '\\x{%x}', ord $1 /ge;
	"$name($list)";
	}

my %seen;
my @names = grep { not $seen{$_}++ } map { $_->[0] } @good, @anywhere;

subtest 'defined' => sub {
	ok( defined &{"${class}::$_"}, "$_ is defined" ) for @names;
	} or do { done_testing(); exit 1 };

subtest 'in iTerm2' => sub {
	foreach my $row ( @good, @anywhere ) {
		my( $name, $args, $content ) = @$row;
		my( $returned, $warnings ) = call( 'iTerm.app', $name, $args );
		my $label = label( $name, $args );
		is_deeply( $returned, [ "\e]$content\a" ], "$label returns the sequence" );
		is_deeply( $warnings, [], "$label doesn't warn" );
		}
	};

subtest 'bad arguments' => sub {
	foreach my $row ( @bad ) {
		my( $name, $args ) = @$row;
		my( $returned, $warnings ) = call( 'iTerm.app', $name, $args );
		my $label = label( $name, $args );
		is_deeply( $returned, [], "$label returns nothing" );
		is( scalar @$warnings, 1, "$label warns once" ) or diag( @$warnings );
		}
	};

subtest 'not in iTerm2' => sub {
	foreach my $row ( @good ) {
		my( $name, $args ) = @$row;
		my( $returned, $warnings ) = call( 'Apple_Terminal', $name, $args );
		my $label = label( $name, $args );
		is_deeply( $returned, [], "$label returns nothing" );
		like( "@$warnings", qr/\AAntsy::$name only works in iTerm2 at /, "$label warns" );
		}
	};

subtest 'works in any terminal' => sub {
	foreach my $row ( @anywhere ) {
		my( $name, $args, $content ) = @$row;
		my( $returned, $warnings ) = call( 'Apple_Terminal', $name, $args );
		my $label = label( $name, $args );
		is_deeply( $returned, [ "\e]$content\a" ], "$label returns the sequence" );
		is_deeply( $warnings, [], "$label doesn't warn" );
		}
	};

subtest 'iterm_linked_text' => sub {
	my $url = 'http://example.com/';
	my @rows = (
		# ARGUMENTS                RETURNS                                  WARNINGS
		[ [ 'here', $url ],        "\e]8;;$url\ahere\e]8;;\a",              0 ],
		[ [ 'here', $url, 'a1' ],  "\e]8;id=a1;$url\ahere\e]8;;\a",         0 ],
		[ [ 'here', undef ],       'here',                                  1 ],
		[ [ 'here', "a\ab" ],      'here',                                  1 ],
		[ [ 'here', $url, 'a;b' ], 'here',                                  1 ],
		);
	foreach my $row ( @rows ) {
		my( $args, $expected, $count ) = @$row;
		my( $returned, $warnings ) = call( 'Apple_Terminal', 'iterm_linked_text', $args );
		my $label = label( 'iterm_linked_text', $args );
		is_deeply( $returned, [ $expected ], "$label returns the text" . ( $count ? ' without a link' : ' as a link' ) );
		is( scalar @$warnings, $count, $count ? "$label warns once" : "$label doesn't warn" ) or diag( @$warnings );
		like( $warnings->[0], qr/\AAntsy::iterm_linked_text /, "$label names itself in the warning" ) if $count;
		}
	};

done_testing();

__END__

=encoding utf8

=head1 NAME

t/iterm_send.t - check Antsy's iTerm2 functions that only send a sequence

=head1 SYNOPSIS

	$ prove -l t/iterm_send.t

=head1 DESCRIPTION

Checks the iTerm2 functions that take an argument or start and stop
something, such as C<post_notification> and C<badge>: that each returns
the right sequence in iTerm2, that a bad argument warns and returns
nothing, and that anywhere else it warns, naming itself, and returns
nothing. Text with a control character is a bad argument, because it
could end the sequence early. The functions that mark shell prompts,
such as C<mark_prompt>, and the link functions return the same sequence
in any terminal. With a bad URL or ID, C<iterm_linked_text> still
returns the text, without the link.

Antsy recognizes iTerm2 by the C<TERM_PROGRAM> environment variable, so
the test sets that and runs in any terminal. It checks the sequences, not
what iTerm2 does with them. For that, run F<examples/iterm_features.pl>
in iTerm2.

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
