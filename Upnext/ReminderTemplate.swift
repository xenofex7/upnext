import AppKit
import SwiftUI

struct RGBColor: Codable, Hashable {
    var red: Double
    var green: Double
    var blue: Double

    init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    init(_ color: Color) {
        let srgb = NSColor(color).usingColorSpace(.sRGB) ?? .white
        self.init(red: srgb.redComponent, green: srgb.greenComponent, blue: srgb.blueComponent)
    }

    var color: Color { Color(red: red, green: green, blue: blue) }

    var isLight: Bool { 0.299 * red + 0.587 * green + 0.114 * blue > 0.6 }

    static let white = RGBColor(red: 1, green: 1, blue: 1)
    static let ink = RGBColor(red: 0.08, green: 0.08, blue: 0.1)
    static let indigo = RGBColor(red: 0.13, green: 0.07, blue: 0.3)
    static let pine = RGBColor(red: 0.06, green: 0.24, blue: 0.16)
    static let gold = RGBColor(red: 0.98, green: 0.85, blue: 0.55)
    static let night = RGBColor(red: 0.05, green: 0.05, blue: 0.12)
    static let dusk = RGBColor(red: 0.08, green: 0.04, blue: 0.1)
    static let pumpkin = RGBColor(red: 1, green: 0.62, blue: 0.2)
    static let wine = RGBColor(red: 0.16, green: 0.03, blue: 0.06)
    static let blush = RGBColor(red: 1, green: 0.78, blue: 0.82)
    static let cream = RGBColor(red: 0.97, green: 0.95, blue: 0.9)
    static let moss = RGBColor(red: 0.2, green: 0.24, blue: 0.16)
}

struct ReminderTemplate: Codable, Identifiable, Hashable {
    enum Background: String, Codable, CaseIterable, Identifiable {
        case darkBlur, lightBlur, tintedBlur, calendarColor, solid

        var id: Self { self }

        var label: String {
            switch self {
            case .darkBlur: String(localized: "Dark blur")
            case .lightBlur: String(localized: "Light blur")
            case .tintedBlur: String(localized: "Tinted blur")
            case .calendarColor: String(localized: "Calendar color")
            case .solid: String(localized: "Solid color")
            }
        }
    }

    enum Appearance: String, Codable, CaseIterable, Identifiable {
        case auto, light, dark

        var id: Self { self }

        var label: String {
            switch self {
            case .auto: String(localized: "Auto")
            case .light: String(localized: "Light")
            case .dark: String(localized: "Dark")
            }
        }
    }

    enum FontStyle: String, Codable, CaseIterable, Identifiable {
        case rounded, standard, serif, monospaced

        var id: Self { self }

        var label: String {
            switch self {
            case .rounded: String(localized: "Rounded")
            case .standard: String(localized: "Standard")
            case .serif: String(localized: "Serif")
            case .monospaced: String(localized: "Monospaced")
            }
        }

        var design: Font.Design {
            switch self {
            case .rounded: .rounded
            case .standard: .default
            case .serif: .serif
            case .monospaced: .monospaced
            }
        }
    }

    var id: UUID
    var name: String
    var background: Background
    var solidColor: RGBColor
    var textColor: RGBColor
    var fontStyle: FontStyle
    var titleSize: Double
    var showCountdown: Bool
    var showAccent: Bool
    var appearance: Appearance = .auto
    var backgroundImages: [String] = []

    var isBuiltIn: Bool { Self.builtIns.contains { $0.id == id } }

    var displayName: String {
        switch id {
        case Self.midnight.id: String(localized: "Midnight")
        case Self.daylight.id: String(localized: "Daylight")
        case Self.calendar.id: String(localized: "Calendar color")
        case Self.minimal.id: String(localized: "Minimal")
        case Self.tinted.id: String(localized: "Tinted")
        case Self.christmas.id: String(localized: "Christmas")
        case Self.newYear.id: String(localized: "New Year")
        case Self.halloween.id: String(localized: "Halloween")
        case Self.valentine.id: String(localized: "Valentine's Day")
        case Self.easter.id: String(localized: "Easter")
        default: name
        }
    }

    func colorScheme(system: ColorScheme) -> ColorScheme {
        switch appearance {
        case .auto: system
        case .light: .light
        case .dark: .dark
        }
    }

    func resolvedTextColor(in scheme: ColorScheme) -> RGBColor {
        guard background == .tintedBlur else { return textColor }
        return scheme == .dark ? .white : .ink
    }

    func duplicated(named name: String) -> ReminderTemplate {
        var copy = self
        copy.id = UUID()
        copy.name = name
        return copy
    }

    static let midnight = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
        name: "Midnight", background: .darkBlur, solidColor: .indigo, textColor: .white,
        fontStyle: .rounded, titleSize: 64, showCountdown: true, showAccent: true
    )

    static let daylight = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
        name: "Daylight", background: .lightBlur, solidColor: .white, textColor: .ink,
        fontStyle: .standard, titleSize: 60, showCountdown: true, showAccent: true
    )

    static let calendar = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
        name: "Calendar color", background: .calendarColor, solidColor: .indigo, textColor: .white,
        fontStyle: .rounded, titleSize: 72, showCountdown: true, showAccent: false
    )

    static let minimal = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
        name: "Minimal", background: .solid, solidColor: .ink, textColor: .white,
        fontStyle: .monospaced, titleSize: 48, showCountdown: false, showAccent: false
    )

    static let tinted = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000005")!,
        name: "Tinted", background: .tintedBlur, solidColor: .indigo, textColor: .white,
        fontStyle: .rounded, titleSize: 64, showCountdown: true, showAccent: true
    )

    static let builtIns = [midnight, daylight, tinted, calendar, minimal]

    static let christmas = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000101")!,
        name: "Christmas", background: .solid, solidColor: .pine, textColor: .gold,
        fontStyle: .serif, titleSize: 68, showCountdown: true, showAccent: false,
        backgroundImages: (1...6).map { "SeasonalChristmas\($0)" }
    )

    static let newYear = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000102")!,
        name: "New Year", background: .solid, solidColor: .night, textColor: .gold,
        fontStyle: .serif, titleSize: 68, showCountdown: true, showAccent: false,
        backgroundImages: (1...6).map { "SeasonalNewYear\($0)" }
    )

    static let halloween = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000103")!,
        name: "Halloween", background: .solid, solidColor: .dusk, textColor: .pumpkin,
        fontStyle: .serif, titleSize: 68, showCountdown: true, showAccent: false,
        backgroundImages: (1...6).map { "SeasonalHalloween\($0)" }
    )

    static let valentine = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000104")!,
        name: "Valentine's Day", background: .solid, solidColor: .wine, textColor: .blush,
        fontStyle: .serif, titleSize: 68, showCountdown: true, showAccent: false,
        backgroundImages: (1...6).map { "SeasonalValentine\($0)" }
    )

    static let easter = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000105")!,
        name: "Easter", background: .solid, solidColor: .cream, textColor: .moss,
        fontStyle: .serif, titleSize: 68, showCountdown: true, showAccent: false,
        backgroundImages: (1...6).map { "SeasonalEaster\($0)" }
    )

    static let seasonals = [valentine, easter, halloween, christmas, newYear]

    static func seasonal(on date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> ReminderTemplate? {
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = day.year, let month = day.month, let dayOfMonth = day.day else { return nil }
        if (month == 12 && dayOfMonth == 31) || (month == 1 && dayOfMonth == 1) { return newYear }
        if month == 2 && dayOfMonth == 14 { return valentine }
        if month == 10 && dayOfMonth >= 25 { return halloween }
        if let easterSunday = easterSunday(year: year, calendar: calendar),
           let goodFriday = calendar.date(byAdding: .day, value: -2, to: easterSunday),
           let afterEasterMonday = calendar.date(byAdding: .day, value: 2, to: easterSunday),
           (goodFriday..<afterEasterMonday).contains(calendar.startOfDay(for: date)) {
            return easter
        }
        guard let advent = firstSundayOfAdvent(year: year, calendar: calendar),
              let afterBoxingDay = calendar.date(from: DateComponents(year: year, month: 12, day: 27)),
              (advent..<afterBoxingDay).contains(calendar.startOfDay(for: date))
        else { return nil }
        return christmas
    }

    static func easterSunday(year: Int, calendar: Calendar) -> Date? {
        let a = year % 19, b = year / 100, c = year % 100
        let d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4, k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = (h + l - 7 * m + 114) % 31 + 1
        return calendar.date(from: DateComponents(year: year, month: month, day: day))
    }

    static func firstSundayOfAdvent(year: Int, calendar: Calendar) -> Date? {
        guard let christmasDay = calendar.date(from: DateComponents(year: year, month: 12, day: 25)) else { return nil }
        let weekday = calendar.component(.weekday, from: christmasDay)
        let daysBackToFourthAdvent = weekday == 1 ? 7 : weekday - 1
        return calendar.date(byAdding: .day, value: -daysBackToFourthAdvent - 21, to: christmasDay)
    }
}

extension ReminderTemplate {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        background = try container.decode(Background.self, forKey: .background)
        solidColor = try container.decode(RGBColor.self, forKey: .solidColor)
        textColor = try container.decode(RGBColor.self, forKey: .textColor)
        fontStyle = try container.decode(FontStyle.self, forKey: .fontStyle)
        titleSize = try container.decode(Double.self, forKey: .titleSize)
        showCountdown = try container.decode(Bool.self, forKey: .showCountdown)
        showAccent = try container.decode(Bool.self, forKey: .showAccent)
        appearance = try container.decodeIfPresent(Appearance.self, forKey: .appearance) ?? .auto
        backgroundImages = try container.decodeIfPresent([String].self, forKey: .backgroundImages) ?? []
    }
}
