import Foundation

enum Item: String, CaseIterable, Codable, Identifiable {
    case ward, cleanse, salve, drum, fireoil, crimson, jade, phoenix, night
    var id: Self { self }
    var isSupply: Bool { [.ward, .cleanse, .salve, .drum, .fireoil].contains(self) }

    var name: String {
        switch self {
        case .ward: "护阵符"
        case .cleanse: "惊风铃"
        case .salve: "回春散"
        case .drum: "战鼓令"
        case .fireoil: "猛火油"
        case .crimson: "赤云旗"
        case .jade: "翠羽旗"
        case .phoenix: "金凤旗"
        case .night: "星河旗"
        }
    }

    var detail: String {
        switch self {
        case .ward: "交锋时为己方前排各授予 22 点护盾。"
        case .cleanse: "首次受到灼烧或迟滞时，清除该名友军身上的负面状态。"
        case .salve: "首次有友军在受伤后存活且生命不超过一半时，回复其 38 点生命。"
        case .drum: "开场为全体友军额外增加 1 格奥义蓄力，抢先施放招牌技。"
        case .fireoil: "开场令敌方所有前排陷入两轮灼烧，持续削减生命。"
        case .crimson: "朱砂旗边与暖金纹饰，赤壁先锋常佩军旗。"
        case .jade: "青竹与浅玉色的军旗，清雅如江南烟雨。"
        case .phoenix: "鎏金凤纹与朱红流苏，彰显水战大捷的统帅风采。"
        case .night: "官渡告捷后获得的深蓝星纹旗，象征十二连营尽归麾下。"
        }
    }

    var symbol: String {
        switch self {
        case .ward: "shield.lefthalf.filled"
        case .cleanse: "bell.badge"
        case .salve: "cross.case.fill"
        case .drum: "flame.circle.fill"
        case .fireoil: "flame.fill"
        default: "flag.fill"
        }
    }

    var price: Int? {
        switch self {
        case .ward: 5
        case .cleanse: 6
        case .drum: 6
        case .salve: 7
        case .fireoil: 7
        case .crimson: 15
        case .jade: 19
        case .phoenix: 22
        case .night: nil
        }
    }

    var prerequisite: StageID? {
        switch self {
        case .ward, .crimson: nil
        case .cleanse, .drum: .ferry
        case .fireoil: .reed
        case .salve, .jade, .phoenix: .riverBoss
        case .night: .passBoss
        }
    }
}

enum WarOrder: String, CaseIterable, Codable, Identifiable {
    case defend, rally, disrupt, assault, mend
    var id: Self { self }
    var name: String {
        switch self {
        case .defend: "固守前阵"
        case .rally: "整弦待发"
        case .disrupt: "扰敌中军"
        case .assault: "奇袭破锋"
        case .mend: "稳阵续气"
        }
    }
    var detail: String {
        switch self {
        case .defend: "开场为前排每将增加 25 点护盾。"
        case .rally: "开场令后排每将提前积攒一格奥义。"
        case .disrupt: "开场迟滞敌方中列一轮。"
        case .assault: "开场令己方攻击最高武将提升 8 点攻击。"
        case .mend: "开场为全体友军授予 15 点护盾。"
        }
    }
    var tag: String {
        switch self {
        case .defend: "防"
        case .rally: "策"
        case .disrupt: "控"
        case .assault: "攻"
        case .mend: "稳"
        }
    }
}

enum Achievement: String, CaseIterable, Codable, Identifiable {
    case victory, upgrade, factions, river, pass, routes, drills
    case flawless, tactician, merchant, passRoutes, collector, mountain, mandates, mountainRoutes
    case forest, forestRoutes, plains, plainsRoutes
    var id: Self { self }

    var title: String {
        switch self {
        case .victory: "初露锋芒"
        case .upgrade: "同袍聚首"
        case .factions: "四方来会"
        case .river: "江上见星"
        case .pass: "十二营归一"
        case .routes: "两岸皆行"
        case .drills: "名将出师"
        case .flawless: "全军无恙"
        case .tactician: "运筹帷幄"
        case .merchant: "辎重充盈"
        case .passRoutes: "官渡双谋"
        case .collector: "名将云集"
        case .mountain: "剑门开道"
        case .mandates: "战书如约"
        case .mountainRoutes: "蜀道纵横"
        case .forest: "夷陵灭火"
        case .forestRoutes: "林火双计"
        case .plains: "五丈问道"
        case .plainsRoutes: "八阵通玄"
        }
    }

    var detail: String {
        switch self {
        case .victory: "赢得第一场冒险战斗"
        case .upgrade: "首次将一名武将升至二星"
        case .factions: "四个阵营的武将均随队赢得过冒险"
        case .river: "首次击败赤壁主舰"
        case .pass: "首次击败官渡连营"
        case .routes: "走两条不同路线通关赤壁"
        case .drills: "完成 \(CampaignBook.drills.count) 场固定阵容演武"
        case .flawless: "零阵亡赢得一场冒险战斗"
        case .tactician: "在交锋中成功触发 1 次战前补给"
        case .merchant: "在坊市累计购入 3 件物资"
        case .passRoutes: "走两条不同路线通关官渡烽烟"
        case .collector: "在武将图鉴中解锁全部 \(HeroID.allCases.count) 名武将"
        case .mountain: "首次击败剑门天关"
        case .mandates: "完成五份不同的战书"
        case .mountainRoutes: "走两条不同路线通关剑门"
        case .forest: "首次击败夷陵火营"
        case .forestRoutes: "走两条不同路线通关夷陵林火"
        case .plains: "首次击败五丈主坛"
        case .plainsRoutes: "走两条不同路线通关五丈秋风"
        }
    }

    var target: Int {
        switch self {
        case .factions: 4
        case .routes, .passRoutes, .mountainRoutes, .forestRoutes, .plainsRoutes: 2
        case .drills: CampaignBook.drills.count
        case .merchant: 3
        case .collector: HeroID.allCases.count
        case .mandates: 5
        default: 1
        }
    }

    var awardsTitle: Bool { self == .factions || self == .drills || self == .collector || self == .mandates }

    var coins: Int {
        if self == .pass || awardsTitle { return 0 }
        switch self {
        case .routes: return 12
        case .passRoutes: return 14
        case .mountainRoutes, .forestRoutes: return 18
        case .plainsRoutes: return 22
        case .mountain, .forest: return 14
        case .plains: return 20
        case .flawless, .merchant: return 8
        default: return 6
        }
    }

    var flag: Item? { self == .pass ? .night : nil }

    var rewardLabel: String {
        if let flag { return flag.name }
        if awardsTitle { return "称号「\(title)」" }
        return "铜钱 +\(coins)"
    }
}
