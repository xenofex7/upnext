# Design

upnext has two surfaces. Both stay native and quiet until a meeting is close.

## Menu bar

- Label: meeting title (max 24 characters) plus relative time, e.g. `Standup in 12m`, `Standup now`.
- No meeting left today: upnext glyph only (`MenuBarIcon`, template image).
- Privacy mode active while screen sharing: plain `upnext` (the app name, not translated), no title, no time. The popover shows "Hidden while screen sharing" instead of the list.
- Popover (300 pt wide, height fits its content, top pinned below the menu bar): "Today" list with calendar color bar, title, time range and a `Join` button when a link is found. Clicking a row opens the event in Calendar; the row gets a subtle hover highlight.
- System controls and system fonts only. No custom colors in the popover.

## App icon

Dark indigo squircle, white calendar tile, violet capsule badge with a right arrow ("up next"). Source: `assets/logo.png` (1024 px), sizes in `Upnext/Assets.xcassets/AppIcon.appiconset`.

## Settings

Standard macOS settings window with tabs: General, Calendars, Appearance, Permissions, About. System controls only, grouped forms. Permission rows use a green check when granted and an orange exclamation mark otherwise.

## Onboarding

Shown once on first launch, before calendar access is requested, and again via Settings > About > "Show introduction". Updates show "What's new" instead.

- Window 560 x 600 pt, transparent title bar, closable. Closing it at any step counts as finished.
- Five steps: Welcome, Calendar access, Full-screen reminder, A few more options, You're all set.
- Welcome and the last step: short feature rows with an SF Symbol in the accent color. The steps in between: SF Symbol in the accent color, title, one or two lines of secondary text, then system controls in a grouped form.
- Calendar access is requested from its step, not at launch. If the user moves past that step or closes the window first, upnext asks then. Sparkle starts only after the onboarding, so quitting midway shows it again on the next launch.
- Footer: `Back` on the left, step dots in the middle, the primary button on the right (`Get started`, `Continue`, `Done`, default action).

## Full-screen reminder

Shown at the configured lead time (default one minute) before start, on every connected screen, above all windows and spaces. Its look comes from a template: built-in `Midnight` (default, spec below), `Daylight`, `Tinted`, `Calendar color`, `Minimal`, or a custom one (background, colors, font, title size, countdown, accent).

`Tinted` is a blur tinted with the calendar color at 30%, darkened (black 50%) or lightened (white 55%) by its appearance setting: Auto follows the system light or dark mode, Light and Dark fix it. Text is white in dark and near-black in light.

Seasonal templates replace the chosen one while "Seasonal themes" is on (default): `Valentine's Day` (wine red, blush pink serif text, roses, petals or hearts left and right) on February 14, `Easter` (cream, moss green serif text, pastel eggs and spring flowers left and right) from Good Friday to Easter Monday, `Halloween` (dark violet, orange serif text, pumpkins, bats, cobwebs or a witch hat left and right) from October 25 to 31, `Christmas` (pine green, gold serif text, festive decoration left and right) from the first Sunday of Advent to December 26, `New Year` (night blue, gold serif text, fireworks, sparklers or champagne left and right) on December 31 and January 1. Each has 6 generated background photos, kept dark in the center for the text, in the asset catalog as `SeasonalValentine1` to `6`, `SeasonalEaster1` to `6`, `SeasonalHalloween1` to `6`, `SeasonalChristmas1` to `6` and `SeasonalNewYear1` to `6`. Every reminder picks one at random, the same on all screens. Settings show no preview, so the look is a surprise.

Midnight:

| Element | Spec |
|---|---|
| Background | `.ultraThinMaterial` plus black at 55% opacity |
| Calendar accent | Capsule 64 x 6 pt in the calendar color |
| Countdown | SF Rounded 22 pt medium, white 70%, monospaced digits |
| Title | SF Rounded 64 pt bold, white, centered, max 3 lines |
| Calendar and time range | Calendar name, bullet, time range; SF Rounded 20 pt, white 60% |
| Primary button | White capsule, black text, SF Rounded 20 pt semibold |
| Secondary button | White 15% capsule, white text |
| Snooze row | `Remind again` at white 60% plus `1 min`, `3 min`, `5 min` and `At start` as white 10% capsules, SF Rounded 15 pt medium |

Rules:

- One clear primary action: `Join meeting` when a link exists, otherwise `Dismiss`.
- `Return` joins, `Esc` dismisses. Keys and buttons respond one second after the reminder appears, so typing or clicking elsewhere cannot join or dismiss by accident.
- Snooze stays clearly below the two buttons: small, low contrast, no keyboard shortcut. It closes the reminder and shows it again after the chosen time, unless the meeting has ended or was removed, or screen sharing started. Before the meeting starts, only options that come back before the start are shown, plus `At start` (hidden in the last 15 seconds). Once it has started, all minute options are shown.
- Nothing else on screen. No settings, no branding.

## Notifications

Optional (off by default). At each alert time set on an event, a standard macOS notification: meeting title as title, body `Starts in 15 min, 10:00 - 10:30` or `Starting now, ...`. Skipped while privacy mode hides meetings.

The test reminder in Settings uses a sample meeting. Its `Join meeting` button only dismisses and never opens the sample link.

## Copy

- English source, short, sentence case. Localized into German (Swiss orthography, "ss"), French, Italian, Spanish and Portuguese via `Upnext/Localizable.xcstrings` and `Upnext/InfoPlist.xcstrings`.
- Times follow the system locale.

## Website

Product page in `docs/`, built by GitHub Pages with Jekyll. Colors and sizes live as variables in `docs/site.css`.

- Dark indigo background (`--bg`), raised surfaces in `--bg-raised`, hairlines in `--line`. One accent color, `--indigo-light` from the app icon, only on headline words. No gradients, no colored glows.
- System font stack, no web fonts. Headlines bold with tight tracking, body 17 px.
- One filled primary action per section: `Download for Mac`. Secondary actions as outlined buttons or text links.
- Sections carry their headline alone, without labels above it. Features as a plain grid with a hairline on top, no cards, no icons.
- Real screenshots of the app at 2x, fictional meeting names only. The full-screen reminder is shown large, across the content width.
- No third-party requests: no web fonts, CDNs, analytics or cookies. The privacy policy states this.
- Motion only on hover, off with `prefers-reduced-motion`.
