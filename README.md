# Upnext

<p align="center">
  <img src="assets/logo.png" alt="Upnext logo" width="160">
</p>

<p align="center">
  <a href="https://github.com/xenofex7/Upnext/actions/workflows/ci.yml"><img src="https://github.com/xenofex7/Upnext/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/xenofex7/Upnext/blob/main/LICENSE"><img src="https://img.shields.io/github/license/xenofex7/Upnext" alt="license"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/github/last-commit/xenofex7/Upnext" alt="last commit">
  <img src="https://img.shields.io/github/commit-activity/y/xenofex7/Upnext" alt="commit activity">
</p>

Upnext is a small macOS menu bar app that keeps your next meeting in sight. It reads the calendars already set up on your Mac, shows what is coming up and puts a full-screen reminder in front of you right before a meeting starts. No accounts, no server, no tracking.

## Features

- Next meeting and countdown in the menu bar
- List of today's remaining meetings
- One-click join for Zoom, Google Meet, Microsoft Teams, Webex, Whereby, Jitsi and FaceTime
- Full-screen reminder before a meeting starts, hard to miss
- Reminder lead time from "at start" up to 10 minutes before
- Built-in reminder templates plus your own (background, colors, font, size)
- Choose which calendars to include: iCloud, Google, Exchange, CalDAV
- Optional privacy mode: while your screen is shared, recorded or mirrored, the menu bar shows only "Up next" and full-screen reminders are skipped
- Permission status at a glance, with a one-click relaunch
- Hides cancelled, declined and all-day events
- Launch at login

## Requirements

- macOS 14 Sonoma or later
- Xcode 16 or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Installation

There are no prebuilt releases yet. Build it from source:

```bash
brew install xcodegen
git clone https://github.com/xenofex7/Upnext.git
cd Upnext
xcodegen generate
open Upnext.xcodeproj
```

Run the `Upnext` scheme. On first launch macOS asks for calendar access, allow it and the calendar icon in the menu bar turns into your next meeting.

## Usage

- Click the menu bar item to see today's meetings and join one.
- When the full-screen reminder appears, press `Return` to join or `Esc` to dismiss.
- Open Settings from the menu to pick calendars, lead time and reminder template. Use "Show test reminder" in the Appearance tab to try a template.
- Calendars you want to include must be set up in the macOS Calendar app or in System Settings > Internet Accounts.

## Development

The Xcode project is generated from [`project.yml`](project.yml) and not checked in. Run `xcodegen generate` after pulling or after changing `project.yml`.

Run the tests from the command line:

```bash
xcodebuild -project Upnext.xcodeproj -scheme Upnext -destination 'platform=macOS' test
```

Commit style: prefixes Add, Fix, Update, Remove, Refactor, Polish. Imperative mood, first line max 72 characters.

## Troubleshooting

### The menu bar only shows a calendar icon

Upnext has no calendar access. Open System Settings > Privacy & Security > Calendars and enable Upnext.

### Privacy mode does not hide my meetings while sharing

Check Settings > General > Privacy. "Screen sharing right now" shows what Upnext detects. Detection uses a private macOS function that reports any active screen capture, plus screen mirroring and macOS Screen Sharing. It also triggers on screen recorders, and a share started on another device is not detected.

### A meeting is missing

Check that its calendar is enabled in the Calendar app. Cancelled, declined and all-day events are hidden on purpose.

## Credits

- Inspired by [MeetingBar](https://github.com/leits/MeetingBar) and the full-screen reminder idea of In Your Face.

## License

MIT, see [LICENSE](LICENSE).
