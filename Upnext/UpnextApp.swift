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
                updater: appDelegate.updater,
                notifier: appDelegate.notifier
            )
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings = AppSettings()
    let reminder = ReminderController()
    let updater = UpdaterModel()
    let notifier = MeetingNotifier()
    lazy var whatsNew = WhatsNewController(settings: settings)
    lazy var store = CalendarStore(settings: settings)
    lazy var screenShare = ScreenShareMonitor(settings: settings)

    func applicationDidFinishLaunching(_ notification: Notification) {
        updater.start()
        store.onMeetingImminent = { [settings, reminder, screenShare] meeting in
            screenShare.refresh()
            guard !screenShare.hidesMeetings else { return false }
            reminder.show(meeting, template: settings.selectedTemplate)
            return true
        }
        store.onCalendarAlert = { [notifier, screenShare] meeting, offset in
            screenShare.refresh()
            guard !screenShare.hidesMeetings else { return }
            notifier.post(meeting, secondsBeforeStart: offset)
        }
        reminder.scheduledMeetings = { [store] in store.todaysMeetings }
        reminder.maySurface = { [screenShare] in
            screenShare.refresh()
            return !screenShare.hidesMeetings
        }
        screenShare.onHideMeetings = { [reminder] in reminder.dismissAll() }
        screenShare.start()
        Task {
            await store.start()
            whatsNew.showIfNeeded()
        }
    }
}
