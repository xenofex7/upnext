# upnext

<p align="center">
  <img src="assets/logo.png" alt="upnext logo" width="160">
</p>

<p align="center">
  <a href="https://github.com/xenofex7/upnext/releases/latest"><img src="https://img.shields.io/github/v/release/xenofex7/upnext?label=version" alt="latest release"></a>
  <a href="https://github.com/xenofex7/upnext/actions/workflows/ci.yml"><img src="https://github.com/xenofex7/upnext/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/xenofex7/upnext/blob/main/LICENSE"><img src="https://img.shields.io/github/license/xenofex7/upnext" alt="license"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/github/last-commit/xenofex7/upnext" alt="last commit">
  <img src="https://img.shields.io/github/commit-activity/y/xenofex7/upnext" alt="commit activity">
</p>

upnext is a small macOS menu bar app that keeps your next meeting in sight. It reads the calendars already set up on your Mac, shows what is coming up and puts a full-screen reminder in front of you right before a meeting starts. No accounts, no server, no tracking.

## Features

### Menu bar

- Next meeting with countdown, e.g. `Standup in 12m`, or just the upnext icon when the day is clear
- List of today's remaining meetings with calendar colors
- One-click join for Zoom, Google Meet, Microsoft Teams, Webex, Whereby, Jitsi and FaceTime
- Hides cancelled, declined and all-day events

### Full-screen reminder

- Covers every screen right before a meeting starts, hard to miss
- Lead time from "when the meeting starts" up to 10 minutes before
- `Return` joins the meeting, `Esc` dismisses
- Four built-in templates (Midnight, Daylight, Calendar color, Minimal) plus your own: background, colors, font, title size, countdown and accent, with live preview

### Privacy and control

- Choose which calendars to include: iCloud, Google, Exchange, CalDAV and every other account macOS knows
- Optional privacy mode: while your screen is shared, recorded or mirrored, the menu bar shows only "Up next", the meeting list is hidden and full-screen reminders wait until sharing ends
- Optional notifications at the alert times set on each event (for example 15 minutes before), off by default
- Permission status at a glance, with a one-click relaunch
- Launch at login
- Built-in updates: upnext checks for new versions, asks and installs them
- Available in English, German, French, Italian, Spanish and Portuguese, following the macOS language or chosen in Settings
- Welcome screen on first launch and a short "what's new" after every update
- Local only: no accounts, no server, no tracking

## Requirements

- macOS 14 Sonoma or later

## Installation

1. Download `upnext-vX.Y.Z.dmg` from the [latest release](https://github.com/xenofex7/upnext/releases/latest).
2. Open the DMG and drag `upnext.app` into your Applications folder.
3. Start upnext. macOS asks for calendar access once, allow it and the upnext icon in the menu bar turns into your next meeting.

The app is signed with a Developer ID and notarized by Apple, so it opens without a Gatekeeper warning.

## Updating

On its second launch upnext asks whether it may check for updates automatically. If you allow it, it checks GitHub once a day and asks before installing a new version. Check manually under Settings > General > "Check for Updates…". You can also download the latest DMG and replace `upnext.app` in your Applications folder. Settings and custom templates are kept.

## Usage

- Click the menu bar item to see today's meetings and join one.
- When the full-screen reminder appears, press `Return` to join or `Esc` to dismiss.
- Open Settings from the menu:
  - **General**: reminder lead time, launch at login, language, notifications at calendar alert times, privacy mode while screen sharing
  - **Calendars**: pick the calendars upnext should watch
  - **Appearance**: choose or create a reminder template, try it with "Show test reminder"
  - **Permissions**: check calendar and login item access, relaunch upnext
  - **About**: version, GitHub, changelog and license
- Calendars must be set up in the macOS Calendar app or in System Settings > Internet Accounts.

## Development

Requirements: Xcode 16 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
git clone https://github.com/xenofex7/upnext.git
cd upnext
xcodegen generate
open Upnext.xcodeproj
```

The Xcode project is generated from [`project.yml`](project.yml) and not checked in. Run `xcodegen generate` after pulling or after changing `project.yml`.

Run the tests from the command line:

```bash
xcodebuild -project Upnext.xcodeproj -scheme Upnext -destination 'platform=macOS' test
```

### Releases

Start a release with `scripts/deploy.sh patch` (or `minor`, `major`, `vX.Y.Z`). The script runs the tests, bumps `MARKETING_VERSION` in `project.yml`, writes the new entry in [`CHANGELOG.md`](CHANGELOG.md), commits, tags and pushes, then watches the release workflow. GitHub Actions publishes the signed DMG and `appcast.xml`, with the changelog entry as release notes and in the Sparkle update dialog.

Pushing a tag `vX.Y.Z` runs the [release workflow](.github/workflows/release.yml): it builds the app with the tag as version, signs it with the Developer ID certificate, notarizes the DMG, signs it for [Sparkle](https://sparkle-project.org) updates and publishes the DMG plus `appcast.xml` as a GitHub release. The signing certificate, the App Store Connect API key and the Sparkle private key live in the repository secrets.

Commit style: prefixes Add, Fix, Update, Remove, Refactor, Polish. Imperative mood, first line max 72 characters.

## Troubleshooting

### The menu bar only shows the upnext icon

Either there are no more meetings today, or upnext has no calendar access. Open Settings > Permissions to check, or enable upnext under System Settings > Privacy & Security > Calendars.

### Privacy mode does not hide my meetings while sharing

Check Settings > General > Privacy. "Screen sharing right now" shows what upnext detects. Detection uses a private macOS function that reports any active screen capture, plus screen mirroring and macOS Screen Sharing. It also triggers on screen recorders, and a share started on another device is not detected.

### A meeting is missing

Check that its calendar is enabled in the Calendar app. Cancelled, declined and all-day events are hidden on purpose.

## License

MIT, see [LICENSE](LICENSE).
