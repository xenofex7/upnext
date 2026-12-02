import SwiftUI

struct MenuContentView: View {
    let store: CalendarStore
    let screenShare: ScreenShareMonitor
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch store.access {
            case .denied:
                accessDenied
            case .unknown:
                ProgressView().frame(maxWidth: .infinity)
            case .granted:
                if screenShare.hidesMeetings {
                    hiddenWhileSharing
                } else {
                    meetingList
                }
            }
            Divider()
            footer
        }
        .padding(14)
        .frame(width: 300)
        .fixedSize(horizontal: false, vertical: true)
        .background(MenuBarWindowAnchor())
    }

    private var hiddenWhileSharing: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Hidden while screen sharing", systemImage: "eye.slash")
                .font(.headline)
            Text("Meeting details and full-screen reminders are paused until sharing ends.")
                .foregroundStyle(.secondary)
        }
    }

    private var meetingList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today").font(.headline)
            if store.upcomingMeetings.isEmpty {
                Text("No more meetings today.").foregroundStyle(.secondary)
            }
            ForEach(store.upcomingMeetings) { meeting in
                MeetingRow(meeting: meeting, now: store.now)
            }
        }
    }

    private var accessDenied: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Calendar access needed").font(.headline)
            Text("Allow upnext to read your calendars in System Settings.")
                .foregroundStyle(.secondary)
            Button("Open System Settings") {
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
                    openURL(url)
                }
            }
        }
    }

    private var footer: some View {
        HStack {
            SettingsLink {
                Text("Settings…")
            }
            .simultaneousGesture(TapGesture().onEnded { NSApplication.shared.activate() })
            Spacer()
            Button("Quit") { NSApplication.shared.terminate(nil) }
        }
    }
}

private struct MeetingRow: View {
    let meeting: Meeting
    let now: Date
    @Environment(\.openURL) private var openURL
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 8) {
            Button {
                if let url = meeting.calendarURL { openURL(url) }
            } label: {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(meeting.color)
                        .frame(width: 4, height: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(meeting.title).lineLimit(1)
                        Text(meeting.start.formatted(date: .omitted, time: .shortened)
                             + " - " + meeting.end.formatted(date: .omitted, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(meeting.calendarURL == nil)
            .accessibilityHint(Text("Opens the event in Calendar"))
            if let link = meeting.link {
                Button(meeting.isOngoing(at: now) ? "Join now" : "Join") { openURL(link) }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.primary.opacity(isHovered && meeting.calendarURL != nil ? 0.08 : 0))
        )
        .padding(.horizontal, -6)
        .onHover { isHovered = $0 }
    }
}
