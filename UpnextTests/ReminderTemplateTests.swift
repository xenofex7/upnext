import AppKit
import Foundation
import SwiftUI
import Testing
@testable import Upnext

struct ReminderTemplateTests {
    private let calendar = Calendar(identifier: .gregorian)

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    @Test(arguments: [(2022, 11, 27), (2026, 11, 29), (2027, 11, 28), (2028, 12, 3)])
    func firstSundayOfAdvent(year: Int, month: Int, day: Int) {
        let advent = ReminderTemplate.firstSundayOfAdvent(year: year, calendar: calendar)
        #expect(advent == calendar.date(from: DateComponents(year: year, month: month, day: day)))
    }

    @Test func christmasRunsFromFirstAdventThroughBoxingDay() {
        #expect(ReminderTemplate.seasonal(on: date(2026, 11, 28, hour: 23), calendar: calendar) == nil)
        #expect(ReminderTemplate.seasonal(on: date(2026, 11, 29, hour: 0), calendar: calendar) == .christmas)
        #expect(ReminderTemplate.seasonal(on: date(2026, 12, 26, hour: 23), calendar: calendar) == .christmas)
        #expect(ReminderTemplate.seasonal(on: date(2026, 12, 27, hour: 0), calendar: calendar) == nil)
    }

    @Test func newYearCoversNewYearsEveAndNewYearsDay() {
        #expect(ReminderTemplate.seasonal(on: date(2026, 12, 30), calendar: calendar) == nil)
        #expect(ReminderTemplate.seasonal(on: date(2026, 12, 31), calendar: calendar) == .newYear)
        #expect(ReminderTemplate.seasonal(on: date(2027, 1, 1), calendar: calendar) == .newYear)
        #expect(ReminderTemplate.seasonal(on: date(2027, 1, 2), calendar: calendar) == nil)
        #expect(ReminderTemplate.seasonal(on: date(2027, 7, 15), calendar: calendar) == nil)
    }

    @Test(arguments: [(2025, 4, 20), (2026, 4, 5), (2027, 3, 28), (2028, 4, 16), (2038, 4, 25)])
    func easterSunday(year: Int, month: Int, day: Int) {
        let easter = ReminderTemplate.easterSunday(year: year, calendar: calendar)
        #expect(easter == calendar.date(from: DateComponents(year: year, month: month, day: day)))
    }

    @Test func easterRunsFromGoodFridayThroughEasterMonday() {
        #expect(ReminderTemplate.seasonal(on: date(2026, 4, 2, hour: 23), calendar: calendar) == nil)
        #expect(ReminderTemplate.seasonal(on: date(2026, 4, 3, hour: 0), calendar: calendar) == .easter)
        #expect(ReminderTemplate.seasonal(on: date(2026, 4, 6, hour: 23), calendar: calendar) == .easter)
        #expect(ReminderTemplate.seasonal(on: date(2026, 4, 7, hour: 0), calendar: calendar) == nil)
    }

    @Test func valentinesDayIsFebruary14() {
        #expect(ReminderTemplate.seasonal(on: date(2027, 2, 13), calendar: calendar) == nil)
        #expect(ReminderTemplate.seasonal(on: date(2027, 2, 14), calendar: calendar) == .valentine)
        #expect(ReminderTemplate.seasonal(on: date(2027, 2, 15), calendar: calendar) == nil)
    }

    @Test func halloweenRunsFromOctober25ThroughOctober31() {
        #expect(ReminderTemplate.seasonal(on: date(2026, 10, 24, hour: 23), calendar: calendar) == nil)
        #expect(ReminderTemplate.seasonal(on: date(2026, 10, 25, hour: 0), calendar: calendar) == .halloween)
        #expect(ReminderTemplate.seasonal(on: date(2026, 10, 31, hour: 23), calendar: calendar) == .halloween)
        #expect(ReminderTemplate.seasonal(on: date(2026, 11, 1, hour: 0), calendar: calendar) == nil)
    }

    @Test(arguments: ReminderTemplate.seasonals)
    func seasonalBackgroundImagesAreBundled(template: ReminderTemplate) {
        #expect(template.backgroundImages.count == 6)
        for name in template.backgroundImages {
            #expect(NSImage(named: name) != nil, "\(name) is missing")
        }
    }

    @Test func tintedTemplateFollowsAppearance() {
        var tinted = ReminderTemplate.tinted
        #expect(tinted.colorScheme(system: .dark) == .dark)
        #expect(tinted.resolvedTextColor(in: .light) == .ink)
        #expect(tinted.resolvedTextColor(in: .dark) == .white)
        tinted.appearance = .light
        #expect(tinted.colorScheme(system: .dark) == .light)
        #expect(ReminderTemplate.daylight.resolvedTextColor(in: .dark) == ReminderTemplate.daylight.textColor)
    }

    @Test func decodesTemplatesSavedBeforeAppearanceExisted() throws {
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(ReminderTemplate.midnight.duplicated(named: "Old"))) as! [String: Any]
        json.removeValue(forKey: "appearance")
        let decoded = try JSONDecoder().decode(ReminderTemplate.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded.name == "Old")
        #expect(decoded.appearance == .auto)
    }
}
