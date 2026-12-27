import XCTest
@testable import Steepr

/// Lock Screen buttons may be the first thing to run after the app was closed,
/// so each test acts on a fresh coordinator that only has the saved timer to go by.
@MainActor
final class BrewControlTests: XCTestCase {
    private let tea = Tea.builtIns[0]

    override func setUp() async throws {
        TimerCoordinator.notificationsEnabled = false
        AppGroup.userDefaults.removeObject(forKey: ActiveTimerSnapshot.storageKey)
        AppGroup.userDefaults.removeObject(forKey: UserPreferencesSnapshot.storageKey)
    }

    override func tearDown() async throws {
        AppGroup.userDefaults.removeObject(forKey: ActiveTimerSnapshot.storageKey)
        TimerCoordinator.notificationsEnabled = true
    }

    func testPauseThenResumeAfterRelaunchKeepsTheBrew() async {
        let original = TimerCoordinator()
        original.start(tea, preferences: .defaults)

        let paused = TimerCoordinator()
        await BrewControl.pause.perform(on: paused, sessionStore: nil)
        XCTAssertEqual(paused.state, .paused)
        XCTAssertEqual(paused.currentSessionID, original.currentSessionID)
        XCTAssertEqual(paused.secondsRemaining, paused.durationSeconds, accuracy: 2)

        let resumed = TimerCoordinator()
        await BrewControl.resume.perform(on: resumed, sessionStore: nil)
        XCTAssertEqual(resumed.state, .running)
        XCTAssertEqual(resumed.currentSessionID, original.currentSessionID)
        XCTAssertEqual(resumed.secondsRemaining, paused.secondsRemaining, accuracy: 1)
    }

    func testPauseNeverShowsMoreTimeThanTheClockDid() async throws {
        let running = TimerCoordinator()
        running.start(tea, preferences: .defaults)
        try await Task.sleep(for: .milliseconds(300))
        let endDate = try XCTUnwrap(savedTimer().endDate)

        let paused = TimerCoordinator()
        await BrewControl.pause.perform(on: paused, sessionStore: nil)

        let left = endDate.timeIntervalSinceNow
        XCTAssertLessThanOrEqual(Double(paused.secondsRemaining), left)
        XCTAssertGreaterThan(Double(paused.secondsRemaining), left - 1.1)
        XCTAssertEqual(try savedTimer().pausedRemainingSeconds, paused.secondsRemaining)
    }

    private func savedTimer() throws -> ActiveTimerSnapshot {
        let data = try XCTUnwrap(AppGroup.userDefaults.data(forKey: ActiveTimerSnapshot.storageKey))
        return try JSONDecoder().decode(ActiveTimerSnapshot.self, from: data)
    }

    func testCancelAfterRelaunchClearsTheBrewAndRecordsItOnce() async {
        let store = BrewSessionStore(modelContainer: SteeprModelContainer.make(inMemory: true))
        TimerCoordinator().start(tea, preferences: .defaults)

        await BrewControl.cancel.perform(on: TimerCoordinator(), sessionStore: store)
        await BrewControl.cancel.perform(on: TimerCoordinator(), sessionStore: store)

        XCTAssertEqual(store.sessions.count, 1)
        XCTAssertNotNil(store.sessions.first?.cancelledAt)
        XCTAssertNil(AppGroup.userDefaults.data(forKey: ActiveTimerSnapshot.storageKey))
    }

    func testControlsDoNothingWithoutABrew() async {
        for control in [BrewControl.pause, .resume, .cancel] {
            let coordinator = TimerCoordinator()
            await control.perform(on: coordinator, sessionStore: nil)
            XCTAssertEqual(coordinator.state, .idle)
        }
    }
}
