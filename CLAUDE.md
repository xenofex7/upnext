# Upnext

Native macOS menu bar app that shows the next meeting from local calendars (EventKit) and a full-screen reminder before it starts. Public open source project, MIT.

## Stack

- Swift 6, SwiftUI, `MenuBarExtra` (window style), AppKit for the reminder window
- EventKit, no network access, no third-party dependencies
- XcodeGen: `project.yml` is the source of truth, `*.xcodeproj` is generated and gitignored
- Swift Testing for unit tests in `UpnextTests/`
- Minimum macOS 14, app sandbox with calendar entitlement, `LSUIElement` (no Dock icon)

## Commands

```bash
xcodegen generate
xcodebuild -project Upnext.xcodeproj -scheme Upnext -destination 'platform=macOS' -derivedDataPath build/DerivedData test
```

## Conventions

- Everything in the repo is English: code, UI copy, README, commits.
- Keep it simple: local calendars only, no accounts, no settings unless clearly needed.
- Visual rules for menu bar and reminder live in [DESIGN.md](DESIGN.md).
- Meeting link detection lives in `MeetingLink.swift` and is covered by tests. Add a test for every new provider.
- Change `Info.plist` and entitlements through `project.yml`, not by hand. XcodeGen regenerates both files.
