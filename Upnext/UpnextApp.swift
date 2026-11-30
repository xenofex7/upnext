import SwiftUI

@main
struct UpnextApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(store: appDelegate.store, screenShare: appDelegate.screenShare)
        } label: {
            MenuBarLabel(store: appDelegate.store, screenShare: appDelegate.screenShare)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(
                settings: appDelegate.settings,
                store: appDelegate.store,
                reminder: appDelegate.reminder,
                screenShare: appDelegate.screenShare,
                updater: appDelegate.updater
            )
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings = AppSettings()
    let reminder = ReminderController()
    let updater = UpdaterModel()
    lazy var store = CalendarStore(settings: settings)
    lazy var screenShare = ScreenShareMonitor(settings: settings)

    func applicationDidFinishLaunching(_ notification: Notification) {
        store.onMeetingImminent = { [settings, reminder, screenShare] meeting in
            screenShare.refresh()
            guard !screenShare.hidesMeetings else { return false }
            reminder.show(meeting, template: settings.selectedTemplate)
            return true
        }
        screenShare.onHideMeetings = { [reminder] in reminder.dismiss() }
        screenShare.start()
        Task { await store.start() }
    }
}
