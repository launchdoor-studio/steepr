import SwiftUI

struct RatioCalculatorView: View {
    let tea: Tea

    @AppStorage("ratioUsesOunces") private var usesOunces = Locale.current.measurementSystem == .us
    @State private var millilitres: Double
    @State private var strength = TeaStrength.normal
    @State private var hasReportedUse = false

    private let ratio: TeaRatio

    init(tea: Tea) {
        self.tea = tea
        ratio = TeaRatio(tea: tea)
        _millilitres = State(initialValue: TeaRatio(tea: tea).millilitres)
    }

    private var leafGrams: Double {
        ratio.leafGrams(forMillilitres: millilitres, strength: strength)
    }

    private var waterText: String {
        usesOunces
            ? "\((millilitres / TeaRatio.millilitresPerOunce).formatted(.number.precision(.fractionLength(0...1)))) oz"
            : "\(Int(millilitres.rounded())) ml"
    }

    private var teaspoonText: String {
        let spoons = ratio.teaspoons(forGrams: leafGrams)
        if spoons == 0.5 { return "About half a level teaspoon" }
        let whole = Int(spoons)
        let half = spoons.truncatingRemainder(dividingBy: 1) == 0 ? "" : "½"
        return "About \(whole)\(half) level teaspoon\(spoons == 1 ? "" : "s")"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("HOW MUCH TEA")
                .font(.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(SteeprPalette.inkSecondary)

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(leafGrams.formatted(.number.precision(.fractionLength(0...1)))) g")
                        .font(.title.bold().monospacedDigit())
                        .foregroundStyle(SteeprPalette.ink)
                    Text(teaspoonText)
                        .font(.footnote)
                        .foregroundStyle(SteeprPalette.inkSecondary)
                }
                .accessibilityElement(children: .combine)

                Stepper {
                    HStack {
                        Text("Water")
                        Spacer()
                        Text(waterText)
                            .monospacedDigit()
                            .foregroundStyle(SteeprPalette.inkSecondary)
                    }
                } onIncrement: {
                    changeWater(by: 1)
                } onDecrement: {
                    changeWater(by: -1)
                }
                .accessibilityValue(waterText)

                Picker("Unit", selection: $usesOunces) {
                    Text("ml").tag(false)
                    Text("oz").tag(true)
                }
                .pickerStyle(.segmented)

                Picker("Strength", selection: $strength) {
                    ForEach(TeaStrength.allCases) { strength in
                        Text(LocalizedStringKey(strength.rawValue)).tag(strength)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(14)
            .background(SteeprPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(SteeprPalette.controlStroke.opacity(0.7), lineWidth: 1)
            }
        }
        .frame(maxWidth: 420)
        .onChange(of: millilitres) { reportUse() }
        .onChange(of: strength) { reportUse() }
    }

    /// Moves to the next round number in the unit on screen.
    private func changeWater(by direction: Double) {
        let step = usesOunces ? TeaRatio.millilitresPerOunce / 2 : 10
        let position = millilitres / step
        let tolerance = 0.001
        let next = direction > 0 ? floor(position + tolerance) + 1 : ceil(position - tolerance) - 1
        millilitres = min(2000, max(step, next * step))
    }

    private func reportUse() {
        guard !hasReportedUse else { return }
        hasReportedUse = true
        Analytics.capture(.ratioCalculatorUsed, ["tea": Analytics.teaLabel(tea)])
    }
}
