import SwiftUI

struct TeaDetailView: View {
    @EnvironmentObject private var teaStore: TeaStore
    @Environment(\.dismiss) private var dismiss

    let tea: Tea
    @ObservedObject var timerCoordinator: TimerCoordinator
    @Binding var selectedTab: Int

    @State private var showingEdit = false
    @State private var showingFavoriteLimit = false
    @State private var showingDeleteConfirmation = false

    private var currentTea: Tea {
        teaStore.tea(with: tea.id) ?? tea
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                TeaIconView(tea: currentTea, size: 104)

                VStack(spacing: 8) {
                    Text(currentTea.name)
                        .font(.largeTitle.bold())
                        .foregroundStyle(SteeprPalette.ink)
                        .multilineTextAlignment(.center)

                    TeaMetaLine(tea: currentTea, useCelsius: teaStore.preferences.useCelsius)

                    if !currentTea.notes.isEmpty {
                        Text(currentTea.notes)
                            .font(.body)
                            .foregroundStyle(SteeprPalette.inkSecondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 420)
                    }
                }

                if let preferredSeconds = currentTea.preferredSteepSeconds {
                    personalTimingCard(preferredSeconds)
                }

                RatioCalculatorView(tea: currentTea)

                brewStepsPreview

                if !currentTea.isBuiltIn {
                    Button("Delete Tea", role: .destructive) {
                        showingDeleteConfirmation = true
                    }
                    .frame(minHeight: 44)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
        .background(SteeprPalette.background.ignoresSafeArea())
        .navigationTitle(currentTea.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: toggleFavorite) {
                    Image(systemName: currentTea.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(currentTea.isFavorite ? .yellow : SteeprPalette.accent)
                }
                .accessibilityLabel(currentTea.isFavorite ? "Remove from Favorites" : "Add to Favorites")

                Button("Edit") {
                    showingEdit = true
                }
                .accessibilityLabel("Edit Tea Profile")
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomActionBar {
                Button {
                    timerCoordinator.start(currentTea, preferences: teaStore.preferences)
                    selectedTab = 0
                } label: {
                    Label("Brew now", systemImage: "play.fill")
                }
                .buttonStyle(SteeprButtonStyle())
            }
        }
        .sheet(isPresented: $showingEdit) {
            EditTeaProfileView(
                editingTea: currentTea,
                defaultSteepSeconds: teaStore.preferences.defaultSteepSeconds
            )
        }
        .alert("Favorite limit reached", isPresented: $showingFavoriteLimit) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Keep up to six favorites for quick brewing.")
        }
        .alert("Delete \(currentTea.name)?", isPresented: $showingDeleteConfirmation) {
            Button("Delete Tea", role: .destructive) {
                teaStore.deleteTea(currentTea)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This tea profile will be permanently removed.")
        }
    }

    private func toggleFavorite() {
        if !currentTea.isFavorite && teaStore.favoriteTeas.count >= 6 {
            showingFavoriteLimit = true
            return
        }
        teaStore.toggleFavorite(currentTea)
    }

    private func personalTimingCard(_ seconds: Int) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "clock.arrow.circlepath")
                .foregroundStyle(SteeprPalette.accentSolid)

            VStack(alignment: .leading, spacing: 2) {
                Text("Your timing")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SteeprPalette.ink)
                Text(formatDuration(seconds))
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(SteeprPalette.inkSecondary)
            }

            Spacer()

            Button("Reset to recipe time") {
                teaStore.setPreferredSteepSeconds(nil, for: currentTea.id)
            }
            .font(.footnote.weight(.semibold))
        }
        .padding(14)
        .frame(maxWidth: 420)
        .steeprCard()
        .accessibilityElement(children: .contain)
    }

    private var brewStepsPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("BREW STEPS")
                .font(.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(SteeprPalette.inkSecondary)

            ForEach(Array(currentTea.brewSteps.enumerated()), id: \.element.id) { index, step in
                HStack(spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(SteeprPalette.inkSecondary)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(SteeprPalette.controlFill))

                    Image(systemName: step.symbolName)
                        .foregroundStyle(currentTea.colorSlot.color)
                        .frame(width: 22)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(SteeprPalette.ink)
                        if !step.detail.isEmpty {
                            Text(step.detail)
                                .font(.caption)
                                .foregroundStyle(SteeprPalette.inkSecondary)
                        }
                    }

                    Spacer()

                    if let seconds = step.durationSeconds, seconds > 0 {
                        Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                            .foregroundStyle(SteeprPalette.ink)
                    } else {
                        Text("—")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(SteeprPalette.inkSecondary)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .steeprCard()
            }
        }
        .frame(maxWidth: 420)
    }
}
