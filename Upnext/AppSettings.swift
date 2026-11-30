import Foundation
import Observation

@MainActor
@Observable
final class AppSettings {
    static let leadTimeOptions = [0, 1, 2, 3, 5, 10]

    private enum Key {
        static let leadMinutes = "leadMinutes"
        static let excludedCalendarIDs = "excludedCalendarIDs"
        static let templateID = "templateID"
        static let customTemplates = "customTemplates"
        static let hideWhileScreenSharing = "hideWhileScreenSharing"
        static let notifyAtCalendarAlerts = "notifyAtCalendarAlerts"
        static let lastSeenVersion = "lastSeenVersion"
        static let sparkleHasLaunchedBefore = "SUHasLaunchedBefore"
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored let hadLaunchedBefore: Bool

    var leadMinutes: Int {
        didSet { defaults.set(leadMinutes, forKey: Key.leadMinutes) }
    }

    var excludedCalendarIDs: Set<String> {
        didSet { defaults.set(Array(excludedCalendarIDs), forKey: Key.excludedCalendarIDs) }
    }

    var templateID: UUID {
        didSet { defaults.set(templateID.uuidString, forKey: Key.templateID) }
    }

    var customTemplates: [ReminderTemplate] {
        didSet { defaults.set(try? JSONEncoder().encode(customTemplates), forKey: Key.customTemplates) }
    }

    var hideWhileScreenSharing: Bool {
        didSet { defaults.set(hideWhileScreenSharing, forKey: Key.hideWhileScreenSharing) }
    }

    var notifyAtCalendarAlerts: Bool {
        didSet { defaults.set(notifyAtCalendarAlerts, forKey: Key.notifyAtCalendarAlerts) }
    }

    var lastSeenVersion: String? {
        didSet { defaults.set(lastSeenVersion, forKey: Key.lastSeenVersion) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        hadLaunchedBefore = defaults.bool(forKey: Key.sparkleHasLaunchedBefore)
        hideWhileScreenSharing = defaults.bool(forKey: Key.hideWhileScreenSharing)
        notifyAtCalendarAlerts = defaults.bool(forKey: Key.notifyAtCalendarAlerts)
        lastSeenVersion = defaults.string(forKey: Key.lastSeenVersion)
        leadMinutes = defaults.object(forKey: Key.leadMinutes) as? Int ?? 1
        excludedCalendarIDs = Set(defaults.stringArray(forKey: Key.excludedCalendarIDs) ?? [])
        templateID = defaults.string(forKey: Key.templateID).flatMap(UUID.init) ?? ReminderTemplate.midnight.id
        customTemplates = defaults.data(forKey: Key.customTemplates)
            .flatMap { try? JSONDecoder().decode([ReminderTemplate].self, from: $0) } ?? []
    }

    var isFirstLaunch: Bool { lastSeenVersion == nil && !hadLaunchedBefore }

    var allTemplates: [ReminderTemplate] { ReminderTemplate.builtIns + customTemplates }

    var selectedTemplate: ReminderTemplate {
        allTemplates.first { $0.id == templateID } ?? .midnight
    }

    func save(_ template: ReminderTemplate) {
        if let index = customTemplates.firstIndex(where: { $0.id == template.id }) {
            customTemplates[index] = template
        } else {
            customTemplates.append(template)
        }
    }

    func delete(_ template: ReminderTemplate) {
        customTemplates.removeAll { $0.id == template.id }
        if templateID == template.id { templateID = ReminderTemplate.midnight.id }
    }
}
