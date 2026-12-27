import SwiftUI

struct BrewJournalPrompt: View {
    @EnvironmentObject private var brewSessionStore: BrewSessionStore
    @EnvironmentObject private var teaStore: TeaStore
    @Environment(\.dismiss) private var dismiss

    let sessionID: UUID
    var dismissAfterSave = true
    var initialOutcome: BrewOutcome? = nil
    var context: BrewJournalContext = .history

    @State private var rating: Int?
    @State private var note = ""
    @State private var outcome: BrewOutcome?
    @State private var loadedSessionID: UUID?
    @State private var saved = false
    @State private var useSuggestedTiming = true

    private var session: BrewSession? {
        brewSessionStore.session(with: sessionID)
    }

    private var hasJournalEntry: Bool {
        rating != nil || outcome != nil || !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var suggestedTiming: Int? {
        context.suggestedTiming(
            for: session,
            outcome: outcome,
            teaExists: session.map { teaStore.tea(with: $0.teaID) != nil } ?? false
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("How was it?")
                    .font(.headline)
                    .foregroundStyle(SteeprPalette.ink)
                Spacer()
                if saved {
                    Text("Saved")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(SteeprPalette.accent)
                }
            }

            HStack(spacing: 0) {
                ForEach(1...5, id: \.self) { value in
                    Button {
                        rating = value
                        saved = false
                    } label: {
                        Image(systemName: (rating ?? 0) >= value ? "star.fill" : "star")
                            .font(.title2)
                            .foregroundStyle((rating ?? 0) >= value ? .yellow : SteeprPalette.inkSecondary)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(value) star\(value == 1 ? "" : "s")")
                }
            }

            HStack(spacing: 8) {
                ForEach(BrewOutcome.allCases) { value in
                    outcomeButton(value)
                }
            }

            if let suggestedTiming {
                Toggle(isOn: $useSuggestedTiming) {
                    Label(
                        "Use \(formatDuration(suggestedTiming)) next time",
                        systemImage: "clock.arrow.circlepath"
                    )
                    .font(.footnote.weight(.medium))
                }
                .tint(SteeprPalette.accentSolid)
                .accessibilityHint("Saves this as your personal timing for this tea")
            }

            TextField("Add a tasting note", text: $note, axis: .vertical)
                .lineLimit(2...4)
                .textFieldStyle(.plain)
                .padding(12)
                .background(SteeprPalette.surfaceMuted, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .onChange(of: note) { _, newNote in
                    if newNote != session?.note ?? "" { saved = false }
                }

            if hasJournalEntry && !saved {
                Button("Save notes", action: save)
                    .buttonStyle(SteeprButtonStyle())
            }
        }
        .padding(16)
        .frame(maxWidth: 420, alignment: .leading)
        .steeprCard()
        .onAppear(perform: loadSessionIfNeeded)
        .onChange(of: sessionID) { _, _ in
            loadedSessionID = nil
            loadSessionIfNeeded()
        }
    }

    private func save() {
        brewSessionStore.updateJournal(sessionID: sessionID, rating: rating, note: note, outcome: outcome)
        if let suggestedTiming, useSuggestedTiming, let teaID = session?.teaID {
            teaStore.setPreferredSteepSeconds(suggestedTiming, for: teaID)
        }
        saved = true
        if dismissAfterSave {
            dismiss()
        }
    }

    private func loadSessionIfNeeded() {
        guard loadedSessionID != sessionID else { return }
        loadedSessionID = sessionID
        rating = session?.rating
        note = session?.note ?? ""
        outcome = session?.outcome ?? initialOutcome
        useSuggestedTiming = true
        saved = session?.rating != nil || session?.outcome != nil || !(session?.note ?? "").isEmpty
    }

    private func outcomeButton(_ value: BrewOutcome) -> some View {
        let isSelected = value == outcome
        return Button {
            outcome = value
            useSuggestedTiming = true
            saved = false
        } label: {
            Text(value.label)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isSelected ? Color.white : SteeprPalette.ink)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isSelected ? SteeprPalette.accentSolid : SteeprPalette.surfaceMuted, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
