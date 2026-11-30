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
        let handle = UnsafeMutableRawPointer(bitPattern: -2)
        for name in ["SLSIsScreenWatcherPresent", "CGSIsScreenWatcherPresent"] {
            if let symbol = dlsym(handle, name) {
                return unsafeBitCast(symbol, to: ScreenWatcherFunction.self)
            }
        }
        return nil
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
