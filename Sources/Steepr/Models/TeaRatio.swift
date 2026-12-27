import Foundation

/// How much leaf to use for an amount of water. Matches the recipes on the website.
struct TeaRatio: Equatable {
    static let millilitresPerOunce = 29.5735

    var grams: Double
    var millilitres: Double
    /// Rough weight of a level teaspoon. Rolled leaves are dense, large or fluffy ones are mostly air.
    var gramsPerTeaspoon: Double

    init(tea: Tea) {
        let name = Tea.builtIns.first { $0.id == tea.id }?.name ?? ""
        let recipe = Self.recipes[name] ?? (tea.colorSlot == .matcha ? (2, 70) : (2.5, 240))
        grams = recipe.grams
        millilitres = recipe.millilitres
        gramsPerTeaspoon = Self.teaspoonWeights[name] ?? (tea.colorSlot == .matcha ? 2 : 2.3)
    }

    func leafGrams(forMillilitres water: Double, strength: TeaStrength) -> Double {
        water / millilitres * grams * strength.multiplier
    }

    /// Level teaspoons to the nearest half, never less than half.
    func teaspoons(forGrams leaf: Double) -> Double {
        max(0.5, (leaf / gramsPerTeaspoon * 2).rounded() / 2)
    }

    private static let recipes: [String: (grams: Double, millilitres: Double)] = [
        "Matcha": (2, 70), "Koicha": (4, 30), "Gyokuro": (5, 150),
        "Hojicha": (5, 240), "Bancha": (4, 240)
    ]

    private static let teaspoonWeights: [String: Double] = [
        "Gunpowder": 3, "Oolong": 3, "Tieguanyin": 3, "Milk Oolong": 3, "Dong Ding": 3,
        "Ali Shan": 3, "GABA Oolong": 3, "Matcha": 2, "Koicha": 2, "Hojicha": 0.85,
        "Bancha": 1.2, "White": 0.9, "Silver Needle": 0.9, "White Peony": 0.9,
        "Shou Mei": 0.9, "Moonlight White": 0.9, "Chamomile": 0.45, "Peppermint": 0.7,
        "Lemon Verbena": 0.5, "Lemongrass": 1, "Tulsi": 0.8, "Rose": 0.6
    ]
}

enum TeaStrength: String, CaseIterable, Identifiable {
    case light = "Light"
    case normal = "Normal"
    case strong = "Strong"

    var id: String { rawValue }

    var multiplier: Double {
        switch self {
        case .light: return 0.8
        case .normal: return 1
        case .strong: return 1.2
        }
    }
}
