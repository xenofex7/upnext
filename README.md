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

upnext is a small macOS menu bar app that keeps your next meeting in sight. It reads the calendars already set up on your Mac, shows what is coming up and puts a full-screen reminder in front of you right before a meeting starts. No accounts, no server, no tracking: the only network access is the update check in the GitHub version.

## Features

### Menu bar

- Next meeting with time left, e.g. `Standup in 12m`, `Workshop in 1h 30m` or `Standup now` during the first 10 minutes of a running meeting, then the next one that has not started yet. A meeting that starts within 5 minutes always takes over
- The upnext icon when the day is clear, no Dock icon
- Today's remaining meetings with calendar color and time, plus a `Join` button (`Join now` once the meeting has started). Click a meeting to open it in Calendar
- Join links detected in the event URL, location or notes: Zoom, Google Meet, Microsoft Teams, Webex, Whereby, Jitsi and FaceTime
- Cancelled, declined and all-day events are left out, changes in your calendars show up right away

### Full-screen reminder

- Appears on every screen right before a meeting, above full-screen apps and on all Spaces
- Lead time: when the meeting starts, 15 or 30 seconds, or 1, 2, 3, 5 or 10 minutes before (default 1 minute)
- Fades and zooms in, or only fades when "Reduce motion" is on
- `Return` joins when the meeting has a link, `Esc` dismisses (keys and buttons respond after a one second delay, so typing or clicking elsewhere cannot join or dismiss by accident)
- Snooze: have the reminder come back in 1, 3 or 5 minutes, or right when the meeting starts
- Kept out of screen recordings and screen shares where macOS allows it
- Shows the calendar name next to the time
- Five built-in templates (Midnight, Daylight, Tinted, Calendar color, Minimal) and your own: background, text color, font, title size, countdown and accent, with live preview. Tinted follows light and dark mode or stays light or dark.
- Seasonal themes for Valentine's Day (February 14), Easter (Good Friday to Easter Monday), Halloween (October 25 to 31), Christmas (from the first Sunday of Advent to December 26) and New Year, each with six festive backgrounds picked at random, can be turned off

### Privacy and notifications

- Choose which calendars upnext watches: iCloud, Google, Exchange, CalDAV and every other account macOS knows
- Optional privacy mode: while your screen is shared, recorded or mirrored, the menu bar shows only "upnext", the meeting list is hidden and full-screen reminders and notifications are skipped
- Optional notifications for today's meetings at the alert times set on each event, for example 15 minutes before, off by default

### App

- English, German, French, Italian, Spanish and Portuguese, following the macOS language or chosen in Settings
- Welcome screen on first launch and a short "What's new" after updates
- Built-in updates: upnext checks for new versions, asks and installs them
- Permission overview for calendars, launch at login and notifications
- Launch at login

## Requirements

- macOS 14 Sonoma or later
- Calendars set up in the Calendar app or under System Settings > Internet Accounts

## Installation

1. Download `upnext-vX.Y.Z.dmg` from the [latest release](https://github.com/xenofex7/upnext/releases/latest).
2. Open the DMG and drag `upnext.app` into the Applications folder.
3. Start upnext and allow calendar access when macOS asks.

The app is signed with a Developer ID and notarized by Apple. On first launch a short introduction walks you through calendar access, the reminder's timing and look, and the optional settings. Afterwards the menu bar icon turns into your next meeting.

## Updating

The Mac App Store version updates through the App Store. The GitHub version uses [Sparkle](https://sparkle-project.org) for updates. On its second launch it asks whether it may check for updates automatically. Once allowed, it checks GitHub in the background and asks before installing a new version. Check manually under Settings > General > "Check for Updates…". After an update, upnext shows what is new. Settings and custom templates are kept.

## Usage

- Click the menu bar item to see today's meetings and join one.
- When the full-screen reminder appears, press `Return` to join or `Esc` to dismiss. Keys and buttons respond after a one second delay, so typing or clicking elsewhere cannot join or dismiss by accident.
- Open Settings from the menu:
  - **General**: reminder lead time, launch at login, language (applies after a relaunch), notifications at calendar alert times, updates, privacy mode while screen sharing
  - **Calendars**: pick the calendars upnext watches, grouped by account. All are on by default.
  - **Appearance**: choose a template, duplicate a built-in one or create your own, try it with "Show test reminder", turn seasonal themes on or off
  - **Permissions**: status of calendar access, launch at login and notifications, with shortcuts to System Settings and a relaunch button
  - **About**: version, links to the website and the privacy policy, and "Show introduction" to run the first-launch walkthrough again

## Development

Requirements: a current Xcode with Swift 6 and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
git clone https://github.com/xenofex7/upnext.git
cd upnext
xcodegen generate
open Upnext.xcodeproj
```

The Xcode project is generated from [`project.yml`](project.yml) and not checked in. Run `xcodegen generate` after pulling or after changing `project.yml`.

Run the tests:

```bash
xcodebuild -project Upnext.xcodeproj -scheme Upnext -destination 'platform=macOS' test
```

Texts live in String Catalogs: `Upnext/Localizable.xcstrings` for the app, `Upnext/Changelog.xcstrings` for the translated "What's new" entries and `Upnext/InfoPlist.xcstrings` for the permission prompt and display name. English is the source language. New "What's new" entries show in English until they are translated.

### Releases

Start a release with `scripts/deploy.sh patch` (or `minor`, `major`, `vX.Y.Z`). The script runs the tests, bumps `MARKETING_VERSION` in `project.yml`, moves the entries under Unreleased in `CHANGELOG.md` into the new version, commits, tags and pushes, then watches the release workflow. Without entries under Unreleased it stops.

The tag starts the [release workflow](.github/workflows/release.yml): it builds the app, signs it with the Developer ID certificate, notarizes the DMG, signs it for Sparkle and publishes the DMG plus `appcast.xml` as a GitHub release. The release notes appear on GitHub and in the update dialog. The signing certificate, the App Store Connect API key and the Sparkle private key live in the repository secrets.

### Mac App Store build

The `UpnextAppStore` target builds the same app for the Mac App Store, with the same bundle ID and version. It compiles with the `APP_STORE` flag, which leaves out Sparkle and the "Updates" settings, and skips the private screen capture function. Privacy mode there detects only screen mirroring and macOS Screen Sharing. The App Store entitlements live in `AppStore/Upnext.entitlements` (sandbox and calendars, no network access), the Info.plist in `AppStore/Info.plist`.

Archive and upload with automatic signing. Xcode needs to be signed in to the developer account, and the version in App Store Connect has to match `MARKETING_VERSION`:

```bash
xcodebuild -project Upnext.xcodeproj -scheme UpnextAppStore -configuration Release -destination 'generic/platform=macOS' -archivePath build/UpnextAppStore.xcarchive archive -allowProvisioningUpdates DEVELOPMENT_TEAM=<team-id> CODE_SIGN_IDENTITY="Apple Development"
```

```bash
xcodebuild -exportArchive -archivePath build/UpnextAppStore.xcarchive -exportPath build/export-appstore -exportOptionsPlist AppStore/ExportOptions.plist -allowProvisioningUpdates
```

[AppStore/ExportOptions.plist](AppStore/ExportOptions.plist) uploads the signed package straight to App Store Connect; the team comes from the archive. Raise `CURRENT_PROJECT_VERSION` for every new upload of the same version.

Store material:

- Screenshots (2880 x 1800) in [assets/appstore](assets/appstore)
- Support page and privacy policy in [docs](docs), published with GitHub Pages at https://xenofex7.github.io/upnext/ and https://xenofex7.github.io/upnext/privacy.html

Commit style: start with an imperative verb such as Add, Fix, Update, Remove, Refactor or Polish, first line max 72 characters. Release commits are written by `scripts/deploy.sh`.

## Troubleshooting

### The menu bar only shows the upnext icon

Either there are no more meetings today, all calendars are switched off under Settings > Calendars, or upnext has no calendar access. Open Settings > Permissions to check, or enable upnext under System Settings > Privacy & Security > Calendars.

### A meeting is missing

upnext shows today's meetings only. Check that its calendar is switched on under Settings > Calendars. Cancelled, declined and all-day events are hidden on purpose.

### No reminder appeared while I was sharing my screen

With privacy mode on, reminders and notifications are skipped while your screen is shared, recorded or mirrored. "Screen sharing right now" under Settings > General shows what upnext detects. Detection uses a private macOS function that reports any active screen capture, plus screen mirroring and macOS Screen Sharing. It also triggers on screen recorders, and a share started on another device is not detected. The Mac App Store version cannot use the private function and detects only screen mirroring and macOS Screen Sharing.

## License

MIT, see [LICENSE](LICENSE).
