#!perl

use v5.32;
use lib qw(lib);

use Antsy;
use Cwd qw(getcwd);

# Try the iTerm2 functions that change something you can see. Run this in
# iTerm2. It asks before each one, and you can give it an image file to
# try as the background.
$| = 1;

my @steps = (
	# WHAT YOU SHOULD SEE  WHAT TO PRINT
	[ 'post_notification: a notification that says "Hello from Antsy", if your iTerm2 and macOS settings allow it',
		sub { Antsy::post_notification( 'Hello from Antsy' ) } ],

	[ 'post_rich_notification: the same, but with "Antsy" as the title',
		sub { Antsy::post_rich_notification( title => 'Antsy', message => 'Hello from Antsy' ) } ],

	[ 'progress_bar: a progress bar that is 40 percent full',
		sub { Antsy::progress_bar( 40 ) } ],

	[ 'progress_bar_paused: the same bar, but paused',
		sub { Antsy::progress_bar_paused() } ],

	[ 'progress_bar_error: a bar that is 75 percent full and shows an error',
		sub { Antsy::progress_bar_error( 75 ) } ],

	[ 'progress_bar_indeterminate: a bar that keeps moving',
		sub { Antsy::progress_bar_indeterminate() } ],

	[ 'progress_bar_clear: the bar goes away',
		sub { Antsy::progress_bar_clear() } ],

	[ 'mark_prompt and the others: Command-Shift-Up can jump to "fake prompt%"',
		sub {
			Antsy::mark_prompt(), 'fake prompt% ', Antsy::mark_command_start(), "echo hello\n",
			Antsy::mark_command_executed(), "hello\n", Antsy::mark_command_finished( 0 )
			} ],

	[ 'curly_underline: a word with a wavy line under it',
		sub { Antsy::curly_underline(), 'mispeled', Antsy::no_underline() } ],

	[ 'set_current_directory: nothing now, but it helps Command-click find files',
		sub { Antsy::set_current_directory( getcwd() ) } ],

	[ 'change_profile: the session switches to your profile named "Default"',
		sub { Antsy::change_profile( 'Default' ) } ],

	[ 'start_copy_to_clipboard: replaces your clipboard with "copied while printing"',
		sub { Antsy::start_copy_to_clipboard(), 'copied while printing', Antsy::end_copy_to_clipboard() } ],

	[ 'copy_to_pasteboard: replaces your clipboard with "copied by Antsy"',
		sub { Antsy::copy_to_pasteboard( 'copied by Antsy' ) } ],

	[ 'change_color_palette: the tab turns green',
		sub { Antsy::change_color_palette( 'tab', '00ff00' ) } ],

	[ 'change_color_palette: the tab goes back to its usual color',
		sub { Antsy::change_color_palette( 'tab', 'default' ) } ],

	[ 'add_annotation: a note opens on the word "Annotated"',
		sub { "Annotated text\r", Antsy::add_annotation( 'A note from Antsy', 9 ) } ],

	[ 'add_hidden_annotation: the same, but the note is closed',
		sub { "Annotated text\r", Antsy::add_hidden_annotation( 'A note from Antsy', 9 ) } ],

	[ 'badge: "Antsy" in large letters at the top right',
		sub { Antsy::badge( 'Antsy' ) } ],

	[ 'set_user_variable: the badge changes to "from a variable"',
		sub { Antsy::badge( '\(user.antsy)' ), Antsy::set_user_variable( 'antsy', 'from a variable' ) } ],

	[ 'badge: the badge goes away',
		sub { Antsy::badge( '' ) } ],

	[ 'set_touchbar_key_labels: F1 on the Touch Bar says "Antsy", if you have one',
		sub { Antsy::push_touchbar_key_labels( 'antsy' ), Antsy::set_touchbar_key_labels( 'F1', 'Antsy' ) } ],

	[ 'pop_touchbar_key_labels: F1 goes back to its usual label',
		sub { Antsy::pop_touchbar_key_labels( 'antsy' ) } ],

	[ 'unicode_version: nothing that you can see, and it puts the version back',
		sub { Antsy::unicode_version( 'push', 'antsy' ), Antsy::unicode_version( 9 ), Antsy::unicode_version( 'pop', 'antsy' ) } ],
	);

if( my $image = shift ) {
	push @steps,
		[ "background_image_file: iTerm2 asks to use $image as the background",
			sub { Antsy::background_image_file( $image ) } ],
		[ 'background_image_file: the background image goes away',
			sub { Antsy::background_image_file() } ];
	}

foreach my $step ( @steps ) {
	my( $description, $code ) = @$step;
	say "\n$description";
	print 'Press Enter to try it, or s and Enter to skip it: ';
	my $answer = <STDIN> // last;
	next if $answer =~ /\As/i;
	print $code->(), "\n";
	}
