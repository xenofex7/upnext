import Foundation
import Observation

@MainActor
@Observable
final class AppSettings {
    static let leadTimeOptions = [0, 15, 30, 60, 120, 180, 300, 600]

    private enum Key {
        static let leadSeconds = "leadSeconds"
        static let legacyLeadMinutes = "leadMinutes"
        static let excludedCalendarIDs = "excludedCalendarIDs"
        static let templateID = "templateID"
        static let customTemplates = "customTemplates"
        static let tintedAppearance = "tintedAppearance"
        static let seasonalThemes = "seasonalThemes"
        static let hideWhileScreenSharing = "hideWhileScreenSharing"
        static let notifyAtCalendarAlerts = "notifyAtCalendarAlerts"
        static let lastSeenVersion = "lastSeenVersion"
        static let sparkleHasLaunchedBefore = "SUHasLaunchedBefore"
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored let hadLaunchedBefore: Bool

    var leadSeconds: Int {
        didSet { defaults.set(leadSeconds, forKey: Key.leadSeconds) }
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

    var tintedAppearance: ReminderTemplate.Appearance {
        didSet { defaults.set(tintedAppearance.rawValue, forKey: Key.tintedAppearance) }
    }

    var seasonalThemes: Bool {
        didSet { defaults.set(seasonalThemes, forKey: Key.seasonalThemes) }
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
        leadSeconds = defaults.object(forKey: Key.leadSeconds) as? Int
            ?? (defaults.object(forKey: Key.legacyLeadMinutes) as? Int).map { $0 * 60 }
            ?? 60
        excludedCalendarIDs = Set(defaults.stringArray(forKey: Key.excludedCalendarIDs) ?? [])
        templateID = defaults.string(forKey: Key.templateID).flatMap(UUID.init) ?? ReminderTemplate.midnight.id
        customTemplates = defaults.data(forKey: Key.customTemplates)
            .flatMap { try? JSONDecoder().decode([ReminderTemplate].self, from: $0) } ?? []
        tintedAppearance = defaults.string(forKey: Key.tintedAppearance).flatMap(ReminderTemplate.Appearance.init) ?? .auto
        seasonalThemes = defaults.object(forKey: Key.seasonalThemes) as? Bool ?? true
    }

    var isFirstLaunch: Bool { lastSeenVersion == nil && !hadLaunchedBefore }

    var allTemplates: [ReminderTemplate] {
        ReminderTemplate.builtIns.map { builtIn in
            var template = builtIn
            if template.background == .tintedBlur { template.appearance = tintedAppearance }
            return template
        } + customTemplates
    }

    var selectedTemplate: ReminderTemplate {
        allTemplates.first { $0.id == templateID } ?? .midnight
    }

    func reminderTemplate(on date: Date) -> ReminderTemplate {
        guard seasonalThemes, let seasonal = ReminderTemplate.seasonal(on: date) else { return selectedTemplate }
        return seasonal
    }

    func setAppearance(_ appearance: ReminderTemplate.Appearance) {
        var template = selectedTemplate
        if template.isBuiltIn {
            tintedAppearance = appearance
        } else {
            template.appearance = appearance
            save(template)
        }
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
