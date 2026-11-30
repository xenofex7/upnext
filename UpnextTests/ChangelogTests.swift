import Foundation
import Testing
@testable import Upnext

struct ChangelogTests {
    private let sample = """
    # Changelog

    ## [Unreleased]

    ### Added
    - Not released yet

    ## [2.1.0] - 2026-12-01

    ### Added
    - What's new window

    ### Fixed
    - Toolbar flicker

    ## [2.0.0] - 2026-11-30

    ### Added
    - Six languages

    ## [1.1.0] - 2026-11-30

    ### Added
    - In-app updates
    """

    @Test func parsesReleasesAndSkipsUnreleased() {
        let releases = Changelog.parse(sample)
        #expect(releases.map(\.version) == ["2.1.0", "2.0.0", "1.1.0"])
        #expect(releases[0].sections == [
            .init(title: "Added", items: ["What's new window"]),
            .init(title: "Fixed", items: ["Toolbar flicker"]),
        ])
    }

    @Test func selectsReleasesSinceLastSeen() {
        let releases = Changelog.parse(sample)
        #expect(Changelog.releases(releases, after: "1.1.0", upTo: "2.1.0").map(\.version) == ["2.1.0", "2.0.0"])
        #expect(Changelog.releases(releases, after: nil, upTo: "2.1.0").map(\.version) == ["2.1.0"])
        #expect(Changelog.releases(releases, after: "2.1.0", upTo: "2.1.0").isEmpty)
    }

    @Test func comparesVersionsNumerically() {
        #expect(Changelog.compare("2.10.0", "2.9.1") > 0)
        #expect(Changelog.compare("1.0", "1.0.0") == 0)
    }

    @Test(arguments: ["de", "fr", "it", "es", "pt"])
    func everyBundledEntryIsTranslated(language: String) throws {
        let changelog = try #require(Bundle.main.url(forResource: "CHANGELOG", withExtension: "md"))
        let entries = try String(contentsOf: changelog, encoding: .utf8)
            .components(separatedBy: .newlines)
            .filter { $0.hasPrefix("- ") }
            .map { String($0.dropFirst(2)).trimmingCharacters(in: .whitespaces) }
        let translations = try #require(Bundle.main.path(forResource: language, ofType: "lproj").flatMap(Bundle.init(path:)))
        let missing = "\u{0}"
        let untranslated = entries.filter { translations.localizedString(forKey: $0, value: missing, table: "Changelog") == missing }
        #expect(!entries.isEmpty)
        #expect(untranslated.isEmpty)
    }
}
