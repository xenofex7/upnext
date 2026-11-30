# Design

upnext has two surfaces. Both stay native and quiet until a meeting is close.

## Menu bar

- Label: meeting title (max 24 characters) plus relative time, e.g. `Standup in 12m`, `Standup now`.
- No meeting left today: upnext glyph only (`MenuBarIcon`, template image).
- Privacy mode active while screen sharing: plain `Up next`, no title, no time. The popover shows "Hidden while screen sharing" instead of the list.
- Popover (300 pt wide, height fits its content, top pinned below the menu bar): "Today" list with calendar color bar, title, time range and a `Join` button when a link is found.
- System controls and system fonts only. No custom colors in the popover.

## App icon

Dark indigo squircle, white calendar tile, violet capsule badge with a right arrow ("up next"). Source: `assets/logo.png` (1024 px), sizes in `Upnext/Assets.xcassets/AppIcon.appiconset`.

## Settings

Standard macOS settings window with tabs: General, Calendars, Appearance, Permissions, About. System controls only, grouped forms. Permission rows use a green check when granted and an orange exclamation mark otherwise.

## Full-screen reminder

Shown at the configured lead time (default one minute) before start, on every connected screen, above all windows and spaces. Its look comes from a template: built-in `Midnight` (default, spec below), `Daylight`, `Calendar color`, `Minimal`, or a custom one (background, colors, font, title size, countdown, accent).

Midnight:

| Element | Spec |
|---|---|
| Background | `.ultraThinMaterial` plus black at 55% opacity |
| Calendar accent | Capsule 64 x 6 pt in the calendar color |
| Countdown | SF Rounded 22 pt medium, white 70%, monospaced digits |
| Title | SF Rounded 64 pt bold, white, centered, max 3 lines |
| Time range | SF Rounded 20 pt, white 60% |
| Primary button | White capsule, black text, SF Rounded 20 pt semibold |
| Secondary button | White 15% capsule, white text |
| Snooze row | `Remind again in` at white 60% plus `1 min`, `3 min`, `5 min` as white 10% capsules, SF Rounded 15 pt medium |

Rules:

- One clear primary action: `Join meeting` when a link exists, otherwise `Dismiss`.
- `Return` joins, `Esc` dismisses. Keys and buttons respond one second after the reminder appears, so typing or clicking elsewhere cannot join or dismiss by accident.
- Snooze stays clearly below the two buttons: small, low contrast, no keyboard shortcut. It closes the reminder and shows it again after the chosen time, unless the meeting has ended or was removed, or screen sharing started.
- Nothing else on screen. No settings, no branding.

## Notifications

Optional (off by default). At each alert time set on an event, a standard macOS notification: meeting title as title, body `Starts in 15 min, 10:00 - 10:30` or `Starting now, ...`. Skipped while privacy mode hides meetings.

The test reminder in Settings uses a sample meeting. Its `Join meeting` button only dismisses and never opens the sample link.

## Copy

- English source, short, sentence case. Localized into German (Swiss orthography, "ss"), French, Italian, Spanish and Portuguese via `Upnext/Localizable.xcstrings` and `Upnext/InfoPlist.xcstrings`.
- Times follow the system locale.
