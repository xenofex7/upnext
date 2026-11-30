import Foundation

struct ChangelogRelease: Identifiable, Equatable {
    struct Section: Equatable {
        let title: String
        let items: [String]
    }

    let version: String
    let sections: [Section]
    var id: String { version }
}

enum Changelog {
    static func bundled(in bundle: Bundle = .main) -> [ChangelogRelease] {
        guard let url = bundle.url(forResource: "CHANGELOG", withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return parse(text)
    }

    static func parse(_ text: String) -> [ChangelogRelease] {
        var releases: [ChangelogRelease] = []
        var version: String?
        var sections: [ChangelogRelease.Section] = []
        var title: String?
        var items: [String] = []

        func closeSection() {
            if let title, !items.isEmpty { sections.append(.init(title: title, items: items)) }
            title = nil
            items = []
        }
        func closeRelease() {
            closeSection()
            if let version, !sections.isEmpty { releases.append(.init(version: version, sections: sections)) }
            version = nil
            sections = []
        }

        for line in text.components(separatedBy: .newlines) {
            if line.hasPrefix("## ") {
                closeRelease()
                version = line.firstMatch(of: /\d+\.\d+\.\d+/).map { String($0.output) }
            } else if line.hasPrefix("### "), version != nil {
                closeSection()
                title = String(line.dropFirst(4)).trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("- "), title != nil {
                items.append(String(line.dropFirst(2)).trimmingCharacters(in: .whitespaces))
            }
        }
        closeRelease()
        return releases
    }

    static func compare(_ lhs: String, _ rhs: String) -> Int {
        let parts = { (value: String) in value.split(separator: ".").map { Int($0) ?? 0 } }
        let (left, right) = (parts(lhs), parts(rhs))
        for index in 0..<max(left.count, right.count) {
            let difference = (index < left.count ? left[index] : 0) - (index < right.count ? right[index] : 0)
            if difference != 0 { return difference }
        }
        return 0
    }

    static func releases(_ releases: [ChangelogRelease], after lastSeen: String?, upTo current: String) -> [ChangelogRelease] {
        releases.filter { release in
            guard compare(release.version, current) <= 0 else { return false }
            guard let lastSeen else { return compare(release.version, current) == 0 }
            return compare(release.version, lastSeen) > 0
        }
    }
}
