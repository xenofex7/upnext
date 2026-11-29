# Design

Upnext has two surfaces. Both stay native and quiet until a meeting is close.

## Menu bar

- Label: meeting title (max 24 characters) plus relative time, e.g. `Standup in 12m`, `Standup now`.
- No meeting left today: SF Symbol `calendar` only.
- Popover (300 pt wide): "Today" list with calendar color bar, title, time range and a `Join` button when a link is found.
- System controls and system fonts only. No custom colors in the popover.

## Full-screen reminder

Shown one minute before start, on every connected screen, above all windows and spaces.

| Element | Spec |
|---|---|
| Background | `.ultraThinMaterial` plus black at 55% opacity |
| Calendar accent | Capsule 64 x 6 pt in the calendar color |
| Countdown | SF Rounded 22 pt medium, white 70%, monospaced digits |
| Title | SF Rounded 64 pt bold, white, centered, max 3 lines |
| Time range | SF Rounded 20 pt, white 60% |
| Primary button | White capsule, black text, SF Rounded 20 pt semibold |
| Secondary button | White 15% capsule, white text |

Rules:

- One clear primary action: `Join meeting` when a link exists, otherwise `Dismiss`.
- `Return` joins, `Esc` dismisses.
- Nothing else on screen. No settings, no branding.

## Copy

- English, short, sentence case.
- Times follow the system locale.
