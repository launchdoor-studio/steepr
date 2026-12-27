import SwiftUI

/// Asks once whether anonymous usage data may be shared. Both answers carry equal weight.
struct AnalyticsConsentView: View {
    let onAnswer: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 0)

            VStack(spacing: 12) {
                Text("Help improve Steepr?")
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                Text("Share anonymous usage, like which built-in teas you brew and which features you use. It shows us what to fix next.")
                    .multilineTextAlignment(.center)
                Text("Your own tea names, notes and ratings are never sent. You can change this in Settings.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            VStack(spacing: 12) {
                answerButton("Share anonymous usage", consent: .allowed)
                answerButton("Don’t share", consent: .declined)
            }
        }
        .padding(24)
        .frame(maxWidth: 460)
        .frame(maxWidth: .infinity)
    }

    private func answerButton(_ title: LocalizedStringKey, consent: Analytics.Consent) -> some View {
        Button {
            Analytics.setConsent(consent)
            onAnswer()
        } label: {
            Text(title).frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }
}
