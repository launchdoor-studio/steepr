import Foundation

#if canImport(ActivityKit) && os(iOS)
import ActivityKit

enum LiveActivityService {
    /// False when Live Activities are turned off for Steepr in Settings.
    static var isEnabled: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    /// Updates run one at a time, so an older one can never land after a newer one.
    private static var lastUpdate: Task<Void, Never>?

    private static func enqueue(_ update: @escaping () async -> Void) {
        let previous = lastUpdate
        lastUpdate = Task {
            await previous?.value
            await update()
        }
    }

    static func waitForUpdates() async {
        await lastUpdate?.value
    }

    static func start(snapshot: ActiveTimerSnapshot) {
        guard isEnabled else { return }

        enqueue {
            await endAll(except: snapshot.sessionID)

            let attributes = SteeprLiveActivityAttributes(
                sessionID: snapshot.sessionID,
                teaName: snapshot.tea.name,
                symbolName: snapshot.tea.symbolName,
                durationSeconds: snapshot.durationSeconds,
                colorSlot: snapshot.tea.colorSlot.rawValue
            )
            let content = ActivityContent(
                state: contentState(from: snapshot),
                staleDate: snapshot.endDate
            )

            _ = try? Activity.request(attributes: attributes, content: content)
        }
    }

    static func update(snapshot: ActiveTimerSnapshot) {
        enqueue {
            for activity in Activity<SteeprLiveActivityAttributes>.activities
                where activity.attributes.sessionID == snapshot.sessionID
            {
                let content = ActivityContent(
                    state: contentState(from: snapshot),
                    staleDate: snapshot.endDate
                )
                await activity.update(content)
            }
        }
    }

    static func end(sessionID: UUID? = nil) {
        enqueue {
            for activity in Activity<SteeprLiveActivityAttributes>.activities
                where sessionID == nil || activity.attributes.sessionID == sessionID
            {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    private static func endAll(except sessionID: UUID) async {
        for activity in Activity<SteeprLiveActivityAttributes>.activities
            where activity.attributes.sessionID != sessionID
        {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private static func contentState(from snapshot: ActiveTimerSnapshot) -> SteeprLiveActivityAttributes.ContentState {
        let remaining = snapshot.currentSecondsRemaining
        let progress: Double
        if snapshot.durationSeconds > 0 {
            progress = min(1, max(0, 1 - (Double(remaining) / Double(snapshot.durationSeconds))))
        } else {
            progress = 0
        }

        return SteeprLiveActivityAttributes.ContentState(
            state: snapshot.state.rawValue,
            endDate: snapshot.endDate,
            secondsRemaining: remaining,
            progress: progress
        )
    }
}
#else
enum LiveActivityService {
    static let isEnabled = true
    static func waitForUpdates() async {}
    static func start(snapshot: ActiveTimerSnapshot) {}
    static func update(snapshot: ActiveTimerSnapshot) {}
    static func end(sessionID: UUID? = nil) {}
}
#endif
