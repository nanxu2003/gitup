import Foundation

struct FormationPreset: Codable, Identifiable {
    let id: Int
    var name: String
    var slots: [HeroID?] = Array(repeating: nil, count: 6)
}

struct Expedition: Codable {
    let chapter: ChapterID
    var step = 0
    var branch: Branch?
    var chosen: StageID?
    var shop: [HeroID?] = []
    var lockShop = false
    var order: WarOrder? = .defend
    var supply: Item?
    var acceptedMandate: StageID?

    var available: [StageID] {
        let route = CampaignBook.route(chapter)
        switch step {
        case 0: return [route[0]]
        case 1: return [route[1], route[2]]
        case 2...4: return [route[step + 1]]
        default: return []
        }
    }
    var complete: Bool { step == 5 }
    var population: Int {
        let count = step < 2 ? 3 : step < 4 ? 4 : 5
        return chapter == .river ? count : count + 1
    }
}

struct BattleSession: Codable, Identifiable {
    let id: UUID
    let stage: StageID
    let chapter: ChapterID
    let report: BattleReport
    var acceptedMandate: Bool? = nil
    var suppressedThreat: Threat? = nil
}

struct Settlement: Codable {
    let battle: BattleSession
    let coins: Int
    let item: Item?
    let newHeroes: [HeroID]
    var mandateAward: Int? = nil
    var commissionAdvance: CommissionAdvance? = nil

    var success: Bool { battle.report.objectiveMet }
    var won: Bool { battle.report.won }
}

struct GameSave: Codable {
    static let startingCoins = 1000
    var coins = GameSave.startingCoins
    var unlocked: Set<HeroID> = [.liubei, .zhangfei, .xiahoudun, .sunshangxiang, .lusu, .diaochan]
    var units: [Unit] = []
    var lineup: [UUID?] = Array(repeating: nil, count: 6)
    var inventory: [Item: Int] = [.ward: 1]
    var flag: Item?
    var claimed: Set<Achievement> = []
    var equippedTitle: Achievement?
    var clears: Set<StageID> = []
    var riverBranches: Set<Branch> = []
    var passBranches: Set<Branch> = []
    var mountainBranches: Set<Branch> = []
    var forestBranches: Set<Branch> = []
    var plainsBranches: Set<Branch> = []
    var extraChapterBranches: [ChapterID: Set<Branch>] = [:]
    var completedMandates: Set<StageID> = []
    var flawlessClears: Set<StageID> = []
    var bestTurns: [StageID: Int] = [:]
    var suppliesTriggered = 0
    var shopPurchases = 0
    var commissions = CommissionLedger()
    var totalBattlesWon = 0
    var victoriousFactions: Set<Faction> = []
    var upgraded = false
    var presets = [
        FormationPreset(id: 0, name: "常备一阵"),
        FormationPreset(id: 1, name: "常备二阵"),
        FormationPreset(id: 2, name: "常备三阵")
    ]
    var expedition = Expedition(chapter: .river)
    var pending: BattleSession?
    var last: Settlement?
    var seenGuide = false
    var seenPrologue = false
    var totalSummons = 0
    var pityCounter = 0

    enum CodingKeys: String, CodingKey {
        case coins, unlocked, units, lineup, inventory, flag, claimed, equippedTitle
        case clears, riverBranches, passBranches, mountainBranches, forestBranches, plainsBranches, extraChapterBranches, completedMandates, flawlessClears, bestTurns
        case suppliesTriggered, shopPurchases, totalBattlesWon, commissions
        case victoriousFactions, upgraded, presets, expedition, pending, last, seenGuide, seenPrologue
        case totalSummons, pityCounter
    }

    init() {
        prepareExpedition(.river)
    }

    mutating func prepareExpedition(_ chapter: ChapterID) {
        expedition = Expedition(chapter: chapter)
        let opening: [HeroID?] = chapter == .river
            ? [nil, .zhangfei, nil, .liubei, .sunshangxiang, nil]
            : [.guanyu, .zhangfei, nil, .liubei, .sunshangxiang, nil]
        let formation = opening.map { hero in hero.map { Unit($0) } }
        units = formation.compactMap { $0 }
        lineup = formation.map { $0?.id }
        if chapter == .mountain { expedition.order = .rally }
        last = nil
        rollShop()
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        coins = try c.decodeIfPresent(Int.self, forKey: .coins) ?? GameSave.startingCoins
        unlocked = try c.decodeIfPresent(Set<HeroID>.self, forKey: .unlocked) ?? [.liubei, .zhangfei, .xiahoudun, .sunshangxiang, .lusu, .diaochan]
        units = try c.decodeIfPresent([Unit].self, forKey: .units) ?? []
        lineup = try c.decodeIfPresent([UUID?].self, forKey: .lineup) ?? Array(repeating: nil, count: 6)
        inventory = try c.decodeIfPresent([Item: Int].self, forKey: .inventory) ?? [.ward: 1]
        flag = try c.decodeIfPresent(Item.self, forKey: .flag)
        claimed = try c.decodeIfPresent(Set<Achievement>.self, forKey: .claimed) ?? []
        equippedTitle = try c.decodeIfPresent(Achievement.self, forKey: .equippedTitle)
        clears = try c.decodeIfPresent(Set<StageID>.self, forKey: .clears) ?? []
        riverBranches = try c.decodeIfPresent(Set<Branch>.self, forKey: .riverBranches) ?? []
        passBranches = try c.decodeIfPresent(Set<Branch>.self, forKey: .passBranches) ?? []
        mountainBranches = try c.decodeIfPresent(Set<Branch>.self, forKey: .mountainBranches) ?? []
        forestBranches = try c.decodeIfPresent(Set<Branch>.self, forKey: .forestBranches) ?? []
        plainsBranches = try c.decodeIfPresent(Set<Branch>.self, forKey: .plainsBranches) ?? []
        extraChapterBranches = try c.decodeIfPresent([ChapterID: Set<Branch>].self, forKey: .extraChapterBranches) ?? [:]
        completedMandates = try c.decodeIfPresent(Set<StageID>.self, forKey: .completedMandates) ?? []
        flawlessClears = try c.decodeIfPresent(Set<StageID>.self, forKey: .flawlessClears) ?? []
        bestTurns = try c.decodeIfPresent([StageID: Int].self, forKey: .bestTurns) ?? [:]
        suppliesTriggered = try c.decodeIfPresent(Int.self, forKey: .suppliesTriggered) ?? 0
        shopPurchases = try c.decodeIfPresent(Int.self, forKey: .shopPurchases) ?? 0
        commissions = try c.decodeIfPresent(CommissionLedger.self, forKey: .commissions) ?? CommissionLedger()
        totalBattlesWon = try c.decodeIfPresent(Int.self, forKey: .totalBattlesWon) ?? 0
        victoriousFactions = try c.decodeIfPresent(Set<Faction>.self, forKey: .victoriousFactions) ?? []
        upgraded = try c.decodeIfPresent(Bool.self, forKey: .upgraded) ?? false
        presets = try c.decodeIfPresent([FormationPreset].self, forKey: .presets) ?? [
            FormationPreset(id: 0, name: "常备一阵"),
            FormationPreset(id: 1, name: "常备二阵"),
            FormationPreset(id: 2, name: "常备三阵")
        ]
        expedition = try c.decodeIfPresent(Expedition.self, forKey: .expedition) ?? Expedition(chapter: .river)
        pending = try c.decodeIfPresent(BattleSession.self, forKey: .pending)
        last = try c.decodeIfPresent(Settlement.self, forKey: .last)
        seenGuide = try c.decodeIfPresent(Bool.self, forKey: .seenGuide) ?? false
        seenPrologue = try c.decodeIfPresent(Bool.self, forKey: .seenPrologue) ?? false
        totalSummons = try c.decodeIfPresent(Int.self, forKey: .totalSummons) ?? 0
        pityCounter = try c.decodeIfPresent(Int.self, forKey: .pityCounter) ?? 0
    }

    var equipped: [Unit?] { lineup.map { id in units.first { $0.id == id } } }

    var teamPower: Int {
        equipped.compactMap { $0 }.reduce(0) { total, unit in
            let mult = unit.star == 2 ? 1.58 : 1.0
            let info = unit.hero.info
            return total + Int(Double(info.hp) * mult * 0.45 + Double(info.attack) * mult * 3.2 + Double(info.speed))
        }
    }

    mutating func rollShop() {
        let heroes = HeroID.allCases.filter(unlocked.contains)
        expedition.shop = (0..<4).map { _ in heroes.randomElement() }
    }

    func count(_ item: Item) -> Int { inventory[item, default: 0] }

    func progress(_ achievement: Achievement) -> Int {
        switch achievement {
        case .victory: clears.contains(.ferry) ? 1 : 0
        case .upgrade: upgraded ? 1 : 0
        case .factions: victoriousFactions.count
        case .river: clears.contains(.riverBoss) ? 1 : 0
        case .pass: clears.contains(.passBoss) ? 1 : 0
        case .routes: riverBranches.count
        case .drills: CampaignBook.drills.filter(clears.contains).count
        case .flawless: flawlessClears.isEmpty ? 0 : 1
        case .tactician: min(1, suppliesTriggered)
        case .merchant: shopPurchases
        case .passRoutes: passBranches.count
        case .collector: unlocked.count
        case .mountain: clears.contains(.mountainBoss) ? 1 : 0
        case .mandates: completedMandates.count
        case .mountainRoutes: mountainBranches.count
        case .forest: clears.contains(.forestBoss) ? 1 : 0
        case .forestRoutes: forestBranches.count
        case .plains: clears.contains(.plainsBoss) ? 1 : 0
        case .plainsRoutes: plainsBranches.count
        }
    }

    func routesCleared(in chapter: ChapterID) -> Set<Branch> {
        switch chapter {
        case .river: riverBranches
        case .pass: passBranches
        case .mountain: mountainBranches
        case .forest: forestBranches
        case .plains: plainsBranches
        default: extraChapterBranches[chapter] ?? []
        }
    }

    mutating func recordBranchClear(chapter: ChapterID, branch: Branch) {
        switch chapter {
        case .river: riverBranches.insert(branch)
        case .pass: passBranches.insert(branch)
        case .mountain: mountainBranches.insert(branch)
        case .forest: forestBranches.insert(branch)
        case .plains: plainsBranches.insert(branch)
        default: extraChapterBranches[chapter, default: []].insert(branch)
        }
    }

    var claimableAchievements: [Achievement] {
        Achievement.allCases.filter { !claimed.contains($0) && progress($0) >= $0.target }
    }

    var unclaimedAchievementCount: Int { claimableAchievements.count }
}
