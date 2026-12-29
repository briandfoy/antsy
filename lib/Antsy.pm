use v5.26;

package Antsy;
use strict;
use warnings;
use utf8;
use experimental qw(signatures);

use Carp     qw(carp);
use Exporter qw(import);

use MIME::Base64 qw(encode_base64);

our( @EXPORT, @EXPORT_OK, %EXPORT_TAGS );

our $VERSION = '0.908';

=encoding utf8

=head1 NAME

Antsy - Streaming ANSI escape sequences

=head1 SYNOPSIS

	use Antsy qw(:all);

	print bold, underline, text_red, "Hello", reset_all;

=head1 DESCRIPTION

Subroutines to deal with ANSI terminal sequences. You can emit these
without knowing what's coming up.

=head2 Yet another module?

There are several modules that come close to this, but so far
everything is incomplete or requires you to know all of the upcoming
text ahead of time so you can use it as an argument to a function.
I want to emit the sequence in a stream without knowing what's coming
up.

=over 4

=item * L<Term::ANSIColor>

Wraps ANSI color stuff around text. This comes with Perl v5.6 and
later.

=item * L<Text::ANSI::Util>

Routines for dealing with text that contains ANSI code. For example,
ignore the ANSI sequences in computing length.

=item * L<Text::ANSI::Printf>

I don't really know what this does.

=item * L<Term::ANSIScreen>

=back

=head2 Exports

Nothing is exported by default. Ask for functions by name, or use these
tags: C<:all>, C<:bg>, C<:bright>, C<:clear>, C<:color>, C<:control>
(C<reset_all> and C<normal>), C<:cursor>, C<:erase>, C<:scroll>, and
C<:text>.

Antsy doesn't export the character shortcuts or the iTerm2 functions.
Call those with their full names, such as C<Antsy::set_mark()>.

=head2 Functions

=over 4

=item * bg_256( N )

Make the background the color N in the xterm 256 color chart. N is a
whole number from 0 to 255. Any other value carps and returns the empty
string.

=item * bg_rgb( R, G, B )

Make the background the color with these red, green, and blue values,
if your terminal supports 24-bit color. Each value is a whole number
from 0 to 255. Any other value carps and returns the empty string.

=item * bg_black

=item * bg_blue

=item * bg_cyan

=item * bg_green

=item * bg_magenta

=item * bg_orange

=item * bg_red

=item * bg_white

=item * bg_yellow

Make the background the named color

=item * bg_bright_black

=item * bg_bright_blue

=item * bg_bright_cyan

=item * bg_bright_green

=item * bg_bright_magenta

=item * bg_bright_red

=item * bg_bright_white

=item * bg_bright_yellow

Make the background the named color and bright (however your terminal
does that).

=item * bg_gray

=item * bg_grey

The same as C<bg_bright_black>, which most people call gray.

=item * bg_default

Go back to the terminal's default background color (SGR 49). Unlike
C<reset_all>, this leaves the text color and attributes alone.

=item * blink

Make the text blink (however your terminal does that).

=item * rapid_blink

Make the text blink quickly (SGR 6). Few terminals support this; most
treat it like C<blink> or ignore it. C<no_blink> turns off both.

=item * bold

Turn on bold

=item * clear_line

=item * clear_screen

=item * clear_to_line_end

=item * clear_to_line_start

=item * clear_to_screen_end

=item * clear_to_screen_start

Clear the part of the screen or line as indicated. C<clear_screen> and
C<clear_line> clear all of it, and the others clear from the cursor to
the start or end. The cursor doesn't move. These emit the same sequences
as the C<erase_> functions, such as C<erase_screen>.

=item * conceal

=item * hidden

Make the text invisible (if your terminal handles that). Show it again
with C<reveal>.

=item * curly_underline

Turn on a curly underline (SGR 4:3), which programs often use to show a
misspelling. Turn it off with C<no_underline>. This is newer than the
other attributes, so some terminals don't show it.

=item * cursor_back( [ N ] )

=item * cursor_left( [ N ] )

Move the cursor back (left) N positions.

=item * cursor_column( [ N ] )

Move the cursor to column N.

=item * cursor_down( [ N ] )

Move the cursor down N positions.

=item * cursor_forward( [ N ] )

=item * cursor_right( [ N ] )

Move the cursor forward (right) N positions.

=item * cursor_row( [ N ] )

Move the cursor to row N, staying in the same column (VPA, C<CSI N d>).
This is the vertical version of C<cursor_column>.

=item * cursor_home

Move the cursor to the top left corner of the screen. This is the same
as C<cursor_row_column()> with no arguments.

=item * cursor_line_start

Move the cursor to the start of the current line. This is the same as
C<cursor_column(1)>.

=item * cursor_next_line( [ N ] )

Move the cursor down N lines, to the start of the line

=item * cursor_previous_line( [ N ] )

=item * cursor_prev_line( [ N ] )

Move the cursor up N lines, to the start of the line

=item * cursor_row_column( [ N, M ] )

=item * cursor_position( [ N, M ] )

Move the cursor to row N and column M. Both default to 1, and anything
that isn't a whole number greater than 0 counts as 1.

=item * cursor_tab_back( [ N ] )

Move the cursor back N tab stops (CBT, C<CSI N Z>).

=item * cursor_tab_forward( [ N ] )

Move the cursor forward N tab stops (CHT, C<CSI N I>).

=item * cursor_up( [ N ] )

Move the cursor up N lines.

For these and for C<scroll_down> and C<scroll_up>, N defaults to 1.
Terminals treat a count of 0 as 1, so these never put a 0 in the
sequence. Instead, an N of 0 returns the empty string, except that
C<cursor_next_line(0)> and C<cursor_previous_line(0)> move to the start
of the current line, C<cursor_column(0)> moves to column 1, and
C<cursor_row(0)> moves to row 1. An N that isn't a non-negative integer
counts as 0.

=item * cursor_hide

Hide the cursor. See also C<cursor_show>.

=item * cursor_show

Show the cursor. See also C<cursor_hide>.

=item * cursor_position_request

The sequence that asks the terminal where the cursor is (DSR 6,
C<CSI 6n>). The terminal answers on its input, not its output, with
C<CSI ROW ; COLUMN R>. Use this if you read the terminal yourself;
otherwise use C<cursor_get_position>.

=item * cursor_get_position( [ TIMEOUT ] )

Ask the terminal where the cursor is, and return the row and column
(both starting at 1):

	my( $row, $column ) = cursor_get_position();

This opens F</dev/tty>, puts it in raw mode, sends
C<cursor_position_request>, and reads the answer, so it works only on
Unix-like systems with a terminal. It waits up to TIMEOUT seconds
(default 0.5) for each character, since some terminals never answer.
It returns the empty list if it can't open the terminal, gets no
answer, or can't understand it. It needs L<Term::ReadKey>, which it
loads only when you call it.

=item * dark

Make the text dark (however your terminal does that).

=item * erase_in_display( [ N ] )

Erase part of the screen (ED, C<CSI N J>). The cursor doesn't move.
N defaults to 0:

=over 4

=item * 0 - from the cursor to the end of the screen

=item * 1 - from the start of the screen to the cursor

=item * 2 - the whole screen

=item * 3 - the whole screen and the scrollback buffer (an xterm
extension that most terminals support)

=back

Any other value carps and returns the empty string.

=item * erase_in_line( [ N ] )

Erase part of the current line (EL, C<CSI N K>). The cursor doesn't
move. N defaults to 0:

=over 4

=item * 0 - from the cursor to the end of the line

=item * 1 - from the start of the line to the cursor

=item * 2 - the whole line

=back

Any other value carps and returns the empty string.

=item * erase_line

=item * erase_screen

=item * erase_screen_and_scrollback

=item * erase_to_end_of_line

=item * erase_to_end_of_screen

=item * erase_to_start_of_line

=item * erase_to_start_of_screen

Shortcuts for C<erase_in_display> and C<erase_in_line> with each of
their arguments, so you don't have to remember the numbers. For
example, C<erase_to_end_of_screen> is C<erase_in_display(0)> and
C<erase_line> is C<erase_in_line(2)>.

=item * dim

=item * faint

The same as C<dark> (SGR 2). The standard calls this "faint" (decreased
intensity), and terminfo and many other tools call it "dim".

=item * hide_cursor

Deprecated. Use C<cursor_hide> instead. This warns in the C<deprecated>
category.

=item * inverse

=item * reverse_video

Use the background color for the text color, and the text color
for the background (SGR 7). Use these instead of C<reverse>, which
Antsy can't export.

=item * italic

Turn on italic.

=item * no_blink

Turn off blinking (SGR 25).

=item * no_bold

=item * no_dark

=item * no_dim

=item * no_faint

=item * normal_intensity

Turn off bold and dark (or faint) (SGR 22). These are all the same:
terminals have no way to turn off just one of bold and dark, so each
of these turns off both.

Some terminals treat SGR 21 as "bold off", but the standard says SGR 21
is double underline, so Antsy doesn't use it.

=item * no_italic

Turn off italic (SGR 23).

=item * no_inverse

=item * no_reverse

=item * no_reverse_video

Turn off reverse video (SGR 27).

=item * no_strikethrough

Turn off strikethrough (SGR 29).

=item * no_underline

Turn off underlining, including the curly kind (SGR 24).

=item * normal

=item * reset_all

Turn off all attributes and go back to the default colors (SGR 0).
C<normal> is not the same as C<normal_intensity>, which only turns off
bold and dark.

=item * reset

The same as C<reset_all>, but Antsy can't export it. Importing a sub
named C<reset> would replace Perl's built-in C<reset> in your program,
so it isn't in C<@EXPORT_OK> or any export tag. Use C<reset_all> or
C<normal>, or call it with its full name, C<Antsy::reset()>.

=item * reveal

Show text hidden by C<conceal> (SGR 28).

=item * reverse

The same as C<inverse>, but Antsy can't export it. Importing a sub
named C<reverse> would replace Perl's built-in C<reverse> in your
program, so C<reverse @list> would stop working. It isn't in
C<@EXPORT_OK> or any export tag. Use C<inverse> or C<reverse_video>,
or call it with its full name, C<Antsy::reverse()>.

=item * scroll_down( [ N ] )

Scroll down N lines. See C<cursor_up> for how N works.

=item * scroll_region( TOP, BOTTOM )

Scroll only the rows from TOP to BOTTOM, and leave the rest of the
screen alone (L<DECSTBM|https://vt100.net/docs/vt510-rm/DECSTBM.html>).
The first row is 1. For example, on a screen with 24 rows, this keeps a
status line in the last one:

	print scroll_region( 1, 23 );
	print cursor_position( 24, 1 ), 'Working...', cursor_position( 1, 1 );
	print "$_\n" foreach @lines;
	print scroll_region_reset;

This also moves the cursor to the top left of the screen. The region
stays in effect after your program ends, so use C<scroll_region_reset>
when you're done.

Both rows must be whole numbers greater than 0, and TOP must be less
than BOTTOM. Anything else carps and returns the empty string.

=item * scroll_region_reset

Scroll the whole screen again. This also moves the cursor to the top
left of the screen.

=item * scroll_up( [ N ] )

Scroll up N lines. See C<cursor_up> for how N works.

=item * show_cursor

Deprecated. Use C<cursor_show> instead. This warns in the C<deprecated>
category.

=item * strikethrough

Draw a line through the text (SGR 9), which the standard calls
"crossed-out".

=item * text_256( N )

Make the foreground the color N in the xterm 256 color chart. N is a
whole number from 0 to 255. Any other value carps and returns the empty
string.

=item * text_rgb( R, G, B )

Make the foreground the color with these red, green, and blue values,
if your terminal supports 24-bit color. Each value is a whole number
from 0 to 255. Any other value carps and returns the empty string.

=item * text_black

=item * text_blue

=item * text_cyan

=item * text_green

=item * text_magenta

=item * text_orange

=item * text_red

=item * text_white

=item * text_yellow

Make foreground text the named color.

=item * text_bright_black

=item * text_bright_blue

=item * text_bright_cyan

=item * text_bright_green

=item * text_bright_magenta

=item * text_bright_red

=item * text_bright_white

=item * text_bright_yellow

Make foreground text the named color and bright (however your terminal
does that).

=item * text_gray

=item * text_grey

The same as C<text_bright_black>, which most people call gray.

=item * text_default

Go back to the terminal's default text color (SGR 39). Unlike
C<reset_all>, this leaves the background color and attributes alone.

=item * underline

Turn on underlining.

=back

=head2 Saving and restoring the cursor

Terminals have two ways to save the cursor and come back to it later:
the DEC way and the SCO way. Each has only one save slot, so saving
again replaces whatever you saved before; you can't nest them.

The DEC versions are the ones to use. They work in essentially every
terminal, and they're what terminfo's C<sc> and C<rc> capabilities
(C<tput sc>) send for most terminals. The SCO versions are less
predictable: some terminals save only the position, others (such as
xterm and the VT510) save the same things as the DEC versions, some
terminals ignore them, and in terminals with left and right margins
turned on, C<CSI s> sets the margins instead.

For the details, see the VT510 reference pages for
L<DECSC|https://vt100.net/docs/vt510-rm/DECSC.html>,
L<DECRC|https://vt100.net/docs/vt510-rm/DECRC.html>,
L<SCOSC|https://vt100.net/docs/vt510-rm/SCOSC.html>, and
L<SCORC|https://vt100.net/docs/vt510-rm/SCORC.html>, and
L<XTerm Control Sequences|https://invisible-island.net/xterm/ctlseqs/ctlseqs.html>,
which also covers the conflict between C<CSI s> and setting the left
and right margins.

The saved position is a screen position. If the screen scrolls between
saving and restoring, the cursor comes back to the same row of the
screen, which may now show a different line.

=over 4

=item * cursor_save_state

=item * cursor_save_dec

=item * cursor_save_all

=item * decsc

Save the cursor position, along with the current text attributes,
character sets, origin mode, and a few other settings
(L<DECSC|https://vt100.net/docs/vt510-rm/DECSC.html>, C<ESC 7>).
Restore it with C<cursor_restore_state> or any of its other names.

=item * cursor_restore_state

=item * cursor_restore_dec

=item * cursor_restore_all

=item * decrc

Put the cursor back where C<cursor_save_state> saved it, and restore
the attributes saved with it
(L<DECRC|https://vt100.net/docs/vt510-rm/DECRC.html>, C<ESC 8>).

=item * cursor_save

=item * cursor_save_position

Save the cursor position the SCO way
(L<SCOSC|https://vt100.net/docs/vt510-rm/SCOSC.html>, C<CSI s>). What
else gets saved depends on the terminal. Prefer C<cursor_save_state>.

=item * cursor_restore

=item * cursor_restore_position

Put the cursor back where C<cursor_save> saved it, the SCO way
(L<SCORC|https://vt100.net/docs/vt510-rm/SCORC.html>, C<CSI u>).
Prefer C<cursor_restore_state>.

=item * save_cursor

Deprecated. Use C<cursor_save> (the same SCO sequence) or, better,
C<cursor_save_state>. This warns in the C<deprecated> category.

=item * restore_cursor

Deprecated. Use C<cursor_restore> (the same SCO sequence) or, better,
C<cursor_restore_state>. This warns in the C<deprecated> category.

=back

=head2 Changing the cursor shape

These use the standard DECSCUSR sequence (C<CSI N SP q>), which works
in xterm, iTerm2, kitty, Windows Terminal, the VTE terminals, tmux, and
most others. iTerm2 also has its own way, C<iterm_set_cursor_shape>,
which numbers the shapes differently.

See the VT510 reference page for
L<DECSCUSR|https://vt100.net/docs/vt510-rm/DECSCUSR.html>, which defines
shapes 0 through 4, and
L<XTerm Control Sequences|https://invisible-island.net/xterm/ctlseqs/ctlseqs.html>,
which adds the bar shapes, 5 and 6.

=over 4

=item * cursor_shape( [ N ] )

Set the cursor shape. N defaults to 0:

=over 4

=item * 0 - the terminal's default shape (usually a blinking block)

=item * 1 - blinking block

=item * 2 - steady block

=item * 3 - blinking underline

=item * 4 - steady underline

=item * 5 - blinking bar

=item * 6 - steady bar

=back

Any other value carps and returns the empty string.

=item * cursor_shape_default

=item * cursor_block_blinking

=item * cursor_block

=item * cursor_underline_blinking

=item * cursor_underline

=item * cursor_bar_blinking

=item * cursor_bar

Shortcuts for C<cursor_shape> with each argument, so you don't have to
remember the numbers. For example, C<cursor_bar> is C<cursor_shape(6)>.

=back

=head2 Finding useful colors

These ask the terminal for its default text and background colors, and
help you choose colors that stand out from them:

	print text_contrasting_color, "You can read this", reset_all;

	my @bg = bg_get_color();
	print text_rgb( readable_color( [ 255, 255, 0 ], \@bg ) ) if @bg;

Antsy asks the terminal for each color the first time it needs it, then
remembers the answer, even if there was no answer. If the colors might
have changed, call C<text_get_color> or C<bg_get_color> to ask again.

These know only the terminal's default colors. They don't know about
other colors that you've printed, such as C<bg_blue>.

The luminance and contrast calculations come from the
L<Web Content Accessibility Guidelines|https://www.w3.org/TR/WCAG22/>
(WCAG), which ask for a contrast ratio of at least 4.5 for normal text.

=over 4

=item * text_get_color( [ TIMEOUT ] )

=item * bg_get_color( [ TIMEOUT ] )

Ask the terminal for its default text or background color, and return
the red, green, and blue values, each from 0 to 255:

	my( $r, $g, $b ) = bg_get_color();

These always ask, and the other functions use the new answer from then
on. They work the same way as C<cursor_get_position>, with the same
TIMEOUT and the same need for F</dev/tty> and L<Term::ReadKey>. They
return the empty list if there's no answer; the other functions then
keep using the last answer, if there was one.

=item * text_color_request

=item * bg_color_request

The sequences that ask the terminal for its default text color (OSC 10)
or background color (OSC 11). The terminal answers on its input, not its
output. Use these if you read the terminal yourself; otherwise use
C<text_get_color> and C<bg_get_color>.

=item * palette_get_color( N [, TIMEOUT] )

Ask the terminal for color N in its palette, and return the red, green,
and blue values, each from 0 to 255:

	my( $r, $g, $b ) = palette_get_color( 3 );

N is the same number that C<text_256> takes, from 0 to 255. The terminal
decides what each color is.

This always asks, and works the same way as C<text_get_color>. It
returns the empty list if there's no answer. A bad N carps and returns
the empty list without asking.

=item * palette_color_request( N )

The sequence that asks the terminal for color N in its palette (OSC 4).
Use this if you read the terminal yourself; otherwise use
C<palette_get_color>. A bad N carps and returns the empty string.

=item * text_contrasting_color

Make the text black or white, whichever contrasts more with the
terminal's default background color. This returns the empty string if
the terminal doesn't say what that is.

=item * bg_contrasting_color

Make the background black or white, whichever contrasts more with the
terminal's default text color. This returns the empty string if the
terminal doesn't say what that is.

=item * text_is_dark

=item * text_is_light

=item * bg_is_dark

=item * is_dark_background

=item * bg_is_light

Return 1 if the terminal's default text or background color is dark (or
light), and 0 if it isn't. A color is dark if it contrasts more with
white than with black. C<is_dark_background> is the same as
C<bg_is_dark>.

If the terminal doesn't say what the color is, these return the empty
list (undef in scalar context), so the dark and light versions are both
false.

=item * luminance( R, G, B )

Return the relative luminance of a color, from 0 for black to 1 for
white. Each argument is a whole number from 0 to 255. Any other value
carps and returns the empty list.

=item * contrast_ratio( RGB1, RGB2 )

Return the contrast ratio of two colors, from 1 (the same luminance) to
21 (black and white). Each argument is an array reference of red, green,
and blue values. The order of the colors doesn't matter. A bad color
carps and returns the empty list.

=item * readable_color( RGB, BG_RGB )

Return the red, green, and blue values of a color like RGB that has a
contrast ratio of at least 4.5 with BG_RGB. This makes the color darker
on a light background or lighter on a dark one, only as much as it needs
to, and keeps its hue. A color that's already readable comes back
unchanged. Each argument is an array reference of red, green, and blue
values. A bad color carps and returns the empty list.

=back

=cut

sub _256 ( $i, $n ) {
	return '' unless _check_256( $n );
	_seq( 'm', $i, 5, $n );
	}

sub _bg () { 48 }  # a magic number that applies the SGR to the background

# Carps and returns false unless it gets a whole number from 0 to 255.
sub _check_256 ( $n ) {
	return 1 if defined $n and $n =~ /\A[0-9]+\z/ and $n <= 255;
	carp "Bad 256 color <" . ( $n // 'undef' ) . ">. Should be a whole number from 0 to 255";
	return 0;
	}

# Carps and returns false unless it gets a reference to three whole
# numbers from 0 to 255.
sub _check_rgb ( $rgb ) {
	my @rgb = ref $rgb eq 'ARRAY' ? @$rgb : $rgb;
	return 1 if @rgb == 3
		and 3 == grep { defined $_ and /\A[0-9]+\z/ and $_ <= 255 } @rgb;

	my $values = join ' ', map { $_ // 'undef' } @rgb;
	carp "Bad color <$values>. Should be three whole numbers from 0 to 255";
	return 0;
	}

# _erase forms an erase sequence (J for the display, K for the line).
# An argument that isn't allowed carps and returns the empty string,
# since erasing nothing is safer than erasing the wrong part.
sub _erase ( $command, $n, @allowed ) {
	unless( grep { $n eq $_ } @allowed ) {
		carp "Bad erase value <$n>. Should be one of <@allowed>";
		return '';
		}
	_seq( $command, $n );
	}

sub _export ( $name, $tag ) {
	push @EXPORT_OK,              $name;
	push $EXPORT_TAGS{'all'}->@*, $name;
	push $EXPORT_TAGS{$tag}->@*,  $name;
	}

sub _rgb ( $i, $r, $g, $b ) {
	return '' unless _check_rgb( [ $r, $g, $b ] );
	_seq( 'm', $i, 2, $r, $g, $b );
	}

# _seq forms the ANSI escape sequence. There's the start, some arguments
# separated by `;`, then a string for the argument
sub _seq ( $command, @args ) { join '', "\x1b[", join( ';', @args ), $command }

sub _encode_seq ( $string ) {
	local $_ = $string;

	s/(.)/sprintf '%02X ', ord($1) /ge;

	s/1b /ESC /ig;
	s/07 /BEL /ig;
	s/31 33 33 37 /1337 /;

	s/([2-7A-F][0-9A-F])\x20/ chr( hex($1) ) . ' ' /ge;
	$_;
	}

sub _start () { "\x1b[" }

sub _text () { 38 }  # a magic number that applies the SGR to the text

sub bg_256   ( $n         ) { _256( _bg(), $n ) }
sub bg_rgb   ( $r, $g, $b ) { _rgb( _bg(), $r, $g, $b ) }

sub cursor_row_column ( $n = 1, $m = 1 ) {
	_seq( 'H', map { /\A[0-9]+\z/ && $_ > 0 ? $_ : 1 } $n, $m );
	}
sub cursor_position   ( $n = 1, $m = 1 ) { cursor_row_column( $n, $m ) }
sub cursor_home       ()                 { cursor_row_column() }
sub cursor_line_start ()                 { _seq( 'G', 1 ) }

# Device Status Report 6 asks the terminal where the cursor is. The
# terminal answers on its input with CSI ROW ; COLUMN R.
sub cursor_position_request ()           { _seq( 'n', 6 ) }

sub cursor_get_position ( $timeout = 0.5 ) {
	state $have_readkey = eval { require Term::ReadKey };
	unless( $have_readkey ) {
		carp "cursor_get_position needs Term::ReadKey";
		return;
		}

	open my $tty, '+<', '/dev/tty' or do {
		carp "cursor_get_position couldn't open /dev/tty: $!";
		return;
		};
	my $old = select $tty; $| = 1; select $old;

	# Raw mode, so the reply isn't echoed and arrives without a newline.
	# Some terminals never answer, so give up after $timeout seconds
	# without a character.
	Term::ReadKey::ReadMode( 'raw', $tty );
	print { $tty } cursor_position_request();
	my $reply = '';
	while( defined( my $char = Term::ReadKey::ReadKey( $timeout, $tty ) ) ) {
		$reply .= $char;
		last if $reply =~ /\e\[\d+;\d+R/a;
		}
	Term::ReadKey::ReadMode( 'restore', $tty );

	_parse_cursor_position_report( $reply );
	}

sub _parse_cursor_position_report ( $reply ) {
	my( $row, $column ) = $reply =~ /\e\[(\d+);(\d+)R/ or return;
	( $row, $column );
	}

sub erase_in_display ( $n = 0 ) { _erase( 'J', $n, 0 .. 3 ) }
sub erase_in_line    ( $n = 0 ) { _erase( 'K', $n, 0 .. 2 ) }

# Named shortcuts for each erase_in_display and erase_in_line argument,
# so nobody has to remember the numbers.
BEGIN {
	my @helpers = (
		# NAME                              SUB               ARG
		[ qw( erase_to_end_of_screen        erase_in_display  0 ) ],
		[ qw( erase_to_start_of_screen      erase_in_display  1 ) ],
		[ qw( erase_screen                  erase_in_display  2 ) ],
		[ qw( erase_screen_and_scrollback   erase_in_display  3 ) ],
		[ qw( erase_to_end_of_line          erase_in_line     0 ) ],
		[ qw( erase_to_start_of_line        erase_in_line     1 ) ],
		[ qw( erase_line                    erase_in_line     2 ) ],
		);

	foreach my $helper ( @helpers ) {
		no strict 'refs';
		my( $name, $sub, $n ) = @$helper;
		my $value = __PACKAGE__->can( $sub )->( $n );
		*{$name} = sub () { $value };
		_export( $name, 'erase' );
		}
	}

# Terminals ignore a region that doesn't have at least two rows.
sub scroll_region ( $top, $bottom ) {
	unless( 2 == grep { defined $_ and /\A[0-9]+\z/ } $top, $bottom and $top > 0 and $top < $bottom ) {
		my $rows = join ' ', map { $_ // 'undef' } $top, $bottom;
		carp "Bad scroll region <$rows>. Should be two whole numbers greater than 0, and the first must be less than the second";
		return '';
		}
	_seq( 'r', $top, $bottom );
	}

sub scroll_region_reset () { _seq( 'r' ) }

sub text_256 ( $n         ) { _256( _text(), $n ) }
sub text_rgb ( $r, $g, $b ) { _rgb( _text(), $r, $g, $b ) }


# This section takes the subroutines that we've already defined to
# adds them to the export lists.
BEGIN {
	my @subs = qw( bg_256 bg_rgb text_256 text_rgb
		erase_in_display erase_in_line cursor_row_column
		cursor_position cursor_home cursor_line_start
		cursor_position_request cursor_get_position
		cursor_shape scroll_region scroll_region_reset
		);

	push @EXPORT_OK, @subs;
	push $EXPORT_TAGS{all   }->@*,                      @subs;
	push $EXPORT_TAGS{bg    }->@*, grep { /\Abg_/     } @subs;
	push $EXPORT_TAGS{text  }->@*, grep { /\Atext_/   } @subs;
	push $EXPORT_TAGS{erase }->@*, grep { /\Aerase_/  } @subs;
	push $EXPORT_TAGS{cursor}->@*, grep { /\Acursor_/ } @subs;
	push $EXPORT_TAGS{scroll}->@*, grep { /\Ascroll_/ } @subs;
	}

BEGIN {
	my @groups = (
		[ qw( J screen) ],
		[ qw( K line  ) ],
		);

	my @templates = ( 'clear_to_%s_end', 'clear_to_%s_start', 'clear_%s' );

	foreach my $group ( @groups ) {
		no strict 'refs';
		foreach my $i ( 0 .. 2 ) {
			my $name = sprintf $templates[$i], $group->[1];
			my $value = _seq( $group->[0], $i );
			*{$name} = sub () { $value };
			_export( $name, 'clear' );
			}
		}
	}

BEGIN {
	# Terminals treat a count of 0 as 1, so a 0 can't go into the
	# sequence. ZERO is what to return instead: nothing for the relative
	# moves, column 1 for the moves that also go to the start of a line,
	# and row 1 for the move to a row.
	my $start_of_line = _seq( 'G', 1 );
	my $first_row     = _seq( 'd', 1 );

	my @groups = (
		# EXPORT_TAG  FRAGMENT         COMMAND  ZERO
		[ 'cursor',   'back',          'D',     ''             ],
		[ 'cursor',   'column',        'G',     $start_of_line ],
		[ 'cursor',   'down',          'B',     ''             ],
		[ 'cursor',   'forward',       'C',     ''             ],
		[ 'cursor',   'next_line',     'E',     $start_of_line ],
		[ 'cursor',   'previous_line', 'F',     $start_of_line ],
		[ 'cursor',   'row',           'd',     $first_row     ],
		[ 'cursor',   'tab_back',      'Z',     ''             ],
		[ 'cursor',   'tab_forward',   'I',     ''             ],
		[ 'cursor',   'up',            'A',     ''             ],
		[ 'scroll',   'down',          'T',     ''             ],
		[ 'scroll',   'up',            'S',     ''             ],
		# aliases
		[ 'cursor',   'left',          'D',     ''             ],
		[ 'cursor',   'right',         'C',     ''             ],
		[ 'cursor',   'prev_line',     'F',     $start_of_line ],
		);

	foreach my $group ( @groups ) {
		no strict 'refs';

		my( $export_tag, $fragment, $command, $zero ) = @$group;
		my $name = join '_', $export_tag, $fragment;

		*{$name} = sub ( $n = 1 ) {
			$n = $n =~ /\A([0-9]+)\z/ ? $1 : 0;
			return $zero if $n == 0;
			_seq( $command, $n );
			};

		_export( $name, $export_tag );
		}
	}

BEGIN {
	# Importing a sub with the same name as a Perl builtin replaces that
	# builtin in the importing package (for example, reverse @list would
	# call Antsy::reverse). Define these, but never export them.
	my %shadows_builtin = map { $_ => 1 } qw( reset reverse );

	my @groups = (
		# EXPORT_TAG  SUB_NAME  COMMAND ARGS
		[ qw( control reset          m    0 ) ],
		[ qw( control reset_all      m    0 ) ],
		[ qw( control normal         m    0 ) ],
		[ qw( text    bold           m    1 ) ],
		[ qw( text    dark           m    2 ) ],
		[ qw( text    dim            m    2 ) ],
		[ qw( text    faint          m    2 ) ],
		[ qw( text    italic         m    3 ) ],
		[ qw( text    underline      m    4 ) ],
		[ qw( text    curly_underline m 4:3 ) ],
		[ qw( text    blink          m    5 ) ],
		[ qw( text    rapid_blink    m    6 ) ],
		[ qw( text    reverse        m    7 ) ],
		[ qw( text    inverse        m    7 ) ],
		[ qw( text    reverse_video  m    7 ) ],
		[ qw( text    conceal        m    8 ) ],
		[ qw( text    hidden         m    8 ) ],
		[ qw( text    strikethrough  m    9 ) ],
		[ qw( text    normal_intensity m 22 ) ],
		[ qw( text    no_bold        m   22 ) ],
		[ qw( text    no_dark        m   22 ) ],
		[ qw( text    no_dim         m   22 ) ],
		[ qw( text    no_faint       m   22 ) ],
		[ qw( text    no_italic      m   23 ) ],
		[ qw( text    no_underline   m   24 ) ],
		[ qw( text    no_blink       m   25 ) ],
		[ qw( text    no_reverse     m   27 ) ],
		[ qw( text    no_inverse     m   27 ) ],
		[ qw( text    no_reverse_video m 27 ) ],
		[ qw( text    reveal         m   28 ) ],
		[ qw( text    no_strikethrough m 29 ) ],
		[ qw( text    text_default   m   39 ) ],
		[ qw( bg      bg_default     m   49 ) ],
		[ qw( cursor  cursor_hide    l  ?25 ) ],
		[ qw( cursor  cursor_show    h  ?25 ) ],
		);

	foreach my $group ( @groups ) {
		no strict 'refs';

		my( $export_tag, $name, $command, $n ) =  @$group;
		$n //= '';
		my $value = _seq( $command, $n );

		*{$name} = sub () { $value };

		_export( $name, $export_tag ) unless $shadows_builtin{$name};
		}
	}

# Saving and restoring the cursor. See "Saving and restoring the
# cursor" in the docs for the difference between the DEC and SCO
# versions.
BEGIN {
	my @groups = (
		# SEQUENCE                     NAMES
		[ "\x1b7",       qw( cursor_save_state    cursor_save_dec    cursor_save_all    decsc ) ], # DECSC
		[ "\x1b8",       qw( cursor_restore_state cursor_restore_dec cursor_restore_all decrc ) ], # DECRC
		[ _seq( 's' ),   qw( cursor_save    cursor_save_position    ) ],                        # SCOSC
		[ _seq( 'u' ),   qw( cursor_restore cursor_restore_position ) ],                        # SCORC
		);

	foreach my $group ( @groups ) {
		no strict 'refs';
		my( $value, @names ) = @$group;
		foreach my $name ( @names ) {
			*{$name} = sub () { $value };
			_export( $name, 'cursor' );
			}
		}
	}

# The old names still work, but they warn. A program can turn that off
# with `no warnings qw(deprecated)`.
BEGIN {
	my @groups = (
		# OLD NAME            NEW NAME
		[ qw( hide_cursor     cursor_hide    ) ],
		[ qw( show_cursor     cursor_show    ) ],
		[ qw( save_cursor     cursor_save    ) ],
		[ qw( restore_cursor  cursor_restore ) ],
		);

	foreach my $group ( @groups ) {
		no strict 'refs';
		my( $old, $new ) = @$group;
		my $value = __PACKAGE__->can( $new )->();
		*{$old} = sub () {
			warnings::warnif( 'deprecated', "$old is deprecated. Use $new instead" );
			$value;
			};
		_export( $old, 'cursor' );
		}
	}

# Changing the cursor shape with DECSCUSR (CSI N SP q). See "Changing
# the cursor shape" in the docs.
sub cursor_shape ( $n = 0 ) {
	unless( grep { $n eq $_ } 0 .. 6 ) {
		carp "Bad cursor shape <$n>. Should be one of <0 1 2 3 4 5 6>";
		return '';
		}
	_seq( ' q', $n );
	}

# Named shortcuts for each cursor_shape argument.
BEGIN {
	my @helpers = (
		# NAME                            SHAPE
		[ qw( cursor_shape_default        0 ) ],
		[ qw( cursor_block_blinking       1 ) ],
		[ qw( cursor_block                2 ) ],
		[ qw( cursor_underline_blinking   3 ) ],
		[ qw( cursor_underline            4 ) ],
		[ qw( cursor_bar_blinking         5 ) ],
		[ qw( cursor_bar                  6 ) ],
		);

	foreach my $helper ( @helpers ) {
		no strict 'refs';
		my( $name, $n ) = @$helper;
		my $value = cursor_shape( $n );
		*{$name} = sub () { $value };
		_export( $name, 'cursor' );
		}
	}

BEGIN {
	my @colors = qw( black red green yellow blue magenta cyan white );
	my %colors = map { state $n = 0; $_ => $n++ } @colors;

	my @groups = (
		[ qw(  30 text        %s  ) ],
		[ qw(  90 text bright %s  ) ],
		[ qw(  40 bg          %s  ) ],
		[ qw( 100 bg   bright %s  ) ],
		);

	foreach my $group ( @groups ) {
		my $offset  = shift @$group;
		my $template = join "_", @$group;

		foreach my $i ( 0 .. $#colors ) {
			no strict 'refs';
			my $name = sprintf $template, $colors[$i];
			my $value = _seq( 'm', $offset + $i );
			*{$name} = sub () { $value };

			# The tag is text or bg. The bright colors also go in their
			# own bright tag.
			_export( $name, $group->[0] );
			push $EXPORT_TAGS{bright}->@*, $name if $group->[1] eq 'bright';
			}
		}

	# Most people call bright black gray (or grey), so give it those
	# names too. Copy the value from the bright_black sub so they can't
	# drift apart.
	foreach my $prefix ( qw( text bg ) ) {
		no strict 'refs';
		my $value = __PACKAGE__->can( "${prefix}_bright_black" )->();
		foreach my $spelling ( qw( gray grey ) ) {
			my $name = "${prefix}_$spelling";
			*{$name} = sub () { $value };
			_export( $name, $prefix );
			push $EXPORT_TAGS{bright}->@*, $name;
			}
		}

	my @secondary_colors = (
		[ 'orange', [ 0xFF, 0x8C, 0x00 ] ],
		);

	foreach my $tuple ( @secondary_colors ) {
		no strict 'refs';
		my( $color, $rgb ) = $tuple->@*;

		# Each sub needs its own variable to close over. If they shared
		# one, reassigning it would change what the other returns.
		my $text_name  = "text_$color";
		my $text_value = text_rgb( $rgb->@* );
		*{$text_name} = sub () { $text_value };
		_export( $text_name, 'text' );

		my $bg_name  = "bg_$color";
		my $bg_value = bg_rgb( $rgb->@* );
		*{$bg_name} = sub () { $bg_value };
		_export( $bg_name, 'bg' );
		}
	}

# Finding useful colors. See the section with that name in the docs.
BEGIN {
	my @groups = (
		# EXPORT_TAG  NAMES
		[ qw( text    text_color_request text_get_color text_contrasting_color text_is_dark text_is_light ) ],
		[ qw( bg      bg_color_request   bg_get_color   bg_contrasting_color   bg_is_dark   bg_is_light is_dark_background ) ],
		[ qw( color   luminance contrast_ratio readable_color palette_color_request palette_get_color ) ],
		);

	foreach my $group ( @groups ) {
		my( $export_tag, @names ) = @$group;
		_export( $_, $export_tag ) for @names;
		}
	}

sub _osc_text () { 10 }  # the OSC number for the default text color
sub _osc_bg   () { 11 }  # the OSC number for the default background color

# The terminal answers these on its input with
# OSC N ; rgb:RRRR/GGGG/BBBB ST, where N is the same OSC number.
sub text_color_request () { _color_request( _osc_text() ) }
sub bg_color_request   () { _color_request( _osc_bg()   ) }

sub _color_request ( $n ) { OSC() . $n . ';?' . ST() }

sub text_get_color ( $timeout = 0.5 ) { _get_terminal_color( _osc_text(), $timeout ) }
sub bg_get_color   ( $timeout = 0.5 ) { _get_terminal_color( _osc_bg(),   $timeout ) }

# The terminal answers this one with OSC 4 ; N ; rgb:RRRR/GGGG/BBBB ST,
# so "4;N" takes the place of the OSC number. The terminal's N has no
# leading zeros, so take them off to match it.
sub _osc_palette ( $n ) { '4;' . ( 0 + $n ) }

sub palette_color_request ( $n ) {
	return '' unless _check_256( $n );
	_color_request( _osc_palette( $n ) );
	}

sub palette_get_color ( $n, $timeout = 0.5 ) {
	return unless _check_256( $n );
	_get_terminal_color( _osc_palette( $n ), $timeout );
	}

# The last answer for each OSC number. An empty array means that Antsy
# asked but the terminal didn't answer.
my %terminal_color;

# Always ask the terminal. No answer doesn't replace an earlier color.
sub _get_terminal_color ( $n, $timeout ) {
	my $reply = _ask_terminal( _color_request( $n ), qr/\e\]$n;.*?(?:\a|\e\\)/s, $timeout );
	my @rgb   = _parse_color_report( $n, $reply );
	$terminal_color{$n} = [ @rgb ] if @rgb or not $terminal_color{$n};
	@rgb;
	}

# Ask the terminal only if Antsy hasn't asked for this color before.
sub _terminal_color ( $n ) {
	_get_terminal_color( $n, 0.5 ) unless $terminal_color{$n};
	$terminal_color{$n}->@*;
	}

# Send a query to the terminal and return its reply, which is complete
# when it matches $end. Raw mode keeps the reply from being echoed and
# lets it arrive without a newline. Some terminals never answer, so give
# up after $timeout seconds without a character.
sub _ask_terminal ( $query, $end, $timeout ) {
	state $have_readkey = eval { require Term::ReadKey };
	unless( $have_readkey ) {
		carp "Asking the terminal for its colors needs Term::ReadKey";
		return '';
		}

	open my $tty, '+<', '/dev/tty' or do {
		carp "Couldn't open /dev/tty to ask the terminal for its colors: $!";
		return '';
		};
	my $old = select $tty; $| = 1; select $old;

	Term::ReadKey::ReadMode( 'raw', $tty );
	print { $tty } $query;
	my $reply = '';
	while( defined( my $char = Term::ReadKey::ReadKey( $timeout, $tty ) ) ) {
		$reply .= $char;
		last if $reply =~ $end;
		}
	Term::ReadKey::ReadMode( 'restore', $tty );

	$reply;
	}

# Each component has 2 or 4 hex digits. Scale them to 0-255.
sub _parse_color_report ( $n, $reply ) {
	state $hex = qr/((?:[0-9a-f]{2}){1,2})/i;
	my @components = $reply =~ m{\e\]$n;rgb:$hex/$hex/$hex(?:\a|\e\\)} or return;
	map { int( 255 * hex( $_ ) / ( 16 ** length( $_ ) - 1 ) + 0.5 ) } @components;
	}

sub text_contrasting_color () {
	my @bg = _terminal_color( _osc_bg() ) or return '';
	text_rgb( _black_or_white( @bg ) );
	}

sub bg_contrasting_color () {
	my @text = _terminal_color( _osc_text() ) or return '';
	bg_rgb( _black_or_white( @text ) );
	}

sub text_is_dark  () { my @rgb = _terminal_color( _osc_text() ) or return; _is_dark( @rgb ) ? 1 : 0 }
sub text_is_light () { my @rgb = _terminal_color( _osc_text() ) or return; _is_dark( @rgb ) ? 0 : 1 }
sub bg_is_dark    () { my @rgb = _terminal_color( _osc_bg()   ) or return; _is_dark( @rgb ) ? 1 : 0 }
sub bg_is_light   () { my @rgb = _terminal_color( _osc_bg()   ) or return; _is_dark( @rgb ) ? 0 : 1 }

sub is_dark_background () { bg_is_dark() }

# A color is dark if it contrasts more with white than with black.
sub _is_dark ( @rgb ) {
	contrast_ratio( \@rgb, [ 255, 255, 255 ] ) > contrast_ratio( \@rgb, [ 0, 0, 0 ] );
	}

# Whichever contrasts more with the color
sub _black_or_white ( @rgb ) { _is_dark( @rgb ) ? ( 255, 255, 255 ) : ( 0, 0, 0 ) }

# The luminance and contrast ratio formulas are from the WCAG.
sub luminance ( $r, $g, $b ) {
	return unless _check_rgb( [ $r, $g, $b ] );
	my( $red, $green, $blue ) = map { _linear( $_ ) } $r, $g, $b;
	0.2126 * $red + 0.7152 * $green + 0.0722 * $blue;
	}

sub contrast_ratio ( $rgb1, $rgb2 ) {
	return unless _check_rgb( $rgb1 ) and _check_rgb( $rgb2 );
	my( $darker, $lighter ) = sort { $a <=> $b } map { luminance( @$_ ) } $rgb1, $rgb2;
	( $lighter + 0.05 ) / ( $darker + 0.05 );
	}

# Search for the lightness closest to the original one that's readable.
# Either black or white has a ratio of at least 4.58 with any color, so
# there's always an answer.
sub readable_color ( $rgb, $bg_rgb ) {
	return unless _check_rgb( $rgb ) and _check_rgb( $bg_rgb );
	return @$rgb if contrast_ratio( $rgb, $bg_rgb ) >= 4.5;

	my( $unreadable, $u, $v ) = _rgb_to_oklab( @$rgb );
	my $readable = _is_dark( @$bg_rgb ) ? 1 : 0;
	my @readable = _black_or_white( @$bg_rgb );

	foreach ( 1 .. 20 ) {
		my $lightness = ( $readable + $unreadable ) / 2;
		my @try = _oklab_to_rgb( $lightness, $u, $v );
		if( contrast_ratio( \@try, $bg_rgb ) >= 4.5 ) {
			$readable = $lightness;
			@readable = @try;
			}
		else {
			$unreadable = $lightness;
			}
		}

	@readable;
	}

# Convert an sRGB component from 0-255 to linear light from 0 to 1, and
# back again.
sub _linear ( $n ) {
	my $c = $n / 255;
	$c <= 0.04045 ? $c / 12.92 : ( ( $c + 0.055 ) / 1.055 ) ** 2.4;
	}

sub _unlinear ( $c ) {
	$c = $c < 0 ? 0 : $c > 1 ? 1 : $c;
	my $n = $c <= 0.0031308 ? $c * 12.92 : 1.055 * $c ** ( 1 / 2.4 ) - 0.055;
	int( 255 * $n + 0.5 );
	}

# Oklab is a color space where changing the lightness doesn't appear to
# change the hue. It has a lightness from 0 to 1 and two color axes,
# usually called a and b. The hue is the angle of those two, and the
# chroma is their length. See https://bottosson.github.io/posts/oklab/,
# where these numbers come from.
sub _rgb_to_oklab ( @rgb ) {
	my( $red, $green, $blue ) = map { _linear( $_ ) } @rgb;

	my( $l, $m, $s ) = map { $_ ** ( 1 / 3 ) } (
		0.4122214708 * $red + 0.5363325363 * $green + 0.0514459929 * $blue,
		0.2119034982 * $red + 0.6806995451 * $green + 0.1073969566 * $blue,
		0.0883024619 * $red + 0.2817188376 * $green + 0.6299787005 * $blue,
		);

	return (
		0.2104542553 * $l + 0.7936177850 * $m - 0.0040720468 * $s,
		1.9779984951 * $l - 2.4285922050 * $m + 0.4505937099 * $s,
		0.0259040371 * $l + 0.7827717662 * $m - 0.8086757660 * $s,
		);
	}

sub _oklab_to_linear ( $lightness, $u, $v ) {
	my( $l, $m, $s ) = map { $_ ** 3 } (
		$lightness + 0.3963377774 * $u + 0.2158037573 * $v,
		$lightness - 0.1055613458 * $u - 0.0638541728 * $v,
		$lightness - 0.0894841775 * $u - 1.2914855480 * $v,
		);

	return (
		 4.0767416621 * $l - 3.3077115913 * $m + 0.2309699292 * $s,
		-1.2684380046 * $l + 2.6097574011 * $m - 0.3413193965 * $s,
		-0.0041960863 * $l - 0.7034186147 * $m + 1.7076147010 * $s,
		);
	}

# Some Oklab colors don't fit in sRGB. For those, use the most chroma
# that does fit, which keeps the lightness and the hue.
sub _oklab_to_rgb ( $lightness, $u, $v ) {
	my $fits = sub ( $scale ) {
		not grep { $_ < -0.0001 or $_ > 1.0001 }
			_oklab_to_linear( $lightness, $scale * $u, $scale * $v );
		};

	my $scale = 1;
	unless( $fits->( $scale ) ) {
		my( $low, $high ) = ( 0, 1 );
		foreach ( 1 .. 20 ) {
			$scale = ( $low + $high ) / 2;
			$fits->( $scale ) ? ( $low = $scale ) : ( $high = $scale );
			}
		$scale = $low;
		}

	map { _unlinear( $_ ) } _oklab_to_linear( $lightness, $scale * $u, $scale * $v );
	}

=head2 Character shortcuts

=over 4

=item * BELL - \007

=item * CSI - ESC [

=item * ESC - \x1b

=item * OSC - ESC ]

=item * ST - the string terminator. Antsy uses BELL, but ESC \ is also valid

=item * SP - literal space

=back

=cut

sub BELL () { "\007" }
sub CSI  () { ESC() . '[' }
sub ESC  () { "\x1b" }
sub OSC  () { ESC() . ']' }
sub SP   () { ' ' }
sub ST   () { BELL() }

=head2 Terminal-specific codes

=head3 iTerm2

iTerm2 supports proprietary escape sequences. Except for the link
functions and the ones that mark a shell prompt, these work only in
iTerm2.

=over 4

=item * iterm_bg_color()

=item * iterm_fg_color()

Ask iTerm2 for its background color (C<OSC 4 ; -2 ; ? ST>) or foreground
color (C<OSC 4 ; -1 ; ? ST>). These return an array reference of the
red, green, and blue values. Each one is a string of 2 or 4 hexadecimal
digits, such as C<ff> or C<ffff>. If this isn't iTerm2 (which also
carps), or iTerm2 doesn't answer within half a second, each value is
undef.

These have the same need for F</dev/tty> and L<Term::ReadKey> as
C<text_get_color> and C<bg_get_color>, which aren't just for iTerm2 and
return numbers from 0 to 255.

=cut

sub _iterm_id { 'iTerm.app' }

sub _is_term_type ( $id ) {
	( $ENV{TERM_PROGRAM} // '' ) =~ m/\A\Q$id\E\z/;
	}

sub _is_iterm { _is_term_type( _iterm_id() ) }

# The name of the function that the program called, for warnings, no
# matter how many other Antsy functions are in between.
sub _called_sub () {
	my $level = 0;
	$level++ while caller( $level ) eq __PACKAGE__;
	( caller( $level ) )[3];
	}

sub _iterm_seq ( $command, @args ) {
	unless( _is_iterm() ) {
		my $sub = _called_sub();
		carp( "$sub only works in iTerm2" );
		return;
		}

	OSC() . join( ';', @args, '' ) . $command . ST();
	}

# Outside iTerm2 there's no query to send, so don't wait for an answer.
sub _iterm_rgb_query ( $type ) {
	state $ST     = qr/ ( \007 | \x1b \\ ) /xn;
	state $report = qr|rgb:(.+?)/(.+?)/(.+?)$ST|;

	my $query    = _iterm_seq( '?', 4, $type );
	my $response = defined $query ? _ask_terminal( $query, $report, 0.5 ) : '';
	my( $r, $g, $b ) = $response =~ $report;
	[ $r, $g, $b ]
	}

sub iterm_bg_color () { _iterm_rgb_query( -2 ) } # OSC 4 ; -2; ? ST
sub iterm_fg_color () { _iterm_rgb_query( -1 ) } # OSC 4 ; -1; ? ST

=item * iterm_start_link( URL [, ID] )

=item * iterm_end_link()

Mark some text as a clickable URL.
OSC 8 ; [params] ; [url] ST id is only param

An undefined URL, a URL or ID with a control character, or an ID with a
semicolon or colon carps and returns nothing.

=item * iterm_linked_text( TEXT, URL [, ID] )

Return TEXT as a clickable URL. If C<iterm_start_link> wouldn't take the
URL or ID, this carps and returns TEXT without the link.

=cut

sub iterm_start_link ( $url, $id = undef ) {
	return unless _check_text( $url );
	if( defined $id and $id =~ /[\x00-\x1f\x7f;:]/ ) {
		carp _called_sub() . " needs an ID without control characters, semicolons, or colons";
		return;
		}

	$id = defined $id ? "id=$id" : '';
	OSC() . 8 . ';' . $id . ';' . $url . ST();
	}

sub iterm_end_link () { OSC() . 8 . ';;' . ST() }

sub iterm_linked_text ( $text, $url, $id = undef ) {
	my $start = iterm_start_link( $url, $id ) // return $text;
	$start . $text . iterm_end_link();
	}

=item * mark_prompt

=item * mark_command_start

=item * mark_command_executed

=item * mark_command_finished( [ STATUS ] )

Mark the parts of a shell session, so the terminal can do things such as
jump from one prompt to the next. Print C<mark_prompt> right before the
prompt, C<mark_command_start> right after it, C<mark_command_executed>
right before the command's output, and C<mark_command_finished> right
after the output:

	print Antsy::mark_prompt(), 'prompt% ', Antsy::mark_command_start();
	my $command = <STDIN>;
	print Antsy::mark_command_executed();
	system $command;
	print Antsy::mark_command_finished( $? >> 8 );

STATUS is the command's exit status, from 0 to 255. Any other STATUS
carps and returns nothing. Leave it out only if the command never ran.

These sequences come from the FinalTerm terminal, and iTerm2 isn't the
only terminal that uses them, so these functions don't check for iTerm2.

=cut

# OSC 133 ; A ST
# OSC 133 ; B ST
# OSC 133 ; C ST
# OSC 133 ; D ST
# OSC 133 ; D ; [status] ST
sub mark_prompt           () { OSC() . '133;A' . ST() }
sub mark_command_start    () { OSC() . '133;B' . ST() }
sub mark_command_executed () { OSC() . '133;C' . ST() }
sub mark_command_finished ( $status = undef ) {
	return OSC() . '133;D' . ST() unless defined $status;
	unless( $status =~ /\A[0-9]{1,3}\z/ and $status <= 255 ) {
		carp "Bad exit status <$status>. Should be a whole number from 0 to 255";
		return;
		}

	OSC() . "133;D;$status" . ST();
	}

=item * iterm_set_cursor_shape( N )

Change the cursor shape the iTerm2 way (C<OSC 1337 ; CursorShape=N ST>):

=over 4

=item * 0 Block

=item * 1 Vertical bar

=item * 2 Underline

=back

Any other N carps and returns nothing. These numbers aren't the same as
the standard ones that C<cursor_shape> uses, which work in iTerm2 and
most other terminals; see "Changing the cursor shape".

=item * iterm_set_block_cursor

=item * iterm_set_bar_cursor

=item * iterm_set_underline_cursor

Change the cursor to a block, a vertical bar, or an underline. Like the
other iTerm2 functions, these work only in iTerm2; anywhere else, they
carp and return nothing.

=cut

# An OSC sequence that Antsy sends only to iTerm2
sub _iterm_osc ( $content ) {
	unless( _is_iterm() ) {
		my $sub = _called_sub();
		carp( "$sub only works in iTerm2" );
		return;
		}

	OSC() . $content . ST()
	}

sub _osc_1337 ( $content ) { _iterm_osc( "1337;$content" ) }

# The base64 version of the text's UTF-8
sub _base64 ( $text ) {
	utf8::encode( $text );
	encode_base64( $text, '' );
	}

# Send the text as base64. Nothing is sent for undef, since the empty
# string erases whatever the sequence sets.
sub _osc_1337_base64 ( $prefix, $text ) {
	unless( defined $text ) {
		carp _called_sub() . " needs a defined value";
		return;
		}

	_osc_1337( $prefix . _base64( $text ) );
	}

# Carps and returns false if the text has a control character. That could
# end the sequence early, and the terminal would act on what's left.
sub _check_text ( $text ) {
	return 1 if defined $text and $text !~ /[\x00-\x1f\x7f]/;
	carp _called_sub() . " needs text without control characters";
	return 0;
	}

# OSC 1337 ; CursorShape=[N] ST
sub _iterm_set_cursor ( $n ) {
	unless( grep { $n eq $_ } 0 .. 2 ) {
		carp "The cursor type can be 0, 1, or 2, but you specified <$n>";
		return;
		}

	_osc_1337( "CursorShape=$n" );
	}

sub iterm_set_cursor_shape ( $n ) { _iterm_set_cursor( $n ) }

sub iterm_set_block_cursor ()     { state $s = _iterm_set_cursor(0); $s }
sub iterm_set_bar_cursor ()       { state $s = _iterm_set_cursor(1); $s }
sub iterm_set_underline_cursor () { state $s = _iterm_set_cursor(2); $s }

=item * set_mark

Same as Command-Shift-M. Mark the current location and jump back to it
with Command-Shift-J.

=cut

# OSC 1337 ; SetMark ST
sub set_mark () { state $s = _osc_1337( 'SetMark' ); $s }

=item * steal_focus

Bring the window to the foreground.

=cut

# OSC 1337 ; StealFocus ST
sub steal_focus () { state $s = _osc_1337( 'StealFocus' ); $s }

=item * clear_scrollback_history

Erase the scrollback history.

=cut

# OSC 1337 ; ClearScrollback ST
sub clear_scrollback_history () { state $s = _osc_1337( 'ClearScrollback' ); $s }

=item * post_notification( TEXT )

Show TEXT in a macOS notification. Both iTerm2 and macOS have settings
that can keep it from appearing, and Antsy can't tell if they do. iTerm2
uses the same sequence for its progress bar, so a TEXT that is C<4> or
starts with C<4;> carps and returns nothing.

=cut

# OSC 9 ; [text] ST
sub post_notification ( $text ) {
	return unless _check_text( $text );
	if( $text =~ /\A4(?:;|\z)/ ) {
		carp "iTerm2 would show <$text> as a progress bar instead of a notification";
		return;
		}

	_iterm_osc( "9;$text" );
	}

=item * post_rich_notification( KEY => VALUE, ... )

Show a macOS notification that has more than one part. The same settings
that can hide C<post_notification> can hide this one:

	print Antsy::post_rich_notification(
		title   => 'Build',
		message => 'All tests passed',
		);

Use at least one of these keys. No keys, any other key, or an undefined
value carps and returns nothing:

=over 4

=item * C<title>

=item * C<subtitle>

=item * C<message>

=item * C<image>, the path to an image file on the Mac running iTerm2

=back

Each value is a character string, which Antsy encodes as UTF-8.

=cut

# OSC 1337 ; Notification=[key]=[base64] ; [key]=[base64] ... ST
sub post_rich_notification ( %value_for ) {
	my @keys = qw( title subtitle message image );

	unless( %value_for ) {
		carp "post_rich_notification needs at least one of <@keys>";
		return;
		}
	foreach my $key ( sort keys %value_for ) {
		unless( grep { $key eq $_ } @keys ) {
			carp "Bad notification key <$key>. Should be one of <@keys>";
			return;
			}
		unless( defined $value_for{$key} ) {
			carp "post_rich_notification needs a defined value for <$key>";
			return;
			}
		}

	_osc_1337( 'Notification=' . join ';',
		map { "$_=" . _base64( $value_for{$_} ) }
		grep { exists $value_for{$_} } @keys
		);
	}

=item * progress_bar( PERCENT )

=item * progress_bar_error( [ PERCENT ] )

=item * progress_bar_paused( [ PERCENT ] )

=item * progress_bar_indeterminate

=item * progress_bar_clear

Show iTerm2's progress bar, change it to show an error or a pause, show
that something is happening without saying how much is done, or take the
bar away.

PERCENT is a whole number from 0 to 100, so use C<int> if you calculate
it. Anything else carps and returns nothing. Without a PERCENT,
C<progress_bar_paused> keeps the amount that's already there.

iTerm2 can hide a bar that hasn't changed for 15 seconds, so print it
again at least that often. Print C<progress_bar_clear> when you're done.

=cut

# OSC 9 ; 4 ; [state] ST
# OSC 9 ; 4 ; [state] ; [percent] ST
sub _progress_bar ( $state, @percent ) {
	foreach my $percent ( map { $_ // '' } @percent ) {
		next if $percent =~ /\A(?:[0-9]{1,2}|100)\z/;
		carp "Bad percentage <$percent>. Should be a whole number from 0 to 100";
		return;
		}

	_iterm_osc( join ';', 9, 4, $state, @percent );
	}

sub progress_bar_clear         ()                   { _progress_bar( 0 ) }
sub progress_bar               ( $percent )         { _progress_bar( 1, $percent ) }
sub progress_bar_error         ( $percent = undef ) { _progress_bar( 2, $percent // () ) }
sub progress_bar_indeterminate ()                   { _progress_bar( 3 ) }
sub progress_bar_paused        ( $percent = undef ) { _progress_bar( 4, $percent // () ) }

=item * set_current_directory( DIRECTORY )

Tell iTerm2 what the current directory is, which helps it find the files
that you Command-click.

=cut

# OSC 1337 ; CurrentDir=[directory] ST
sub set_current_directory ( $directory ) {
	return unless _check_text( $directory );
	_osc_1337( "CurrentDir=$directory" );
	}

=item * change_profile( NAME )

Switch the session to the iTerm2 profile with that name.

=cut

# OSC 1337 ; SetProfile=[name] ST
sub change_profile ( $name ) {
	return unless _check_text( $name );
	_osc_1337( "SetProfile=$name" );
	}

=item * start_copy_to_clipboard( [ NAME ] )

=item * end_copy_to_clipboard

Copy everything that you print between these to the clipboard. NAME can
be C<rule>, C<find>, or C<font>, for the clipboards that macOS uses for
those. Leave it out for the usual one. Any other NAME carps and returns
nothing.

=cut

# OSC 1337 ; CopyToClipboard=[name] ST
# OSC 1337 ; EndCopy ST
sub start_copy_to_clipboard ( $name = '' ) {
	unless( grep { $name eq $_ } '', qw( rule find font ) ) {
		carp "Bad clipboard name <$name>. Should be one of <rule find font>, or nothing";
		return;
		}

	_osc_1337( "CopyToClipboard=$name" );
	}

sub end_copy_to_clipboard () { _osc_1337( 'EndCopy' ) }

=item * change_color_palette( KEY, VALUE )

Change one of the session's colors. KEY is one of these. Any other KEY
carps and returns nothing:

=over 4

=item * C<fg>, C<bg>, C<bold>, C<link>, C<match>, C<selfg>, C<selbg>,
C<curfg>, C<curbg>, C<underline>, C<badge>, or C<tab>

=item * C<black>, C<red>, C<green>, C<yellow>, C<blue>, C<magenta>,
C<cyan>, or C<white>, or one of those with C<br_> in front for the bright
version

=item * C<preset>, where VALUE is the name of a color preset

=back

VALUE is the new color, which Antsy doesn't check beyond refusing control
characters:

=over 4

=item * three or six hexadecimal digits, such as C<fff> or C<f0f0f0>

=item * those digits after a color space (C<srgb>, C<rgb>, or C<p3>),
such as C<p3:f0f0f0>

=item * C<i:N>, to follow the color with that number, from 0 to 255, in
the palette

=item * C<default>, only for C<tab>, to go back to the usual color

=back

=cut

# OSC 1337 ; SetColors=[key]=[value] ST
sub change_color_palette ( $key, $value ) {
	state $keys = [
		qw( fg bg bold link match selfg selbg curfg curbg underline badge tab preset ),
		map { ( $_, "br_$_" ) } qw( black red green yellow blue magenta cyan white ),
		];
	unless( grep { $key eq $_ } @$keys ) {
		carp "Bad color key <$key>. Should be one of <@$keys>";
		return;
		}
	return unless _check_text( $value );

	_osc_1337( "SetColors=$key=$value" );
	}

=item * add_annotation( TEXT [, LENGTH [, X, Y ] ] )

=item * add_hidden_annotation( TEXT [, LENGTH [, X, Y ] ] )

Attach a note to some text in the terminal. LENGTH is the number of
cells to annotate, which is the rest of the line if you leave it out. X
and Y are where the annotation starts, which is the cursor position if
you leave them out. C<add_annotation> opens the note right away, and
C<add_hidden_annotation> doesn't.

A TEXT with a C<|> in it, or a number that isn't a whole number, carps
and returns nothing.

=cut

# The length goes before the text only when there are no coordinates:
# OSC 1337 ; AddAnnotation=[text] ST
# OSC 1337 ; AddAnnotation=[length] | [text] ST
# OSC 1337 ; AddAnnotation=[text] | [length] | [x] | [y] ST
sub _annotation ( $command, $text, @numbers ) {
	return unless _check_text( $text );
	if( $text =~ /\|/ ) {
		carp "An annotation can't have a | in it, but you specified <$text>";
		return;
		}

	my $whole = grep { defined $_ and /\A[0-9]+\z/ } @numbers;
	unless( $whole == @numbers and grep { $whole == $_ } 0, 1, 3 ) {
		carp "After the text, an annotation takes nothing, a length, or a length, x, and y, all whole numbers";
		return;
		}

	my @parts = @numbers == 1 ? ( @numbers, $text ) : ( $text, @numbers );
	_osc_1337( "$command=" . join '|', @parts );
	}

sub add_annotation        ( $text, @numbers ) { _annotation( 'AddAnnotation',       $text, @numbers ) }
sub add_hidden_annotation ( $text, @numbers ) { _annotation( 'AddHiddenAnnotation', $text, @numbers ) }

=item * hide_cursor_guide

=item * show_cursor_guide

=cut

# OSC 1337 ; HighlightCursorLine=[boolean] ST
sub hide_cursor_guide () { state $s = _osc_1337( 'HighlightCursorLine=no'  ); $s }
sub show_cursor_guide () { state $s = _osc_1337( 'HighlightCursorLine=yes' ); $s }

=item * iterm_attention

Play with the dock icon.

=over 4

=item * fireworks - animation at the cursor

=item * no - stop bouncing the dock icon

=item * once - bounce the dock icon once

=item * yes - bounce the dock indefinitely

=back

=cut

=item * iterm_bounce_dock_icon

Bounce the Dock icon, continuously

=item * iterm_bounce_dock_icon_once

Bounce the Dock icon, only once

=item * iterm_unbounce_dock_icon

Stop bouncing the Dock icon

=item * iterm_fireworks

Show animated fireworks.

=cut


# OSC 1337 ; RequestAttention=[value] ST
sub iterm_attention ( $value ) {
	state $allowed = do {
		my %hash = map { $_, 1 } qw( fireworks no once yes );
		\%hash;
		};
	unless( exists $allowed->{$value} ) {
		carp "iterm_attention argument can be one of <@{[ join ',', sort keys %$allowed ]}>, but you specified <$value>";
		return;
		}

	_osc_1337( "RequestAttention=$value" );
	}
sub iterm_bounce_dock_icon      { iterm_attention( 'yes' )  }
sub iterm_bounce_dock_icon_once { iterm_attention( 'once' ) }
sub iterm_unbounce_dock_icon    { iterm_attention( 'no' )   }
sub iterm_fireworks             { iterm_attention( 'fireworks' )  }

=item * background_image_file( [ FILE ] )

Use the image in FILE as the session's background, or remove the
background image if you leave out FILE. iTerm2 asks the user first. FILE
is a character string, which Antsy encodes as UTF-8. An undefined value
carps and returns nothing.

=cut

# OSC 1337 ; SetBackgroundImageFile=[base64] ST
sub background_image_file ( $file = '' ) { _osc_1337_base64( 'SetBackgroundImageFile=', $file ) }

=item * report_cell_cell

OSC 1337 ; ReportCellSize ST
The terminal responds with either:

OSC 1337 ; ReportCellSize=[height];[width] ST
Or, in newer versions:

OSC 1337 ; ReportCellSize=[height];[width];[scale] ST
[scale] gives the number of pixels (physical units) to points (logical units). 1.0 means non-retina, 2.0 means retina. It could take other values in the future.

[height] and [width] are floating point values giving the size in points of a single character cell. For example:

OSC 1337 ; ReportCellSize=17.50;8.00;2.0 ST

=item * copy_to_pasteboard( TEXT )

Put TEXT on the system's pasteboard, without printing it. TEXT is a
character string, which Antsy encodes as UTF-8. An undefined value carps
and returns nothing.

=cut

# OSC 1337 ; Copy=:[base64] ST
sub copy_to_pasteboard ( $text ) { _osc_1337_base64( 'Copy=:', $text ) }

=item * report_variable

Each iTerm2 session has internal variables (as described in Scripting Fundamentals). This escape sequence reports a variable's value:

OSC 1337 ; ReportVariable=[base64] ST
Where [base64] is a base64-encoded variable name, like session.name. It responds with:

OSC 1337 ; ReportVariable=[base64] ST
Where [base64] is a base64-encoded value.

https://iterm2.com/documentation-scripting-fundamentals.html

=item * badge( FORMAT )

Set the L<badge|https://iterm2.com/documentation-badges.html>, the large
label in the top right of the session. FORMAT can include iTerm2's
variables, so use single quotes to keep the backslashes:

	print Antsy::badge( '\(session.name)' );

The empty string removes the badge. FORMAT is a character string, which
Antsy encodes as UTF-8. An undefined value carps and returns nothing.

=cut

# OSC 1337 ; SetBadgeFormat=[base64] ST
sub badge ( $format ) { _osc_1337_base64( 'SetBadgeFormat=', $format ) }

=item * set_user_variable( NAME, VALUE )

Set one of iTerm2's
L<user-defined variables|https://iterm2.com/documentation-scripting-fundamentals.html>
for this session. Put C<user.> in front of NAME to use it in places such
as the badge, which changes whenever the variable does:

	print Antsy::badge( '\(user.gitBranch)' );
	print Antsy::set_user_variable( 'gitBranch', 'master' );

NAME can have ASCII letters, digits, and underscores, but can't start
with a digit. VALUE is a character string, which Antsy encodes as UTF-8.
Any other NAME, or an undefined VALUE, carps and returns nothing.

=cut

# OSC 1337 ; SetUserVar=[name]=[base64] ST
sub set_user_variable ( $name, $value ) {
	$name //= '';
	unless( $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/ ) {
		carp "Bad variable name <$name>. Should be letters, digits, and underscores";
		return;
		}

	_osc_1337_base64( "SetUserVar=$name=", $value );
	}

=item * downloads

https://iterm2.com/documentation-images.html

The width and height are given as a number followed by a unit, or the word "auto".

iTerm2 extends the xterm protocol with a set of proprietary escape sequences. In general, the pattern is:

ESC ] 1337 ; key = value ^G
Whitespace is shown here for ease of reading: in practice, no spaces should be used.

For file transfer and inline images, the code is:

ESC ] 1337 ; File = [arguments] : base-64 encoded file contents ^G
The arguments are formatted as key=value with a semicolon between each key-value pair. They are described below:

Key		Description of value
name	  	base-64 encoded filename. Defaults to "Unnamed file".
size	  	File size in bytes. The file transfer will be canceled if this size is exceeded.
width	  	Optional. Width to render. See notes below.
height	  	Optional. Height to render. See notes below.
preserveAspectRatio	  	Optional. If set to 0, then the image's inherent aspect ratio will not be respected; otherwise, it will fill the specified width and height as much as possible without stretching. Defaults to 1.
inline	  	Optional. If set to 1, the file will be displayed inline. Otherwise, it will be downloaded with no visual representation in the terminal session. Defaults to 0.
N: N character cells.
Npx: N pixels.
N%: N percent of the session's width or height.
auto: The image's inherent size will be used to determine an appropriate dimension.
More on File Transfers
By omitting the inline argument (or setting its value to 0), files will be downloaded and saved in the Downloads folder instead of being displayed inline. Any kind of file may be downloaded, but only images will display inline. Any image format that macOS supports will display inline, including PDF, PICT, EPS, or any number of bitmap data formats (PNG, GIF, etc.). A new menu item titled Downloads will be added to the menu bar after a download begins, where progress can be monitored and the file can be located, opened, or removed.

If the file's size exceeds the declared size, the transfer may be canceled. This is a security measure to prevent a download gone wrong from using unbounded memory.

=item * uploads

To request the user select one or more files to upload, send:

OSC 1337 ; RequestUpload=format=[type] ST
In the future the [type] may be configurable, but for now it must always be tgz, which is a tar and gzipped file.

When iTerm2 receives this it will respond with a status of ok or abort followed by a newline. If the status is ok then it will be followed by a base-64 encoded tar.gz file.

If the user selects multiple files they will be placed in a directory within the tar file.

=item * set_touchbar_key_labels( KEY, LABEL )

Change the label of a key on the Touch Bar. KEY is C<F1> to C<F24>, or
C<status> for the status button. Any other KEY carps and returns nothing.

=item * push_touchbar_key_labels( [ NAME ] )

=item * pop_touchbar_key_labels( [ NAME ] )

Save the current Touch Bar labels on a stack, and restore them. If you
give a NAME (in ASCII) when you push, popping that NAME also pops
anything pushed after it.

=cut

# OSC 1337 ; SetKeyLabel=[key]=[label] ST
sub set_touchbar_key_labels ( $key, $label ) {
	unless( $key =~ /\A(?:F(?:[1-9]|1[0-9]|2[0-4])|status)\z/ ) {
		carp "Bad Touch Bar key <$key>. Should be F1 to F24, or status";
		return;
		}
	return unless _check_text( $label );

	_osc_1337( "SetKeyLabel=$key=$label" );
	}

# OSC 1337 ; PushKeyLabels ST
# OSC 1337 ; PushKeyLabels=[name] ST
# OSC 1337 ; PopKeyLabels ST
# OSC 1337 ; PopKeyLabels=[name] ST
sub _touchbar_stack ( $command, $name ) {
	return _osc_1337( $command ) unless defined $name;
	return unless _check_text( $name );
	_osc_1337( "$command=$name" );
	}

sub push_touchbar_key_labels ( $name = undef ) { _touchbar_stack( 'PushKeyLabels', $name ) }
sub pop_touchbar_key_labels  ( $name = undef ) { _touchbar_stack( 'PopKeyLabels',  $name ) }

=item * unicode_version( VERSION [, NAME ] )

Choose which version of Unicode iTerm2 uses to decide how wide each
character is. VERSION is one of these. Any other value carps and returns
nothing:

=over 4

=item * C<8> or C<9>

=item * C<push>, to save the current version on a stack

=item * C<pop>, to restore it

=back

If you give a NAME when you push, popping that NAME also pops anything
pushed after it. A NAME with C<8> or C<9> carps and returns nothing.

=cut

# OSC 1337 ; UnicodeVersion=[version] ST
# OSC 1337 ; UnicodeVersion=[push or pop] [name] ST
sub unicode_version ( $version, $name = undef ) {
	unless( grep { $version eq $_ } qw( 8 9 push pop ) ) {
		carp "Bad Unicode version <$version>. Should be one of <8 9 push pop>";
		return;
		}
	return _osc_1337( "UnicodeVersion=$version" ) unless defined $name;

	unless( $version eq 'push' or $version eq 'pop' ) {
		carp "unicode_version takes a name only with push or pop";
		return;
		}
	return unless _check_text( $name );

	_osc_1337( "UnicodeVersion=$version $name" );
	}

=back

=head1 SEE ALSO

=over 4

=item * Everything you never wanted to know about ANSI escape codes https://notes.burke.libbey.me/ansi-escape-codes/

=item * https://gist.github.com/fnky/458719343aabd01cfb17a3a4f7296797

=item * iTerm2 ANSI codes https://iterm2.com/documentation-escape-codes.html

=back

=head1 SOURCE AVAILABILITY

This source is in GitHub:

	https://github.com/briandfoy/antsy

=head1 AUTHOR

brian d foy, C<< <briandfoy@pobox.com> >>

=head1 COPYRIGHT AND LICENSE

Copyright © 2021-2027, brian d foy, All Rights Reserved.

You may redistribute this under the terms of the Artistic License 2.0.

=cut

1;
