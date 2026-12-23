enum WorkshopRecipe: String, CaseIterable, Identifiable {
    case drums, salves, oils

    var id: Self { self }

    var input: Item {
        switch self {
        case .drums, .oils: .ward
        case .salves: .cleanse
        }
    }

    var output: Item {
        switch self {
        case .drums: .drum
        case .salves: .salve
        case .oils: .fireoil
        }
    }

    var coins: Int { self == .oils ? 2 : 1 }

    func availableStock(in save: GameSave) -> Int {
        max(0, save.count(input) - (save.expedition.supply == input ? 1 : 0))
    }

    func isUnlocked(in save: GameSave) -> Bool {
        output.prerequisite.map(save.clears.contains) ?? true
    }

    func canCraft(in save: GameSave) -> Bool {
        save.pending == nil && isUnlocked(in: save) && availableStock(in: save) > 0 && save.coins >= coins
    }
}
