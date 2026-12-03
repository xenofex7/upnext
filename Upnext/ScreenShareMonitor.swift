import AppKit
import CoreGraphics
import Observation

@MainActor
@Observable
final class ScreenShareMonitor {
    private(set) var isSharing = false
    @ObservationIgnored var onHideMeetings: (() -> Void)?

    @ObservationIgnored private let settings: AppSettings
    @ObservationIgnored private var timer: Timer?

    init(settings: AppSettings) {
        self.settings = settings
    }

    var hidesMeetings: Bool {
        settings.hideWhileScreenSharing && isSharing
    }

    static var isCaptureDetectionAvailable: Bool {
        screenWatcherPresent != nil
    }

    static var hideMeetingsNote: LocalizedStringResource {
        isCaptureDetectionAvailable
            ? "While your screen is shared, recorded or mirrored, the menu bar shows only \"upnext\" and full-screen reminders are skipped."
            : limitedDetectionNote
    }

    private static var limitedDetectionNote: LocalizedStringResource {
        #if APP_STORE
        "The App Store version cannot detect screen recordings. Only screen mirroring and macOS Screen Sharing are detected."
        #else
        "Screen capture detection is not available on this macOS version. Only screen mirroring and macOS Screen Sharing are detected."
        #endif
    }

    func start() {
        guard timer == nil else { return }
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    func refresh() {
        let sharing = Self.detectSharing()
        guard sharing != isSharing else { return }
        isSharing = sharing
        if hidesMeetings { onHideMeetings?() }
    }

    static func detectSharing() -> Bool {
        isScreenCaptured || isSessionShared || isDisplayMirrored
    }

    private typealias ScreenWatcherFunction = @convention(c) () -> Bool

    private static let screenWatcherPresent: ScreenWatcherFunction? = {
        #if APP_STORE
        return nil
        #else
        let handle = UnsafeMutableRawPointer(bitPattern: -2)
        for name in ["SLSIsScreenWatcherPresent", "CGSIsScreenWatcherPresent"] {
            if let symbol = dlsym(handle, name) {
                return unsafeBitCast(symbol, to: ScreenWatcherFunction.self)
            }
        }
        return nil
        #endif
    }()

    private static var isScreenCaptured: Bool {
        screenWatcherPresent?() ?? false
    }

    private static var isSessionShared: Bool {
        guard let session = CGSessionCopyCurrentDictionary() as? [String: Any] else { return false }
        return session["CGSSessionScreenIsShared"] as? Bool ?? false
    }

    private static var isDisplayMirrored: Bool {
        var count: UInt32 = 0
        guard CGGetActiveDisplayList(0, nil, &count) == .success, count > 0 else { return false }
        var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
        guard CGGetActiveDisplayList(count, &displays, &count) == .success else { return false }
        return displays.contains { CGDisplayIsInMirrorSet($0) != 0 }
    }
}
