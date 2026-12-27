import SwiftUI
import UserNotifications

#if os(iOS)
import UIKit
#endif

struct BrewView: View {
    @EnvironmentObject private var teaStore: TeaStore
    @EnvironmentObject private var brewSessionStore: BrewSessionStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.openURL) private var openURL
    @ObservedObject var timerCoordinator: TimerCoordinator
    @Binding var selectedTab: Int
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("hidesLiveActivitiesBanner") private var hidesLiveActivitiesBanner = false
    @State private var notificationsDenied = false
    @State private var liveActivitiesOff = false
    @State private var showingPaywall = false
    @State private var showingCancelConfirmation = false

    private var gridColumns: [GridItem] {
        if dynamicTypeSize.isAccessibilitySize {
            return [GridItem(.flexible())]
        }
        return [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
    }

    private var isActiveSession: Bool {
        switch timerCoordinator.state {
        case .running, .paused, .completed:
            return true
        case .idle:
            return false
        }
    }

    /// Up to three distinct completed teas that still exist in the current library.
    private var repeatableRecentBrews: [(session: BrewSession, tea: Tea)] {
        brewSessionStore.recentDistinctCompletedSessions(
            availableTeaIDs: Set(teaStore.teas.map(\.id))
        ).compactMap { session in
            teaStore.tea(with: session.teaID).map { (session, $0) }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SteeprPalette.background
                    .ignoresSafeArea()

                Group {
                    if isActiveSession {
                        activeSessionChrome
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 24) {
                                if notificationsDenied {
                                    notificationDeniedBanner
                                } else if liveActivitiesOff && !hidesLiveActivitiesBanner {
                                    liveActivitiesOffBanner
                                }
                                idleContent
                            }
                            .padding()
                            .frame(maxWidth: 640, alignment: .leading)
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .navigationTitle(isActiveSession ? "" : "Brew")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(isActiveSession ? .hidden : .automatic, for: .navigationBar)
            #endif
            .task {
                await refreshPermissions()
            }
            .onChange(of: scenePhase) { _, phase in
                // Picks up changes made in Settings.
                guard phase == .active else { return }
                Task { await refreshPermissions() }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView(source: "brew")
            }
            .confirmationDialog(
                "Cancel timer?",
                isPresented: $showingCancelConfirmation,
                titleVisibility: .visible
            ) {
                Button("Cancel Timer", role: .destructive) {
                    cancelTimer()
                }
                Button("Keep Timer", role: .cancel) { }
            } message: {
                Text("The current brew timer will stop.")
            }
        }
    }

    // MARK: - Active session shell

    private var activeSessionChrome: some View {
        VStack(spacing: 0) {
            if notificationsDenied {
                notificationDeniedBanner
                    .padding(.horizontal)
                    .padding(.top, 8)
            }

            switch timerCoordinator.state {
            case .running, .paused:
                activeTimerContent
            case .completed:
                completedContent
            case .idle:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Idle

    private var notificationDeniedBanner: some View {
        settingsBanner(
            systemImage: "bell.slash.fill",
            title: "Notifications are off",
            message: "Enable notifications so Steepr can alert you when your tea is ready."
        )
    }

    private var liveActivitiesOffBanner: some View {
        settingsBanner(
            systemImage: "lock.iphone",
            title: "Lock Screen timer is off",
            message: "Turn on Live Activities to see your brew without unlocking.",
            onDismiss: { hidesLiveActivitiesBanner = true }
        )
    }

    private func settingsBanner(
        systemImage: String,
        title: LocalizedStringKey,
        message: LocalizedStringKey,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .foregroundStyle(SteeprPalette.inkSecondary)
                .frame(width: 24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteeprPalette.ink)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(SteeprPalette.inkSecondary)

                Button("Open Settings") {
                    #if os(iOS)
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                    #endif
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SteeprPalette.accent)
                .buttonStyle(.plain)
                .frame(minHeight: 32)
            }

            Spacer(minLength: 0)

            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(SteeprPalette.inkSecondary)
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss")
            }
        }
        .padding(14)
        .steeprCard()
    }

    private var idleContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("What are you brewing?")
                    .font(.largeTitle.bold())
                    .foregroundStyle(SteeprPalette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(teaStore.favoriteTeas.isEmpty
                     ? "Start a Quick Pick or browse the full library."
                     : "Start a favorite tea or browse the full library.")
                    .font(.subheadline)
                    .foregroundStyle(SteeprPalette.inkSecondary)

                todaySummaryLine
            }

            if !brewSessionStore.sessions.isEmpty {
                recentBrewSection
            }

            if teaStore.favoriteTeas.isEmpty {
                Text("Quick Picks")
                    .font(.title3.bold())
                    .foregroundStyle(SteeprPalette.ink)

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(teaStore.quickPickTeas) { tea in
                        Button {
                            timerCoordinator.start(tea, preferences: teaStore.preferences)
                        } label: {
                            FavoriteTeaCard(tea: tea, useCelsius: teaStore.preferences.useCelsius)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Start \(tea.name) timer")
                    }
                }

                Button {
                    selectedTab = 1
                } label: {
                    Label("Browse all teas", systemImage: "books.vertical")
                }
                .buttonStyle(SteeprButtonStyle(kind: .secondary))
            } else {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Favorites")
                            .font(.title3.bold())
                            .foregroundStyle(SteeprPalette.ink)

                        NavigationLink("Edit") {
                            ManageFavoritesView()
                        }
                        .font(.subheadline.weight(.semibold))
                        .accessibilityLabel("Edit favorites")
                    }
                } else {
                    HStack {
                        Text("Favorites")
                            .font(.title3.bold())
                            .foregroundStyle(SteeprPalette.ink)

                        Spacer()

                        NavigationLink("Edit") {
                            ManageFavoritesView()
                        }
                        .font(.subheadline.weight(.semibold))
                        .accessibilityLabel("Edit favorites")
                    }
                }

                let favorites = teaStore.favoriteTeas
                let lastBrewedDates = brewSessionStore.lastCompletedDateByTeaID

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(Array(favorites.enumerated()), id: \.element.id) { index, tea in
                        let isFirst = index == 0
                        let isLast = index == favorites.count - 1

                        Button {
                            timerCoordinator.start(tea, preferences: teaStore.preferences)
                        } label: {
                            FavoriteTeaCard(tea: tea, useCelsius: teaStore.preferences.useCelsius)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Start \(tea.name) timer")
                        .accessibilityValue(lastBrewedDates[tea.id].map {
                            "Brewed \($0.formatted(.relative(presentation: .named)))"
                        } ?? "")
                        .contextMenu {
                            Button {
                                withAnimation { teaStore.moveFavorite(tea, by: -1) }
                            } label: {
                                Label("Move Earlier", systemImage: "arrow.backward")
                            }
                            .disabled(isFirst)

                            Button {
                                withAnimation { teaStore.moveFavorite(tea, by: 1) }
                            } label: {
                                Label("Move Later", systemImage: "arrow.forward")
                            }
                            .disabled(isLast)

                            Button {
                                withAnimation { teaStore.toggleFavorite(tea) }
                            } label: {
                                Label("Remove from Favorites", systemImage: "star.slash")
                            }
                        }
                        .accessibilityAction(named: "Move earlier") {
                            if !isFirst { teaStore.moveFavorite(tea, by: -1) }
                        }
                        .accessibilityAction(named: "Move later") {
                            if !isLast { teaStore.moveFavorite(tea, by: 1) }
                        }
                    }
                }

                Button {
                    selectedTab = 1
                } label: {
                    Label("Browse all teas", systemImage: "books.vertical")
                }
                .buttonStyle(SteeprButtonStyle(kind: .secondary))
            }
        }
    }

    @ViewBuilder
    private var todaySummaryLine: some View {
        let summary = brewSessionStore.dailySummary(on: Date())
        if summary.brewCount > 0 {
            Label {
                if summary.teaCount > 1 {
                    Text("Today · ^[\(summary.brewCount) brew](inflect: true) · ^[\(summary.teaCount) tea](inflect: true)")
                } else {
                    Text("Today · ^[\(summary.brewCount) brew](inflect: true)")
                }
            } icon: {
                Image(systemName: "cup.and.saucer")
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(SteeprPalette.inkSecondary)
            .padding(.top, 2)
        }
    }

    private var recentBrewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Recent Brews")
                        .font(.title3.bold())
                        .foregroundStyle(SteeprPalette.ink)

                    NavigationLink("View All") {
                        BrewHistoryView()
                    }
                    .font(.subheadline.weight(.semibold))
                    .accessibilityLabel("View brew history")
                }
            } else {
                HStack {
                    Text("Recent Brews")
                        .font(.title3.bold())
                        .foregroundStyle(SteeprPalette.ink)

                    Spacer()

                    NavigationLink("View All") {
                        BrewHistoryView()
                    }
                    .font(.subheadline.weight(.semibold))
                    .accessibilityLabel("View brew history")
                }
            }

            if repeatableRecentBrews.isEmpty {
                Text("No completed brews yet.")
                    .font(.subheadline)
                    .foregroundStyle(SteeprPalette.inkSecondary)
            } else {
                VStack(spacing: 10) {
                    ForEach(repeatableRecentBrews, id: \.tea.id) { recentBrew in
                        RecentBrewRow(session: recentBrew.session, tea: recentBrew.tea) {
                            timerCoordinator.start(recentBrew.tea, preferences: teaStore.preferences)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Active timer (screenshot-style)

    private var activeTimerContent: some View {
        GeometryReader { geometry in
            let isCompact = geometry.size.height < 700

            VStack(spacing: 0) {
                Spacer(minLength: isCompact ? 8 : 16)

                if let tea = timerCoordinator.activeTea {
                    ActiveSessionHeader(
                        tea: tea,
                        infusionNumber: timerCoordinator.infusionNumber
                    )
                    .padding(.horizontal, 24)

                    Spacer(minLength: isCompact ? 16 : 28)

                    TimerRingView(
                        progress: timerCoordinator.progress,
                        timeText: timerCoordinator.formattedTime(),
                        totalText: formatDuration(timerCoordinator.durationSeconds),
                        statusText: timerCoordinator.state == .paused ? "Paused" : "Steeping",
                        color: tea.colorSlot.color
                    )
                    .frame(maxWidth: min(geometry.size.width - 48, isCompact ? 280 : 320))
                    .frame(maxWidth: .infinity)
                    .accessibilityAction(named: timerCoordinator.state == .running ? "Pause timer" : "Resume timer") {
                        togglePause()
                    }

                    Spacer(minLength: isCompact ? 16 : 28)

                    BrewMetaCard(
                        temperature: formatTemperature(tea.temperatureCelsius, useCelsius: teaStore.preferences.useCelsius),
                        taste: tea.tasteProfile
                    )
                    .frame(maxWidth: 420)
                    .padding(.horizontal, 20)

                    Spacer(minLength: isCompact ? 20 : 32)

                    SessionControlBar(
                        isRunning: timerCoordinator.state == .running,
                        onCancel: {
                            showingCancelConfirmation = true
                        },
                        onTogglePause: togglePause,
                        onFinishEarly: {
                            timerCoordinator.skip()
                        }
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, isCompact ? 12 : 24)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Completed

    @ViewBuilder
    private var completedContent: some View {
        if let tea = timerCoordinator.activeTea {
            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 14) {
                        TeaIconView(tea: tea, size: 72)
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(.white, SteeprPalette.accentSolid)
                                    .background(Circle().fill(SteeprPalette.background).padding(-3))
                                    .accessibilityHidden(true)
                            }

                        VStack(spacing: 4) {
                            Text("Your \(tea.name) is ready")
                                .font(.title.bold())
                                .foregroundStyle(SteeprPalette.ink)
                                .multilineTextAlignment(.center)

                            Text("Infusion \(timerCoordinator.infusionNumber) complete")
                                .font(.subheadline)
                                .foregroundStyle(SteeprPalette.inkSecondary)
                        }
                    }

                    BrewJournalPrompt(
                        sessionID: timerCoordinator.currentSessionID,
                        dismissAfterSave: false,
                        context: .completion
                    )

                    completionHint(for: tea)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 28)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                BottomActionBar {
                    Button("Done") {
                        timerCoordinator.done()
                    }
                    .buttonStyle(SteeprButtonStyle(kind: .secondary))

                    Button {
                        timerCoordinator.reSteep(preferences: teaStore.preferences)
                    } label: {
                        Label(nextInfusionTitle(for: tea), systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(SteeprButtonStyle())
                }
            }
        }
    }

    // MARK: - Helpers

    private func togglePause() {
        if timerCoordinator.state == .running {
            timerCoordinator.pause()
        } else {
            timerCoordinator.resume(preferences: teaStore.preferences)
        }
    }

    private func cancelTimer() {
        recordCancellationIfNeeded()
        timerCoordinator.cancel()
    }

    @ViewBuilder
    private func completionHint(for tea: Tea) -> some View {
        if shouldShowMilestonePrompt {
            proLink("Unlock full tea journal") {
                teaStore.markBrewMilestoneProPromptSeen()
            }
        } else if tea.supportsGuidedReSteep {
            if teaStore.preferences.proPurchased {
                Text("Next guided steep: \(formatDuration(nextInfusionSeconds(for: tea))).")
                    .font(.footnote)
                    .foregroundStyle(SteeprPalette.inkSecondary)
            } else {
                proLink("Unlock guided infusion timing")
            }
        }
    }

    private func proLink(_ title: LocalizedStringKey, onTap: @escaping () -> Void = {}) -> some View {
        Button {
            onTap()
            showingPaywall = true
        } label: {
            Label(title, systemImage: "sparkles")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(SteeprPalette.accent)
                .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
    }

    private func nextInfusionTitle(for tea: Tea) -> String {
        if teaStore.preferences.proPurchased, tea.supportsGuidedReSteep {
            return "Infusion \(timerCoordinator.infusionNumber + 1)"
        }
        return "Re-steep"
    }

    private func nextInfusionSeconds(for tea: Tea) -> Int {
        tea.steepSeconds(
            forInfusion: timerCoordinator.infusionNumber + 1,
            proPurchased: teaStore.preferences.proPurchased
        )
    }

    private var shouldShowMilestonePrompt: Bool {
        guard
            !teaStore.preferences.proPurchased,
            !teaStore.preferences.hasSeenBrewMilestoneProPrompt
        else {
            return false
        }

        let completedBrews = brewSessionStore.sessions.filter { $0.completedAt != nil }.count
        return completedBrews >= 7
    }

    private func recordCancellationIfNeeded() {
        guard
            let tea = timerCoordinator.activeTea,
            let startedAt = timerCoordinator.startedAt
        else {
            return
        }

        let elapsedSeconds = max(0, timerCoordinator.durationSeconds - timerCoordinator.secondsRemaining)
        Analytics.capture(.brewCancelled, [
            "tea": Analytics.teaLabel(tea),
            "infusion": timerCoordinator.infusionNumber,
            "elapsed_seconds": elapsedSeconds
        ])
        brewSessionStore.recordCancellation(
            sessionID: timerCoordinator.currentSessionID,
            tea: tea,
            startedAt: startedAt,
            elapsedSeconds: elapsedSeconds,
            infusionNumber: timerCoordinator.infusionNumber
        )
    }

    private func refreshPermissions() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        await MainActor.run {
            notificationsDenied = settings.authorizationStatus == .denied
            liveActivitiesOff = !LiveActivityService.isEnabled
        }
    }
}

private struct RecentBrewRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let session: BrewSession
    let tea: Tea
    let onBrewAgain: () -> Void

    private var completedAt: Date {
        session.completedAt ?? session.startedAt
    }

    var body: some View {
        Button(action: onBrewAgain) {
            HStack(spacing: 12) {
                TeaIconView(tea: tea, size: 44)

                VStack(alignment: .leading, spacing: 4) {
                    Text(tea.name)
                        .font(.headline)
                        .foregroundStyle(SteeprPalette.ink)

                    Text("\(formatDuration(tea.effectiveSteepSeconds)) · \(completedAt.formatted(.relative(presentation: .named)))")
                        .font(.footnote)
                        .foregroundStyle(SteeprPalette.inkSecondary)
                }
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)

                Spacer(minLength: 0)

                Image(systemName: "play.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(SteeprPalette.accentSolid))
            }
            .padding(14)
            .steeprCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Brew \(tea.name) again, \(formatDuration(tea.effectiveSteepSeconds))")
        .accessibilityHint("Starts a new timer using your current timing")
    }
}

/// Every card has the same lines, so the grid stays even.
private struct FavoriteTeaCard: View {
    let tea: Tea
    let useCelsius: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                TeaIconView(tea: tea, size: 48)
                Spacer(minLength: 0)
                if tea.preferredSteepSeconds != nil {
                    Image(systemName: "slider.horizontal.3")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(SteeprPalette.accent)
                        .accessibilityLabel("Your timing")
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(tea.name)
                    .font(.headline)
                    .foregroundStyle(SteeprPalette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                TeaMetaLine(tea: tea, useCelsius: useCelsius)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .steeprCard()
        .accessibilityElement(children: .combine)
    }
}
