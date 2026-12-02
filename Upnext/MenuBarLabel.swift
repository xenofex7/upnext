import SwiftUI

struct MenuBarLabel: View {
    let store: CalendarStore
    let screenShare: ScreenShareMonitor

    var body: some View {
        if screenShare.hidesMeetings, store.nextMeeting != nil {
            Text(verbatim: "upnext")
        } else if let meeting = store.nextMeeting {
            Text(verbatim: "\(meeting.title.truncated(to: 24)) \(RelativeTime.short(until: meeting, now: store.now))")
        } else {
            Image("MenuBarIcon")
                .accessibilityLabel(Text("upnext"))
        }
    }
}

enum RelativeTime {
    static func short(until meeting: Meeting, now: Date) -> String {
        if meeting.isOngoing(at: now) { return String(localized: "now") }
        let minutes = Int(ceil(meeting.start.timeIntervalSince(now) / 60))
        if minutes < 60 { return String(localized: "in \(minutes)m") }
        return String(localized: "in \(minutes / 60)h \(minutes % 60)m")
    }
}

extension String {
    func truncated(to length: Int) -> String {
        count > length ? prefix(length - 1) + "…" : self
    }
}
