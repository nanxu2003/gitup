import Foundation

enum Commission: String, CaseIterable, Codable, Identifiable {
    case ferryEscort, riverSupply, riverPatrol, passRelief, passOrders, mountainWatch

    var id: Self { self }

    var title: String {
        switch self {
        case .ferryEscort: "渡口护商"
        case .riverSupply: "江岸运粮"
        case .riverPatrol: "赤壁巡江"
        case .passRelief: "官渡接应"
        case .passOrders: "官渡急报"
        case .mountainWatch: "蜀道守栈"
        }
    }

    var detail: String {
        switch self {
        case .ferryEscort: "赢得一场赤壁冒险，且胜利时前后排各有至少一名友军存活。"
        case .riverSupply: "在两场赤壁冒险中各触发一次补给，并且两场均获胜。"
        case .riverPatrol: "在赤壁冒险中取胜两次。"
        case .passRelief: "在官渡冒险中取胜两次。"
        case .passOrders: "在六回合内赢得一场官渡冒险交锋。"
        case .mountainWatch: "在剑门冒险中赢得两场零阵亡交锋。"
        }
    }

    var chapter: ChapterID {
        switch self {
        case .ferryEscort, .riverSupply, .riverPatrol: .river
        case .passRelief, .passOrders: .pass
        case .mountainWatch: .mountain
        }
    }

    var target: Int { self == .ferryEscort || self == .passOrders ? 1 : 2 }

    var reward: Int {
        switch self {
        case .ferryEscort: 6
        case .riverPatrol, .passRelief: 9
        case .riverSupply, .passOrders: 11
        case .mountainWatch: 16
        }
    }

    func qualifies(_ battle: BattleSession) -> Bool {
        guard battle.chapter == chapter, battle.report.objectiveMet,
              CampaignBook.route(chapter).contains(battle.stage) else { return false }
        switch self {
        case .ferryEscort:
            let survivors = battle.report.finalBoard.filter { !$0.enemy && $0.alive }
            return survivors.contains(where: \.front) && survivors.contains { !$0.front }
        case .riverSupply:
            return battle.report.usedSupply != nil
        case .passOrders:
            return battle.report.turns <= 6
        case .mountainWatch:
            return battle.report.isFlawless
        case .riverPatrol, .passRelief:
            return true
        }
    }
}

struct CommissionAdvance: Codable {
    let commission: Commission
    let count: Int

    var isComplete: Bool { count >= commission.target }
}

struct CommissionLedger: Codable {
    var active: Commission?
    private var counts: [Commission: Int] = [:]
    private(set) var claimed: Set<Commission> = []

    func progress(_ commission: Commission) -> Int { counts[commission, default: 0] }

    func canClaim(_ commission: Commission) -> Bool {
        progress(commission) >= commission.target && !claimed.contains(commission)
    }

    var unclaimedCount: Int { Commission.allCases.filter(canClaim).count }

    func advance(for battle: BattleSession) -> CommissionAdvance? {
        guard let active, !claimed.contains(active), progress(active) < active.target,
              active.qualifies(battle) else { return nil }
        return CommissionAdvance(commission: active, count: progress(active) + 1)
    }

    mutating func record(_ advance: CommissionAdvance) {
        counts[advance.commission] = advance.count
        if advance.isComplete { active = nil }
    }

    mutating func claim(_ commission: Commission) {
        claimed.insert(commission)
    }
}
