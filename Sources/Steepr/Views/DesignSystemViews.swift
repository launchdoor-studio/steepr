import SwiftUI

// MARK: - Palette (light + dark)

enum SteeprPalette {
    /// Warm cream / deep forest charcoal — page backdrop.
    static let background = Color(light: "#F6F3EB", dark: "#121411")

    /// Elevated cards and pill surfaces.
    static let surface = Color(light: "#FFFEFA", dark: "#1C1F1A")

    /// Soft secondary surfaces (idle cards, control wells).
    static let surfaceMuted = Color(light: "#EFEBE2", dark: "#262A24")

    /// Circular progress track.
    static let ringTrack = Color(light: "#E2DDD2", dark: "#3A3F38")

    /// Primary body text.
    static let ink = Color(light: "#1A1C18", dark: "#F2F0E8")

    /// Secondary / caption text.
    static let inkSecondary = Color(light: "#6B7066", dark: "#A3A89E")

    /// Brand green for status, accents, progress.
    static let accent = Color(light: "#3F5F42", dark: "#7BA87E")

    /// Solid green for primary filled controls (pause).
    static let accentSolid = Color(light: "#2F4A32", dark: "#3F5F42")

    /// Soft control circle fill for secondary actions.
    static let controlFill = Color(light: "#EFEBE2", dark: "#2A2F29")

    /// Soft control stroke.
    static let controlStroke = Color(light: "#E0DBD0", dark: "#3E443C")

    /// Temperature icon accent.
    static let temperature = Color(light: "#D4783A", dark: "#E8914F")

    /// Hairline dividers.
    static let divider = Color(light: "#D9D4C8", dark: "#343930")
}

// MARK: - Cards and buttons

extension View {
    /// The one card look used across the app.
    func steeprCard() -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return background(SteeprPalette.surface, in: shape)
            .overlay { shape.stroke(SteeprPalette.controlStroke.opacity(0.7), lineWidth: 1) }
    }
}

/// Full-width, single-line button. Every large action shares this height.
struct SteeprButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
    }

    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(kind == .primary ? Color(light: "#F6F3EB", dark: "#F2F0E8") : SteeprPalette.ink)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(kind == .primary ? SteeprPalette.accentSolid : SteeprPalette.surfaceMuted, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Keeps a screen's main actions in reach, above the scrolling content.
struct BottomActionBar<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 12) { content }
            .frame(maxWidth: 420)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(SteeprPalette.background)
    }
}

// MARK: - Tea icon

struct TeaIconView: View {
    let tea: Tea
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            Circle()
                .fill(tea.colorSlot.color.opacity(0.16))
            Image(systemName: tea.symbolName)
                .font(.system(size: size * 0.42, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(tea.colorSlot.color)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Timer ring

struct TimerRingView: View {
    let progress: Double
    let timeText: String
    let totalText: String
    let statusText: String
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let lineWidth: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)

            ZStack {
                Circle()
                    .stroke(SteeprPalette.ringTrack, lineWidth: lineWidth)

                Circle()
                    .trim(from: 0, to: max(0, min(1, progress)))
                    .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(reduceMotion ? nil : .linear(duration: 1), value: progress)

                VStack(spacing: 4) {
                    Text(statusText)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(color)

                    Text(timeText)
                        .font(.system(size: side * 0.27, weight: .bold, design: .serif).monospacedDigit())
                        .foregroundStyle(SteeprPalette.ink)
                        .minimumScaleFactor(0.5)

                    Text("of \(totalText)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(SteeprPalette.inkSecondary)
                }
                .lineLimit(1)
                .padding(.horizontal, 32)
            }
            .padding(lineWidth / 2)
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(statusText), \(timeText) remaining")
    }
}

// MARK: - Session details

/// Water temperature and taste side by side in one card, so neither can outgrow the other.
struct BrewMetaCard: View {
    let temperature: String
    let taste: String

    var body: some View {
        HStack(spacing: 0) {
            column(title: temperature, subtitle: "Water temp")
            Rectangle()
                .fill(SteeprPalette.divider)
                .frame(width: 1, height: 32)
            column(title: taste, subtitle: "Taste")
        }
        .padding(.vertical, 14)
        .steeprCard()
    }

    private func column(title: String, subtitle: LocalizedStringKey) -> some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.headline)
                .foregroundStyle(SteeprPalette.ink)
                .minimumScaleFactor(0.6)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(SteeprPalette.inkSecondary)
        }
        .lineLimit(1)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Session control buttons

struct SessionControlButton: View {
    enum Style {
        case secondary
        case primary
    }

    let systemImage: String
    let label: String
    var style: Style = .secondary
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(fillColor)
                        .frame(width: diameter, height: diameter)
                        .overlay {
                            if style == .secondary {
                                Circle()
                                    .stroke(SteeprPalette.controlStroke, lineWidth: 1)
                            }
                        }

                    Image(systemName: systemImage)
                        .font(.system(size: iconSize, weight: .semibold))
                        .foregroundStyle(iconColor)
                }
                // Same height for both sizes, so circles share a center and labels a baseline.
                .frame(height: 72)

                Text(label)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(SteeprPalette.inkSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: 96)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
        .accessibilityLabel(label)
    }

    private var diameter: CGFloat {
        style == .primary ? 72 : 56
    }

    private var iconSize: CGFloat {
        style == .primary ? 24 : 18
    }

    private var fillColor: Color {
        switch style {
        case .primary: return SteeprPalette.accentSolid
        case .secondary: return SteeprPalette.controlFill
        }
    }

    private var iconColor: Color {
        switch style {
        case .primary: return Color(light: "#F6F3EB", dark: "#F2F0E8")
        case .secondary: return SteeprPalette.ink
        }
    }
}

struct SessionControlBar: View {
    let isRunning: Bool
    let onCancel: () -> Void
    let onTogglePause: () -> Void
    let onFinishEarly: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            SessionControlButton(
                systemImage: "xmark",
                label: "Cancel",
                style: .secondary,
                action: onCancel
            )

            SessionControlButton(
                systemImage: isRunning ? "pause.fill" : "play.fill",
                label: isRunning ? "Pause" : "Resume",
                style: .primary,
                action: onTogglePause
            )

            SessionControlButton(
                systemImage: "checkmark",
                label: "Finish Early",
                style: .secondary,
                action: onFinishEarly
            )
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Active session header

struct ActiveSessionHeader: View {
    let tea: Tea
    let infusionNumber: Int

    var body: some View {
        VStack(spacing: 12) {
            TeaIconView(tea: tea, size: 56)

            VStack(spacing: 4) {
                Text(tea.name)
                    .font(.title.bold())
                    .foregroundStyle(SteeprPalette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text("Infusion \(infusionNumber)")
                    .font(.subheadline)
                    .foregroundStyle(SteeprPalette.inkSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Shared helpers

/// Icon and text at a fixed distance. `Label` spreads them apart inside lists.
struct IconText: View {
    let text: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: systemImage)
                .accessibilityHidden(true)
            Text(text)
                .monospacedDigit()
        }
        .lineLimit(1)
    }
}

struct TeaMetaLine: View {
    let tea: Tea
    let useCelsius: Bool
    /// Gives the time a fixed width, so temperatures line up down a list.
    var alignsColumns = false

    @ScaledMetric(relativeTo: .footnote) private var timeColumnWidth: CGFloat = 78

    var body: some View {
        HStack(spacing: alignsColumns ? 8 : 12) {
            IconText(text: formatDuration(tea.effectiveSteepSeconds), systemImage: "clock")
                .frame(minWidth: alignsColumns ? timeColumnWidth : nil, alignment: .leading)
            IconText(
                text: formatTemperature(tea.temperatureCelsius, useCelsius: useCelsius),
                systemImage: "thermometer.medium"
            )
        }
        .font(.footnote.weight(.medium))
        .foregroundStyle(SteeprPalette.inkSecondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(formatDuration(tea.effectiveSteepSeconds)), \(formatTemperature(tea.temperatureCelsius, useCelsius: useCelsius))")
    }
}

func formatDuration(_ seconds: Int) -> String {
    let minutes = seconds / 60
    let remainingSeconds = seconds % 60
    if minutes == 0 {
        return "\(remainingSeconds)s"
    }
    if remainingSeconds == 0 {
        return "\(minutes)m"
    }
    return "\(minutes)m \(remainingSeconds)s"
}

func formatTemperature(_ celsius: Int, useCelsius: Bool) -> String {
    if useCelsius {
        return "\(celsius)°C"
    }
    let fahrenheit = Int((Double(celsius) * 9 / 5 + 32).rounded())
    return "\(fahrenheit)°F"
}
