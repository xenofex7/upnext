import EventKit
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
                notifier: appDelegate.notifier,
                onboarding: appDelegate.onboarding
            )
            #if !APP_STORE
            .environmentObject(appDelegate.updater)
            #endif
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings = AppSettings()
    let reminder = ReminderController()
    #if !APP_STORE
    let updater = UpdaterModel()
    #endif
    let notifier = MeetingNotifier()
    lazy var whatsNew = WhatsNewController(settings: settings)
    lazy var store = CalendarStore(settings: settings)
    lazy var screenShare = ScreenShareMonitor(settings: settings)
    lazy var onboarding = OnboardingController(settings: settings, store: store, reminder: reminder, notifier: notifier)

    func applicationDidFinishLaunching(_ notification: Notification) {
        store.onMeetingImminent = { [settings, reminder, screenShare] meeting in
            screenShare.refresh()
            guard !screenShare.hidesMeetings else { return false }
            reminder.show(meeting, template: settings.reminderTemplate(on: Date()))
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
        onboarding.onFinish = { [weak self, store] in
            self?.startUpdater()
            Task { await store.start() }
        }
        if settings.isFirstLaunch {
            if EKEventStore.authorizationStatus(for: .event) != .notDetermined {
                Task { await store.start() }
            }
            onboarding.show()
        } else {
            startUpdater()
            Task {
                await store.start()
                whatsNew.showIfNeeded()
            }
        }
    }

    private func startUpdater() {
        #if !APP_STORE
        updater.start()
        #endif
    }
}
