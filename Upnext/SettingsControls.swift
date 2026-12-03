import EventKit
import SwiftUI

struct LeadTimePicker: View {
    @Bindable var settings: AppSettings

    var body: some View {
        Picker("Show reminder", selection: $settings.leadSeconds) {
            ForEach(AppSettings.leadTimeOptions, id: \.self) { seconds in
                Text(label(seconds)).tag(seconds)
            }
        }
    }

    private func label(_ seconds: Int) -> LocalizedStringKey {
        switch seconds {
        case 0: "When the meeting starts"
        case ..<60: "\(seconds) s before"
        default: "\(seconds / 60) min before"
        }
    }
}

struct LaunchAtLoginToggle<Label: View>: View {
    @ViewBuilder let label: () -> Label
    @State private var isOn = LaunchAtLogin.isOn

    var body: some View {
        Toggle(isOn: Binding(
            get: { isOn },
            set: { enabled in
                LaunchAtLogin.set(enabled)
                isOn = LaunchAtLogin.isOn
            }
        ), label: label)
        .onAppear { isOn = LaunchAtLogin.isOn }
    }
}

struct CalendarAlertsToggle<Label: View>: View {
    let settings: AppSettings
    let notifier: MeetingNotifier
    @ViewBuilder let label: () -> Label
    @State private var notificationsDenied = false

    var body: some View {
        Toggle(isOn: Binding(
            get: { settings.notifyAtCalendarAlerts },
            set: { enabled in
                settings.notifyAtCalendarAlerts = enabled
                guard enabled else { return }
                Task {
                    _ = await notifier.requestAuthorization()
                    notificationsDenied = await notifier.isDenied()
                }
            }
        ), label: label)
        .task { notificationsDenied = await notifier.isDenied() }
        if settings.notifyAtCalendarAlerts && notificationsDenied {
            Text("Notifications are turned off for upnext in System Settings > Notifications.")
                .font(.caption)
                .foregroundStyle(.orange)
        }
    }
}

struct CalendarPermissionRow: View {
    let store: CalendarStore
    @State private var status = EKEventStore.authorizationStatus(for: .event)
    @Environment(\.openURL) private var openURL

    var body: some View {
        PermissionRow(title: "Calendar full access", detail: status.permissionDetail, isGranted: status == .fullAccess) {
            if status == .notDetermined {
                Button("Request access") {
                    Task {
                        await store.start()
                        refresh()
                    }
                }
            } else if status != .fullAccess {
                Button("Open System Settings") { openURL(.calendarPrivacySettings) }
            }
        }
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in refresh() }
    }

    private func refresh() {
        status = EKEventStore.authorizationStatus(for: .event)
    }
}

extension URL {
    static let calendarPrivacySettings = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")!
}
