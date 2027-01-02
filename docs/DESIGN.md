# Design

What everything displayed here has in common: bar, panels, notifications, lock and login screen, pickers, prompt and script output. Consistent by default; any exception needs a reason.

There are three layers. A lower one may only add to a higher one, or deviate with a reason.

1. **Base:** holds everywhere.
2. **Building blocks:** recurring parts and how they behave.
3. **Places:** what differs by place.

Kept elsewhere:

- **Color meanings:** the table in [README.md](../README.md#theme), section "Theme". Read it before any color change.
- **Color values:** `theme/palette.toml`.
- **Standards behind the rules:** [STANDARDS.md](STANDARDS.md).

## 1. Base

- **Unchanged things stay in place.** Movement draws the eye, so it must mean something. Example: the volume icon stays when the value changes to muted.
- **Related parts act as one.** They share clicks, scroll, tooltip and hover, because people see one thing. Example: output icon and volume are two Waybar modules in one group.
- **State shows without color.** An icon, word or shape says it too, for people who can't tell the colors apart (`wcag:1.4.1`).
- **One sign, one meaning per app.** Otherwise it has to be guessed from its position. Example: in the prompt, `>` can't mean both "success" and "ahead".
- **Readable on its real background.** Text has at least 4.5:1 and icons 3:1, hover included (`wcag:1.4.3`, `wcag:1.4.11`). Tell parts apart by icon and weight, not by faint gray.
- **Corners show the size of a thing.** 3 px on small elements, 6 px on panels.

## 2. Building blocks

### Icon with value

- **The icon says what it is, so it stays.** A state takes the value's place. Example: a muted player keeps its note and shows the muted icon instead of "40 %".
- **An icon that is itself the value may change.** Examples: brightness, power profile, battery level. It still has to be recognizable: a charging battery stays a battery.
- **Numbers that update in place keep their width.** They are right-aligned, so the last digit and the unit don't jump. Printed output doesn't need this.
- **Two spaces between icon and value.** One is too tight next to wide icons. The prompt uses one, because terminal columns are wide enough.

### State and alert

- **A state is a colored icon on the normal box.** It informs without asking for anything. Example: performance mode.
- **An alert fills its box and changes its icon.** It should be noticed, so it may move inside its own box. It never moves its neighbors. Example: the bell with a count.
- **Only an alert that needs action now blinks.** If more did, none would stand out. Example: the critical battery blinks, a critical notification doesn't.

### Button and toggle

- **Hover only where a click or scroll does something.** A highlight then always means "this reacts".
- **Hover is a light overlay on the existing color.** The state below stays visible. It reaches the box edges with even padding, and the content doesn't shift.
- **The pointer changes to a hand** where the toolkit allows it.
- **A toggle that is on fills with the focus color and has dark text.** This deviates from the colored icon, because its label can't color only the icon. The text also names the state: "On until 07:00".

### Messages

- **Tooltips:** data lines read "Label: value". Hints go small on the last line: `click: … · middle-click: … · right-click: … · scroll: …`.
- **Script errors:** `name: what failed`, then what to do, both on stderr. A wrong option is named, not answered with the whole help text.
- **Same event, same words.** Example: "Wrong password" on the lock and the login screen.

## 3. Places

### Bar and tmux status line

Always visible, seen in passing, little space.

- **Nothing to show means nothing visible,** separator included. Example: no player, no player volume.
- **What comes and goes sits at the outer end of its group,** so the rest of the group stays in place. Example: the muted microphone.
- **Everything the bar does also works by keyboard,** since the bar itself takes only the mouse (`wcag:2.1.1`).
- **A 5 px gap around the boxes** makes the groups visible.

### Panels and pickers

Opened on purpose, with full attention.

- **Say when there is nothing.** An empty panel looks broken. Example: "No notifications".
- **In a picker, the pointer moves the selection.** There is no separate hover, because two highlights would compete. Example: `wallctl`.

### Notifications

They arrive unasked, while attention is elsewhere. Sources: the [Desktop Notifications spec](https://specifications.freedesktop.org/notification/latest/) and the guidelines of [KDE](https://develop.kde.org/hig/status_changes/) and [GNOME](https://developer.gnome.org/hig/patterns/feedback/notifications.html).

- **Only critical ones pop up.** They are what shouldn't be missed; the rest waits behind the bell, since the spec leaves it open how low and normal ones are shown.
- **A critical one stays until it's dismissed.** The spec says it shouldn't expire on its own, and KDE does the same.
- **Every notification is in the panel too,** because a pop-up may go unseen.

For notifications our own scripts send:

- **Critical only when something breaks or is lost without action.** Example: an almost empty battery. Overuse makes real alarms easy to ignore.
- **No notification for success that shows on screen.** Example: the night light. A long task that ends unseen may send one.
- **The title is enough to understand it,** in about 40 characters. The text says what to do.
- **News on the same event replaces the old notification,** so they don't pile up.

### Lock and login screen

Used by keyboard, and nothing else can be looked up.

- **Both look and read the same,** because they do the same job.
- **Whatever can make the password fail is said in words.** Example: Caps Lock.

### Terminal

Lines stay as printed and may be read by scripts.

- **Say when there was nothing to do.** Silence looks like a failure. Example: "Up to date."
- **Prompt colors follow the color table too.** A language version isn't an error, so it isn't in the error color.

## Tool limits

Only those that affect several configs. Anything else is a comment next to its setting.

- **Fixed number width (Waybar):** `{usage:\u2007>3} %` with `"align": 0` and a fixed `min-length`. `\u2007` is a space as wide as a digit; the font needs `tnum`.
- **Spaces between two icons (Waybar):** they take the wider space of the icon font. Set the font of that space, as `player-volume.py` does.
- **Hover overlay (GTK CSS):** `box-shadow: inset 0 0 0 100px alpha(@white, 0.15)` covers only 100 px from each edge. Wider elements use `background-image: linear-gradient(alpha(@white, 0.15), alpha(@white, 0.15))`.
- **Pointer (GTK4 CSS):** there is no cursor property, so swaync can't show a hand.
