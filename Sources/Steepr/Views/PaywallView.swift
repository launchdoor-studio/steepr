import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var teaStore: TeaStore
    @EnvironmentObject private var brewSessionStore: BrewSessionStore
    @EnvironmentObject private var purchaseCoordinator: PurchaseCoordinator
    @Environment(\.dismiss) private var dismiss

    /// The screen that opened the paywall.
    let source: String

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Get more from every leaf")
                            .font(.system(.largeTitle, design: .serif).bold())
                            .foregroundStyle(SteeprPalette.ink)
                        Text("Good tea can be steeped again and again. Steepr Pro times each infusion for you.")
                            .font(.body)
                            .foregroundStyle(SteeprPalette.inkSecondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)

                    if let oolong = Tea.builtIns.first(where: { $0.name == "Oolong" }) {
                        ReSteepChart(tea: oolong)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        ProBenefitRow(
                            symbol: "book.closed",
                            title: "Full brew history",
                            detail: "Every brew and note, not just the last five."
                        )
                        ProBenefitRow(
                            symbol: "icloud",
                            title: "iCloud sync",
                            detail: "Your teas and history on all your devices."
                        )
                        ProBenefitRow(
                            symbol: "hand.tap",
                            title: "Stronger haptics",
                            detail: "A firmer tap when your tea is ready."
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(SteeprPalette.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) { purchaseBar }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Restore", action: restore)
                        .accessibilityLabel("Restore purchase")
                        .disabled(purchaseCoordinator.isLoading)
                }
            }
            .task {
                await purchaseCoordinator.loadProducts()
            }
        }
        .onAppear { Analytics.capture(.paywallViewed, ["source": source]) }
    }

    private var purchaseBar: some View {
        VStack(spacing: 10) {
            Button(action: purchase) {
                purchaseLabel
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(SteeprPalette.accentSolid, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(purchaseCoordinator.isLoading || !purchaseCoordinator.isProductAvailable)

            Text("Pay once, keep it forever. No subscription.")
                .font(.footnote)
                .foregroundStyle(SteeprPalette.inkSecondary)

            if let errorMessage = purchaseCoordinator.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(SteeprPalette.temperature)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity)
        .background(SteeprPalette.background.ignoresSafeArea())
    }

    @ViewBuilder
    private var purchaseLabel: some View {
        if purchaseCoordinator.isLoading {
            ProgressView()
                .tint(.white)
        } else if let priceText = purchaseCoordinator.priceText {
            Text("Get Steepr Pro for \(priceText)")
        } else {
            Text("Steepr Pro unavailable")
        }
    }

    private func purchase() {
        Task {
            await purchaseCoordinator.purchasePro(store: teaStore, brewSessionStore: brewSessionStore)
            dismissIfPurchased()
        }
    }

    private func restore() {
        Task {
            await purchaseCoordinator.restorePurchases(store: teaStore, brewSessionStore: brewSessionStore)
            dismissIfPurchased()
        }
    }

    private func dismissIfPurchased() {
        if teaStore.preferences.proPurchased {
            dismiss()
        }
    }
}

/// Shows how guided re-steeps lengthen each infusion, using the app's real timings.
private struct ReSteepChart: View {
    let tea: Tea

    private let infusions = 1...4
    private let tallestBar: CGFloat = 96

    private func seconds(_ infusion: Int) -> Int {
        tea.steepSeconds(forInfusion: infusion, proPurchased: true)
    }

    private func barHeight(_ infusion: Int) -> CGFloat {
        tallestBar * CGFloat(seconds(infusion)) / CGFloat(seconds(infusions.upperBound))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("\(tea.name), steeped four times")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SteeprPalette.ink)

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(infusions, id: \.self) { infusion in
                    VStack(spacing: 8) {
                        Text(String(format: "%d:%02d", seconds(infusion) / 60, seconds(infusion) % 60))
                            .font(.system(.title3, design: .serif).bold().monospacedDigit())
                            .foregroundStyle(SteeprPalette.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(tea.colorSlot.color.opacity(1.15 - Double(infusion) * 0.2))
                            .frame(height: barHeight(infusion))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(18)
        .background(SteeprPalette.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

private struct ProBenefitRow: View {
    let symbol: String
    let title: LocalizedStringKey
    let detail: LocalizedStringKey

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(SteeprPalette.accent)
                .frame(width: 30)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteeprPalette.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(SteeprPalette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
