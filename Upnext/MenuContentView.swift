import ServiceManagement
import SwiftUI

struct MenuContentView: View {
    let store: CalendarStore
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch store.access {
            case .denied:
                accessDenied
            case .unknown:
                ProgressView().frame(maxWidth: .infinity)
            case .granted:
                meetingList
            }
            Divider()
            footer
        }
        .padding(14)
        .frame(width: 300)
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
            Text("Allow Upnext to read your calendars in System Settings.")
                .foregroundStyle(.secondary)
            Button("Open System Settings") {
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
                    openURL(url)
                }
            }
        }
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: { launchAtLogin },
            set: { enabled in
                try? enabled ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
                launchAtLogin = SMAppService.mainApp.status == .enabled
            }
        )
    }

    private var footer: some View {
        HStack {
            Toggle("Launch at login", isOn: launchAtLoginBinding)
                .toggleStyle(.checkbox)
            Spacer()
            Button("Quit") { NSApplication.shared.terminate(nil) }
        }
    }
}

private struct MeetingRow: View {
    let meeting: Meeting
    let now: Date
    @Environment(\.openURL) private var openURL

    var body: some View {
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
            Spacer()
            if let link = meeting.link {
                Button(meeting.isOngoing(at: now) ? "Join now" : "Join") { openURL(link) }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }
        }
    }
}
