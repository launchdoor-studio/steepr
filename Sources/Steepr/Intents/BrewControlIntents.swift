import AppIntents

/// The buttons on the Lock Screen, in the Dynamic Island and on the Home Screen widget.
enum BrewControl {
    case pause
    case resume
    case cancel

    /// The store the app has open, so a cancelled brew lands in the same history.
    @MainActor static var sessionStore: BrewSessionStore?

    @MainActor
    func perform() async {
        await perform(on: .shared, sessionStore: Self.sessionStore)
    }

    @MainActor
    func perform(on coordinator: TimerCoordinator, sessionStore: BrewSessionStore?) async {
        // The system may have just launched the app for this tap, so start from the saved timer.
        let preferences = TimerCoordinator.loadSharedPreferences()
        coordinator.reloadFromSharedTimer(preferences: preferences)

        switch self {
        case .pause:
            coordinator.pause(fromWidget: true)
        case .resume:
            coordinator.resume(preferences: preferences)
        case .cancel:
            guard coordinator.state == .running || coordinator.state == .paused else { break }
            sessionStore?.recordCancellation(of: coordinator)
            coordinator.cancel()
        }

        // The app can be suspended as soon as this returns.
        await LiveActivityService.waitForUpdates()
    }
}

#if os(iOS)
// The widget extension declares intents with these same names for its buttons.
// Because they are Live Activity intents, the system runs these versions, inside the app.

/// Behind a toggle rather than a button: iOS can take over a second to run an intent,
/// but it flips a toggle on screen the moment it is tapped.
struct SetBrewPausedIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Pause or Resume Brew"
    static let isDiscoverable = false

    @Parameter(title: "Paused")
    var paused: Bool

    init() {}

    init(paused: Bool) {
        self.paused = paused
    }

    func perform() async throws -> some IntentResult {
        await (paused ? BrewControl.pause : .resume).perform()
        return .result()
    }
}

struct CancelBrewTimerIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Cancel Brew"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        await BrewControl.cancel.perform()
        return .result()
    }
}
#endif
