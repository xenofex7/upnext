import SwiftUI

@main
struct UpnextApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(store: appDelegate.store)
        } label: {
            MenuBarLabel(store: appDelegate.store)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(settings: appDelegate.settings, store: appDelegate.store, reminder: appDelegate.reminder)
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings = AppSettings()
    let reminder = ReminderController()
    lazy var store = CalendarStore(settings: settings)

    func applicationDidFinishLaunching(_ notification: Notification) {
        store.onMeetingImminent = { [settings, reminder] meeting in
            reminder.show(meeting, template: settings.selectedTemplate)
        }
        Task { await store.start() }
    }
}
