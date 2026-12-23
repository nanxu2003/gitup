import Foundation

enum BattlefieldTerrain: String {
    case flanks, fog, wildfire, starlight

    var title: String {
        switch self {
        case .flanks: "石壁掩护"
        case .fog: "越岭逆风"
        case .wildfire: "焦林燥风"
        case .starlight: "秋风星阵"
        }
    }

    var detail: String {
        switch self {
        case .flanks: "开场时，双方边列前锋各获 24 点护盾。"
        case .fog: "第 2、4 回合开始时，双方中列各迟滞一轮。"
        case .wildfire: "第 2 回合开始时，双方后排各陷入一轮灼烧。"
        case .starlight: "开场时，双方后排各获 1 格奥义蓄力。"
        }
    }

    func activates(turn: Int) -> Bool {
        switch self {
        case .flanks, .starlight: turn == 0
        case .fog: turn == 2 || turn == 4
        case .wildfire: turn == 2
        }
    }
}

enum MountainCampaign {
    static func encounter(_ id: StageID) -> Encounter {
        switch id {
        case .plankRoad:
            return Encounter(id: id, name: "入蜀栈道", caption: "边列前锋能借石壁抵挡先攻。",
                             enemies: CampaignBook.enemies((.zhangfei, 0), (.zhangliao, 1), (.lusu, 3), (.diaochan, 4), (.sunshangxiang, 5)), strength: 0.79, reward: 12,
                             briefing: .init(speaker: .zhaoyun, line: "第一次走栈道，我让前军贴着外侧石壁。等过了吊桥，再散开阵形。", tip: "石壁护盾在开场发放，双方都能利用。"), terrain: .flanks)
        case .winch:
            return Encounter(id: id, name: "夺青岩绞盘", caption: "获胜后，章末首领失去「栈道落石」。",
                             enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 1), (.luxun, 3), (.zhanghe, 4), (.lusu, 5)), strength: 0.84, reward: 14, threats: [.rockfall],
                             briefing: .init(speaker: .guanyu, line: "岩顶的绞盘牵着关前栅栏。夺下它，守军就没法再推落滚石。", tip: "本场也有落石。中列让给护卫，把主力移到两翼。"), terrain: .flanks)
        case .snow:
            return Encounter(id: id, name: "踏雪断援", caption: "获胜后，章末首领失去「背岭奇袭」。",
                             enemies: CampaignBook.enemies((.guanyu, 0), (.zhaoyun, 2), (.sunshangxiang, 3), (.zhanghe, 4), (.huatuo, 5)), strength: 0.89, reward: 14, threats: [.raid],
                             briefing: .init(speaker: .zhangfei, line: "雪地上的脚印从山背绕过来。后军别落单，我带前锋接住他们。", tip: "给后排配置同列前锋，第 3 回合才能挡住背岭奇袭。"))
        case .mist:
            return Encounter(id: id, name: "青松雾障", caption: "第 2、4 回合的逆风会拖慢中列。",
                             enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 2), (.huatuo, 3), (.zhouyu, 4), (.luxun, 5)), strength: 0.96, reward: 15, threats: [.columnFire],
                             briefing: .init(speaker: .huatuo, line: "山风和烟雾堵在路心。我去后队开药箱，前锋从松林左右两侧过去。", tip: "逆风影响双方中列，灼烧只伤己方中列，可改从边列推进。"), terrain: .fog)
        case .gatehouse:
            return Encounter(id: id, name: "横岭营门", caption: "赵云会跃击同列后排，留意对位。",
                             enemies: CampaignBook.enemies((.zhaoyun, 0), (.lvbu, 1), (.luxun, 3), (.zhanghe, 4), (.huatuo, 5)), strength: 0.94, reward: 17, threats: [.ward],
                             briefing: .init(speaker: .luxun, line: "守门将盯着左翼后阵。先摸清他的枪路，再让己方主力露面。", tip: "赵云的奥义优先越过同列前锋，左后排可留空或放入耐久武将。"), terrain: .flanks)
        case .mountainBoss:
            return Encounter(id: id, name: "剑门天关", caption: "张郃守住关垛。分岔战果会解除一项阵术。",
                             enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhaoyun, 1), (.lvbu, 2), (.zhanghe, 3), (.huatuo, 4), (.luxun, 5)), strength: 1.04, reward: 26, threats: [.rockfall, .raid],
                             briefing: .init(speaker: .zhanghe, line: "蜀道上没有多余的一步。你的破绽在哪一列，我便指向哪一列。", tip: "出阵前查看被解除的阵术，再为残余威胁调整中路或后排。"), terrain: .flanks)
        case .antidoteDrill:
            return Encounter(id: id, name: "松风试药", caption: "让华佗为守阵友军解去灼伤。",
                             enemies: CampaignBook.enemies((.xiahoudun, 1), (.zhangfei, 0), (.lusu, 4)), strength: 1.02, reward: 10,
                             threats: [.columnFire], objective: .cleanse,
                             trialTeam: CampaignBook.enemies((.zhangfei, 1), (.huatuo, 4), (.zhaoyun, 0), (.sunshangxiang, 3)),
                             briefing: .init(speaker: .huatuo, line: "让人守中路，引对方先放火。我熬的药待第三回合就能派上用场。", tip: "华佗的奥义优先处理有负面状态的友军。"))
        case .wingDrill:
            return Encounter(id: id, name: "双翼过岭", caption: "保护左右两翼，利用边列的石壁掩护。",
                             enemies: CampaignBook.enemies((.lvbu, 1), (.zhouyu, 4), (.diaochan, 5)), strength: 0.84, reward: 10,
                             threats: [.raid], objective: .flank,
                             trialTeam: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 2), (.zhangliao, 3), (.huatuo, 5)),
                             briefing: .init(speaker: .zhaoyun, line: "左右两翼彼此照应，拔下一翼也算败阵。沿石壁分两路并进。", tip: "在两翼分别安排能抗击的同列前锋。"), terrain: .flanks)
        default:
            preconditionFailure("Unrecognized mountain encounter: \(id)")
        }
    }
}
