import Foundation
import Testing
@testable import Upnext

@MainActor
struct AppSettingsTests {
    private func makeDefaults() -> UserDefaults {
        let name = "upnext-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func usesDefaultsOnFirstLaunch() {
        let settings = AppSettings(defaults: makeDefaults())
        #expect(settings.leadSeconds == 60)
        #expect(settings.excludedCalendarIDs.isEmpty)
        #expect(settings.selectedTemplate == .midnight)
        #expect(!settings.hideWhileScreenSharing)
        #expect(!settings.notifyAtCalendarAlerts)
    }

    @Test func detectsEarlierLaunchesFromUpdater() {
        let defaults = makeDefaults()
        #expect(!AppSettings(defaults: defaults).hadLaunchedBefore)
        defaults.set(true, forKey: "SUHasLaunchedBefore")
        #expect(AppSettings(defaults: defaults).hadLaunchedBefore)
    }

    @Test func firstLaunchEndsOnceAVersionWasSeenOrTheUpdaterRanBefore() {
        #expect(AppSettings(defaults: makeDefaults()).isFirstLaunch)

        let seen = makeDefaults()
        AppSettings(defaults: seen).lastSeenVersion = "2.2.0"
        #expect(!AppSettings(defaults: seen).isFirstLaunch)

        let updated = makeDefaults()
        updated.set(true, forKey: "SUHasLaunchedBefore")
        #expect(!AppSettings(defaults: updated).isFirstLaunch)
    }

    @Test func migratesLeadTimeFromMinutes() {
        let defaults = makeDefaults()
        defaults.set(5, forKey: "leadMinutes")
        #expect(AppSettings(defaults: defaults).leadSeconds == 300)
        defaults.set(0, forKey: "leadMinutes")
        #expect(AppSettings(defaults: defaults).leadSeconds == 0)
    }

    @Test func persistsScreenSharingPrivacy() {
        let defaults = makeDefaults()
        AppSettings(defaults: defaults).hideWhileScreenSharing = true
        #expect(AppSettings(defaults: defaults).hideWhileScreenSharing)
    }

    @Test func persistsChanges() {
        let defaults = makeDefaults()
        let settings = AppSettings(defaults: defaults)
        let custom = ReminderTemplate.daylight.duplicated(named: "Mine")
        settings.leadSeconds = 15
        settings.excludedCalendarIDs = ["work"]
        settings.save(custom)
        settings.templateID = custom.id

        let reloaded = AppSettings(defaults: defaults)
        #expect(reloaded.leadSeconds == 15)
        #expect(reloaded.excludedCalendarIDs == ["work"])
        #expect(reloaded.selectedTemplate == custom)
    }

    @Test func deletingSelectedTemplateFallsBackToMidnight() {
        let settings = AppSettings(defaults: makeDefaults())
        let custom = ReminderTemplate.minimal.duplicated(named: "Temp")
        settings.save(custom)
        settings.templateID = custom.id
        settings.delete(custom)
        #expect(settings.customTemplates.isEmpty)
        #expect(settings.selectedTemplate == .midnight)
    }

    @Test func savingExistingTemplateUpdatesInPlace() {
        let settings = AppSettings(defaults: makeDefaults())
        var custom = ReminderTemplate.midnight.duplicated(named: "A")
        settings.save(custom)
        custom.name = "B"
        settings.save(custom)
        #expect(settings.customTemplates.map(\.name) == ["B"])
    }

    @Test func seasonalThemeReplacesTheSelectedTemplateUnlessTurnedOff() {
        let settings = AppSettings(defaults: makeDefaults())
        let christmasEve = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 9))!
        #expect(settings.seasonalThemes)
        #expect(settings.reminderTemplate(on: christmasEve) == .christmas)
        settings.seasonalThemes = false
        #expect(settings.reminderTemplate(on: christmasEve) == .midnight)
    }

    @Test func appearanceOfBuiltInTintedTemplateIsStored() {
        let defaults = makeDefaults()
        let settings = AppSettings(defaults: defaults)
        settings.templateID = ReminderTemplate.tinted.id
        settings.setAppearance(.dark)
        #expect(AppSettings(defaults: defaults).selectedTemplate.appearance == .dark)
        #expect(settings.customTemplates.isEmpty)
    }

    @Test func builtInTemplatesAreMarked() {
        let allBuiltIn = ReminderTemplate.builtIns.allSatisfy { $0.isBuiltIn }
        #expect(allBuiltIn)
        #expect(!ReminderTemplate.midnight.duplicated(named: "Copy").isBuiltIn)
    }
}
