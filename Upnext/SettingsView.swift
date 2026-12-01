import EventKit
import ServiceManagement
import SwiftUI
import UserNotifications

struct SettingsView: View {
    let settings: AppSettings
    let store: CalendarStore
    let reminder: ReminderController
    let screenShare: ScreenShareMonitor
    let updater: UpdaterModel
    let notifier: MeetingNotifier
    let onboarding: OnboardingController

    var body: some View {
        TabView {
            GeneralSettingsView(settings: settings, screenShare: screenShare, updater: updater, notifier: notifier)
                .tabItem { Label("General", systemImage: "gearshape") }
            CalendarSettingsView(settings: settings, store: store)
                .tabItem { Label("Calendars", systemImage: "calendar") }
            AppearanceSettingsView(settings: settings, reminder: reminder)
                .tabItem { Label("Appearance", systemImage: "paintbrush") }
            PermissionsSettingsView(store: store, notifier: notifier)
                .tabItem { Label("Permissions", systemImage: "lock.shield") }
            AboutView(onboarding: onboarding)
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 560, height: 500)
        .toolbarBackground(.visible, for: .windowToolbar)
        .onAppear { NSApplication.shared.activate() }
    }
}

private struct GeneralSettingsView: View {
    @Bindable var settings: AppSettings
    let screenShare: ScreenShareMonitor
    @ObservedObject var updater: UpdaterModel
    let notifier: MeetingNotifier
    @State private var launchAtLogin = LaunchAtLogin.isOn
    @State private var notificationsDenied = false
    @State private var language = Self.storedLanguage
    @State private var languageChanged = false

    private static let languages: [(code: String, name: String)] = [
        ("en", "English"), ("de", "Deutsch"), ("fr", "Français"),
        ("it", "Italiano"), ("es", "Español"), ("pt", "Português"),
    ]

    private static var storedLanguage: String {
        let domain = UserDefaults.standard.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "")
        let code = (domain?["AppleLanguages"] as? [String])?.first.map { String($0.prefix(2)) } ?? ""
        return languages.contains { $0.code == code } ? code : ""
    }

    var body: some View {
        Form {
            Picker("Show reminder", selection: $settings.leadSeconds) {
                ForEach(AppSettings.leadTimeOptions, id: \.self) { seconds in
                    Text(leadTimeLabel(seconds)).tag(seconds)
                }
            }
            Toggle("Launch at login", isOn: Binding(
                get: { launchAtLogin },
                set: { enabled in
                    LaunchAtLogin.set(enabled)
                    launchAtLogin = LaunchAtLogin.isOn
                }
            ))
            Picker("Language", selection: Binding(
                get: { language },
                set: { code in
                    language = code
                    if code.isEmpty {
                        UserDefaults.standard.removeObject(forKey: "AppleLanguages")
                    } else {
                        UserDefaults.standard.set([code], forKey: "AppleLanguages")
                    }
                    languageChanged = true
                }
            )) {
                Text("System default").tag("")
                ForEach(Self.languages, id: \.code) { language in
                    Text(verbatim: language.name).tag(language.code)
                }
            }
            if languageChanged {
                HStack {
                    Text("Relaunch upnext to apply the language.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Relaunch upnext", action: relaunchApp)
                }
            }
            if SMAppService.mainApp.status == .requiresApproval {
                Text("Waiting for approval in System Settings > General > Login Items.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle("Notify at calendar alert times", isOn: Binding(
                    get: { settings.notifyAtCalendarAlerts },
                    set: { enabled in
                        settings.notifyAtCalendarAlerts = enabled
                        guard enabled else { return }
                        Task {
                            _ = await notifier.requestAuthorization()
                            notificationsDenied = await notifier.isDenied()
                        }
                    }
                ))
                if settings.notifyAtCalendarAlerts && notificationsDenied {
                    Text("Notifications are turned off for upnext in System Settings > Notifications.")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            } header: {
                Text("Notifications")
            } footer: {
                Text("Sends a notification at the alert times set on each event, for example 15 minutes before.")
                    .foregroundStyle(.secondary)
            }

            Section("Updates") {
                Toggle("Automatically check for updates", isOn: Binding(
                    get: { updater.automaticallyChecksForUpdates },
                    set: { updater.automaticallyChecksForUpdates = $0 }
                ))
                Button("Check for Updates…", action: updater.checkForUpdates)
                    .disabled(!updater.canCheckForUpdates)
            }

            Section {
                Toggle("Hide meetings while screen sharing", isOn: $settings.hideWhileScreenSharing)
                LabeledContent("Screen sharing right now") {
                    Label(
                        screenShare.isSharing ? "Detected" : "Not detected",
                        systemImage: screenShare.isSharing ? "record.circle" : "circle"
                    )
                    .foregroundStyle(screenShare.isSharing ? .orange : .secondary)
                }
            } header: {
                Text("Privacy")
            } footer: {
                Text(ScreenShareMonitor.isCaptureDetectionAvailable
                     ? "While your screen is shared, recorded or mirrored, the menu bar shows only \"Up next\" and full-screen reminders are skipped."
                     : "Screen capture detection is not available on this macOS version. Only screen mirroring and macOS Screen Sharing are detected.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .onAppear { launchAtLogin = LaunchAtLogin.isOn }
        .task { notificationsDenied = await notifier.isDenied() }
    }
}

private struct CalendarSettingsView: View {
    @Bindable var settings: AppSettings
    let store: CalendarStore

    private var sources: [String] {
        Array(Set(store.calendars.map(\.source))).sorted()
    }

    var body: some View {
        Form {
            if store.calendars.isEmpty {
                Text("No calendars available. Check the Permissions tab.")
                    .foregroundStyle(.secondary)
            }
            ForEach(sources, id: \.self) { source in
                Section(source) {
                    ForEach(store.calendars.filter { $0.source == source }) { calendar in
                        Toggle(isOn: binding(for: calendar)) {
                            HStack(spacing: 8) {
                                Circle().fill(calendar.color).frame(width: 10, height: 10)
                                Text(calendar.title)
                            }
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    private func binding(for calendar: CalendarInfo) -> Binding<Bool> {
        Binding(
            get: { !settings.excludedCalendarIDs.contains(calendar.id) },
            set: { included in
                if included {
                    settings.excludedCalendarIDs.remove(calendar.id)
                } else {
                    settings.excludedCalendarIDs.insert(calendar.id)
                }
                store.reload()
            }
        )
    }
}

private struct AppearanceSettingsView: View {
    @Bindable var settings: AppSettings
    let reminder: ReminderController
    @State private var editing: ReminderTemplate?
    @State private var confirmingDeletion = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)

    var body: some View {
        Form {
            Section("Reminder template") {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(settings.allTemplates) { template in
                        Button { settings.templateID = template.id } label: {
                            TemplateCard(template: template, isSelected: template.id == settings.templateID)
                        }
                        .buttonStyle(.plain)
                    }
                    Button { editing = settings.selectedTemplate.duplicated(named: String(localized: "My template")) } label: {
                        NewTemplateCard()
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 6)
            }

            Section {
                HStack {
                    Button("Show test reminder") {
                        reminder.show(.sample(), template: settings.selectedTemplate)
                    }
                    Spacer()
                    if settings.selectedTemplate.isBuiltIn {
                        Button("Duplicate…") {
                            editing = settings.selectedTemplate.duplicated(named: String(localized: "\(settings.selectedTemplate.displayName) copy"))
                        }
                    } else {
                        Button("Edit…") { editing = settings.selectedTemplate }
                        Button("Delete", role: .destructive) { confirmingDeletion = true }
                    }
                }
            } footer: {
                Text(settings.selectedTemplate.isBuiltIn
                     ? "Built-in templates can't be changed. Duplicate one to make it your own."
                     : "Custom template, editable and stored on this Mac.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .sheet(item: $editing) { template in
            TemplateEditor(template: template) { saved in
                settings.save(saved)
                settings.templateID = saved.id
            }
        }
        .alert("Delete \"\(settings.selectedTemplate.displayName)\"?", isPresented: $confirmingDeletion) {
            Button("Delete", role: .destructive) { settings.delete(settings.selectedTemplate) }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct TemplateCard: View {
    let template: ReminderTemplate
    let isSelected: Bool
    var width: CGFloat = 140

    var body: some View {
        VStack(spacing: 6) {
            ReminderPreview(template: template, width: width)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(isSelected ? Color.accentColor : Color.primary.opacity(0.12), lineWidth: isSelected ? 3 : 1)
                )
            Text(template.displayName)
                .font(.callout)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isSelected ? .primary : .secondary)
                .lineLimit(1)
        }
        .contentShape(Rectangle())
    }
}

private struct NewTemplateCard: View {
    var body: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.primary.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .frame(width: 140, height: 140 * 800 / 1280)
                .overlay(Image(systemName: "plus").font(.title2).foregroundStyle(.secondary))
            Text("New template")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}

struct ReminderPreview: View {
    let template: ReminderTemplate
    let width: CGFloat

    private var scale: CGFloat { width / 1280 }

    var body: some View {
        ReminderView(meeting: .sample(), template: template, isInteractive: false) {}
            .frame(width: 1280, height: 800)
            .scaleEffect(scale)
            .frame(width: width, height: 800 * scale)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.25, green: 0.45, blue: 0.85), Color(red: 0.85, green: 0.45, blue: 0.6), Color(red: 0.98, green: 0.75, blue: 0.45)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .allowsHitTesting(false)
    }
}

private struct TemplateEditor: View {
    @State var template: ReminderTemplate
    let onSave: (ReminderTemplate) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 16) {
                Form {
                    TextField("Name", text: $template.name)
                    Picker("Background", selection: $template.background) {
                        ForEach(ReminderTemplate.Background.allCases) { Text($0.label).tag($0) }
                    }
                    if template.background == .solid {
                        ColorPicker("Background color", selection: colorBinding(\.solidColor), supportsOpacity: false)
                    }
                    ColorPicker("Text color", selection: colorBinding(\.textColor), supportsOpacity: false)
                    Picker("Font", selection: $template.fontStyle) {
                        ForEach(ReminderTemplate.FontStyle.allCases) { Text($0.label).tag($0) }
                    }
                    Slider(value: $template.titleSize, in: 32...112, step: 4) {
                        Text("Title size")
                    }
                    Toggle("Show countdown", isOn: $template.showCountdown)
                    Toggle("Show calendar color accent", isOn: $template.showAccent)
                }
                .formStyle(.grouped)
                .frame(width: 320)

                ReminderPreview(template: template, width: 340)
                    .padding(.top, 20)
            }
            Divider()
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save") {
                    onSave(template)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(template.name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()
        }
        .frame(width: 720)
    }

    private func colorBinding(_ keyPath: WritableKeyPath<ReminderTemplate, RGBColor>) -> Binding<Color> {
        Binding(
            get: { template[keyPath: keyPath].color },
            set: { template[keyPath: keyPath] = RGBColor($0) }
        )
    }
}

private struct PermissionsSettingsView: View {
    let store: CalendarStore
    let notifier: MeetingNotifier
    @State private var notificationStatus = UNAuthorizationStatus.notDetermined
    @State private var calendarStatus = EKEventStore.authorizationStatus(for: .event)
    @State private var loginStatus = SMAppService.mainApp.status
    @Environment(\.openURL) private var openURL

    var body: some View {
        Form {
            Section {
                PermissionRow(
                    title: "Calendar full access",
                    detail: calendarStatus.permissionDetail,
                    isGranted: calendarStatus == .fullAccess
                ) {
                    if calendarStatus == .notDetermined {
                        Button("Request access") {
                            Task {
                                await store.start()
                                refresh()
                            }
                        }
                    } else if calendarStatus != .fullAccess {
                        Button("Open System Settings") {
                            open("x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")
                        }
                    }
                }
                PermissionRow(
                    title: "Launch at login",
                    detail: loginDetail,
                    isGranted: loginStatus == .enabled
                ) {
                    if loginStatus == .requiresApproval {
                        Button("Open System Settings") {
                            SMAppService.openSystemSettingsLoginItems()
                        }
                    }
                }
                PermissionRow(
                    title: "Notifications",
                    detail: notificationDetail,
                    isGranted: [.authorized, .provisional].contains(notificationStatus)
                ) {
                    if notificationStatus == .notDetermined {
                        Button("Request access") {
                            Task {
                                _ = await notifier.requestAuthorization()
                                refresh()
                            }
                        }
                    } else if notificationStatus == .denied {
                        Button("Open System Settings") {
                            open("x-apple.systempreferences:com.apple.Notifications-Settings.extension")
                        }
                    }
                }
            } footer: {
                Text("Changed a permission in System Settings? Relaunch upnext to apply it.")
                    .foregroundStyle(.secondary)
            }
            Section {
                Button("Relaunch upnext", action: relaunchApp)
            }
        }
        .formStyle(.grouped)
        .onAppear(perform: refresh)
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in refresh() }
    }

    private var loginDetail: LocalizedStringKey {
        switch loginStatus {
        case .enabled: "upnext starts when you log in."
        case .requiresApproval: "Waiting for approval in System Settings > General > Login Items."
        default: "Off. Turn it on in the General tab."
        }
    }

    private var notificationDetail: LocalizedStringKey {
        switch notificationStatus {
        case .authorized, .provisional, .ephemeral: "upnext can send notifications at calendar alert times."
        case .notDetermined: "Only needed for notifications at calendar alert times. Not requested yet."
        default: "Notifications are off. Enable upnext under Notifications."
        }
    }

    private func refresh() {
        calendarStatus = EKEventStore.authorizationStatus(for: .event)
        loginStatus = SMAppService.mainApp.status
        Task { notificationStatus = await notifier.authorizationStatus() }
    }

    private func open(_ string: String) {
        if let url = URL(string: string) { openURL(url) }
    }

}

private func relaunchApp() {
    let configuration = NSWorkspace.OpenConfiguration()
    configuration.createsNewApplicationInstance = true
    NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration) { @Sendable app, error in
        guard app != nil, error == nil else { return }
        Task { @MainActor in NSApplication.shared.terminate(nil) }
    }
}

struct PermissionRow<Actions: View>: View {
    let title: LocalizedStringKey
    let detail: LocalizedStringKey
    let isGranted: Bool
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: isGranted ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundStyle(isGranted ? .green : .orange)
                .font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            actions()
        }
    }
}

private struct AboutView: View {
    let onboarding: OnboardingController
    private let repository = URL(string: "https://github.com/xenofex7/upnext")!
    private let license = URL(string: "https://github.com/xenofex7/upnext/blob/main/LICENSE")!
    private let changelog = URL(string: "https://github.com/xenofex7/upnext/blob/main/CHANGELOG.md")!

    private var version: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "-"
        return String(localized: "Version \(short) (\(build))")
    }

    var body: some View {
        VStack(spacing: 10) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
            Text("upnext").font(.title.bold())
            Text(version).foregroundStyle(.secondary)
            Text("Keeps your next meeting in sight. Reads local calendars only, no accounts, no tracking.")
                .multilineTextAlignment(.center)
                .frame(maxWidth: 360)
                .padding(.top, 4)
            HStack(spacing: 16) {
                Link("GitHub", destination: repository)
                Link("Changelog", destination: changelog)
                Link("MIT License", destination: license)
            }
            .padding(.top, 8)
            Button("Show introduction", action: onboarding.show)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

func leadTimeLabel(_ seconds: Int) -> LocalizedStringKey {
    switch seconds {
    case 0: "When the meeting starts"
    case ..<60: "\(seconds) s before"
    default: "\(seconds / 60) min before"
    }
}

enum LaunchAtLogin {
    static var isOn: Bool {
        [.enabled, .requiresApproval].contains(SMAppService.mainApp.status)
    }

    static func set(_ enabled: Bool) {
        try? enabled ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
    }
}

extension EKAuthorizationStatus {
    var permissionDetail: LocalizedStringKey {
        switch self {
        case .fullAccess: "upnext can read all your calendars."
        case .notDetermined: "upnext has not asked for access yet."
        case .writeOnly: "Only write access granted. upnext needs full access."
        default: "Access denied. Enable upnext under Privacy & Security > Calendars."
        }
    }
}
