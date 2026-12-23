import Foundation

enum ChapterID: String, CaseIterable, Codable, Identifiable {
    case river, pass, mountain, forest, plains
    case hulao, changban, hanzhong, fancheng, hefei, nanzhong, luoyang

    var id: Self { self }
    var number: Int {
        switch self {
        case .river: 1
        case .pass: 2
        case .mountain: 3
        case .forest: 4
        case .plains: 5
        case .hulao: 6
        case .changban: 7
        case .hanzhong: 8
        case .fancheng: 9
        case .hefei: 10
        case .nanzhong: 11
        case .luoyang: 12
        }
    }
    var name: String {
        switch self {
        case .river: "赤壁夜渡"
        case .pass: "官渡烽烟"
        case .mountain: "剑门风起"
        case .forest: "夷陵林火"
        case .plains: "五丈秋风"
        case .hulao: "虎牢关前"
        case .changban: "长坂突围"
        case .hanzhong: "汉中定鼎"
        case .fancheng: "樊城水计"
        case .hefei: "合肥惊雷"
        case .nanzhong: "南中平蛮"
        case .luoyang: "洛阳定天"
        }
    }
    var subtitle: String {
        switch self {
        case .river: "长江 · 江风入夜"
        case .pass: "北岸 · 晓雾压城"
        case .mountain: "蜀道 · 群峰初晴"
        case .forest: "夷陵 · 秋林星火"
        case .plains: "高原 · 星坛终局"
        case .hulao: "关隘 · 飞将横戟"
        case .changban: "当阳 · 孤胆突围"
        case .hanzhong: "秦岭 · 定军争锋"
        case .fancheng: "汉水 · 水淹七军"
        case .hefei: "江淮 · 铁骑惊雷"
        case .nanzhong: "南疆 · 密林七擒"
        case .luoyang: "中原 · 群雄定鼎"
        }
    }
    var art: String {
        switch self {
        case .river, .changban, .fancheng: "Harbor"
        case .pass, .hulao, .hefei: "Valley"
        case .mountain, .hanzhong: "Jianmen"
        case .forest, .nanzhong: "Yiling"
        case .plains, .luoyang: "Wuzhang"
        }
    }
    var requirement: StageID? {
        switch self {
        case .river: nil
        case .pass: .riverBoss
        case .mountain: .passBoss
        case .forest: .mountainBoss
        case .plains: .forestBoss
        case .hulao: .plainsBoss
        case .changban: .hulaoBoss
        case .hanzhong: .changbanBoss
        case .fancheng: .hanzhongBoss
        case .hefei: .fanchengBoss
        case .nanzhong: .hefeiBoss
        case .luoyang: .nanzhongBoss
        }
    }
    var next: Self? {
        switch self {
        case .river: .pass
        case .pass: .mountain
        case .mountain: .forest
        case .forest: .plains
        case .plains: .hulao
        case .hulao: .changban
        case .changban: .hanzhong
        case .hanzhong: .fancheng
        case .fancheng: .hefei
        case .hefei: .nanzhong
        case .nanzhong: .luoyang
        case .luoyang: nil
        }
    }
    var summary: String {
        switch self {
        case .river: "借夜雾渡江，截火船可断列火，夺烽台可阻增援。"
        case .pass: "从北岸进兵，夺粮仓可拆营盾，拔哨楼可停箭雨。"
        case .mountain: "沿栈道入蜀，夺绞盘可断落石，踏雪径可阻绕后。"
        case .forest: "入七百里秋林，断火索可熄炽焰，截粮舟可破伏击。"
        case .plains: "登五丈星坛，破木牛可拆八阵，夺星旗可止落星。"
        case .hulao: "叩响虎牢雄关，截西凉车可断落石，拔箭楼可停箭雨。"
        case .changban: "长坂坡护民突围，破追骑可防奇袭，夺渡舟可断增援。"
        case .hanzhong: "沿秦岭争锋汉中，袭米仓可拆营盾，占定军可断落石。"
        case .fancheng: "借汉水秋汛围樊城，掘堤可灭列火，截渡可断增援。"
        case .hefei: "激战逍遥津，毁小桥可防奇袭，烧旗鼓可停箭雨。"
        case .nanzhong: "五月渡泸平南中，破藤甲可熄炽焰，封谷口可破伏击。"
        case .luoyang: "兵临洛阳定天下，断粮道可拆八阵，夺星旗可止落星。"
        }
    }
}

enum StageID: String, Codable, Hashable {
    // Chapters 1–5 (30 stages)
    case ferry, fireboats, beacon, reed, chain, riverBoss
    case post, granary, scouts, ridge, gate, passBoss
    case plankRoad, winch, snow, mist, gatehouse, mountainBoss
    case xiaoting, fireline, supplyBoats, bambooCamp, dryWoods, forestBoss
    case weiBridge, woodenOx, watchFlags, qishanStars, eightFormations, plainsBoss
    // Chapters 6–12 (42 stages -> 72 main stages)
    case sishuiPost, xiliangCarts, arrowTower, hulaoFoot, flyingGeneral, hulaoBoss
    case dangyangBridge, rearGuard, riverBoats, changbanSlope, qinggangCharge, changbanBoss
    case yangpingGate, micanGranary, dingjunPeak, hanshuiBack, xieguAmbush, hanzhongBoss
    case xiangyangOut, floodDike, ferryCut, sevenArmies, moonBlade, fanchengBoss
    case xiaoyaoNorth, breakBridge, burnBanners, ruxuFort, ironCavalry, hefeiBoss
    case lushuiFerry, rattanArmor, springValley, serpentGorge, sevenCaptures, nanzhongBoss
    case hanguPass, luoSupply, palaceStars, jinyongFort, imperialArray, luoyangBoss
    // 8 Hero Drills (-> 80 total playable stages)
    case guardDrill, timeDrill, comboDrill, antidoteDrill, wingDrill
    case burstDrill, sustainDrill, stormDrill
}

enum Branch: String, Codable {
    case upper, lower

    func label(for chapter: ChapterID) -> String {
        switch (chapter, self) {
        case (.river, .upper): "截火船线"
        case (.river, .lower): "夺烽台线"
        case (.pass, .upper): "奇袭粮仓线"
        case (.pass, .lower): "清除哨楼线"
        case (.mountain, .upper): "夺绞盘线"
        case (.mountain, .lower): "踏雪径线"
        case (.forest, .upper): "断火索线"
        case (.forest, .lower): "截粮舟线"
        case (.plains, .upper): "破木牛线"
        case (.plains, .lower): "夺星旗线"
        case (.hulao, .upper): "截西凉车线"
        case (.hulao, .lower): "拔关箭楼线"
        case (.changban, .upper): "断后破骑线"
        case (.changban, .lower): "护民夺舟线"
        case (.hanzhong, .upper): "夜袭米仓线"
        case (.hanzhong, .lower): "抢占定军线"
        case (.fancheng, .upper): "掘堤引水线"
        case (.fancheng, .lower): "断援截渡线"
        case (.hefei, .upper): "毁桥断骑线"
        case (.hefei, .lower): "袭营烧旗线"
        case (.nanzhong, .upper): "破藤甲阵线"
        case (.nanzhong, .lower): "绝毒泉口线"
        case (.luoyang, .upper): "断洛阳粮线"
        case (.luoyang, .lower): "破星坛旗线"
        }
    }
}

enum Threat: String, Codable, CaseIterable {
    case columnFire, reserve, ward, barrage, rockfall, raid
    case wildfireSpread, forestAmbush, eightTrigrams, starBarrage
    var title: String {
        switch self {
        case .columnFire: "列火"
        case .reserve: "水寨增援"
        case .ward: "营墙补盾"
        case .barrage: "烽台箭雨"
        case .rockfall: "栈道落石"
        case .raid: "背岭奇袭"
        case .wildfireSpread: "连营炽焰"
        case .forestAmbush: "密林伏击"
        case .eightTrigrams: "八阵困龙"
        case .starBarrage: "落星连袭"
        }
    }
    var turn: Int {
        switch self {
        case .columnFire, .barrage, .rockfall, .wildfireSpread, .eightTrigrams: 2
        case .ward, .reserve, .raid, .forestAmbush, .starBarrage: 3
        }
    }
    var detail: String {
        switch self {
        case .columnFire: "灼烧中列武将，持续两轮。"
        case .reserve: "敌方后排空位加入援军。"
        case .ward: "为敌方前排补充护盾。"
        case .barrage: "箭雨命中我方后排并施加迟滞。"
        case .rockfall: "落石重击我方中列，造成 34 点伤害并迟滞两轮。"
        case .raid: "突袭没有同列前锋掩护的我方后排，造成 48 点伤害。"
        case .wildfireSpread: "炽焰席卷我方前排，造成 18 点伤害并灼烧两轮。"
        case .forestAmbush: "伏兵突袭我方生命最低武将，造成 44 点伤害并迟滞两轮。"
        case .eightTrigrams: "敌方全员获得 24 点护盾，并令我方中列迟滞两轮。"
        case .starBarrage: "星辉齐落，对我方全体造成 20 点伤害。"
        }
    }
    var counterTip: String {
        switch self {
        case .columnFire: "避开中列站位，或携带「惊风铃」净化灼烧。"
        case .reserve: "尽早集火削减敌阵，或配群伤快速清场。"
        case .ward: "安排高爆发强攻破盾，或用灼烧消耗前排。"
        case .barrage: "用「张飞」护盾保护后排，或带「惊风铃」解迟滞。"
        case .rockfall: "把核心武将移到边列，或让带盾的武将承受落石。"
        case .raid: "给每名后排武将配同列前锋。前锋退场后，该列失去掩护。"
        case .wildfireSpread: "配「护阵符」或华佗清灼烧，稳住前排血线。"
        case .forestAmbush: "安排刘备或鲁肃及时抬血，保护低血量核心输出。"
        case .eightTrigrams: "用猛火油或高攻二星前锋破盾，避开中列放核心谋士。"
        case .starBarrage: "用「稳阵续气」或全体治疗抵消落星群伤。"
        }
    }
}

enum Objective: Codable, Equatable {
    case victory, backline, fast(Int), combo, cleanse, flank

    var text: String {
        switch self {
        case .victory: "击败敌阵"
        case .backline: "取胜，且孙尚香在后排坚持到最后"
        case .fast(let rounds): "在 \(rounds) 回合内击败敌阵"
        case .combo: "取胜，且周瑜点火后诸葛亮用奥义命中灼烧目标"
        case .cleanse: "取胜，且华佗为友军解除一次负面状态"
        case .flank: "取胜，且左、右两列均有我方存活"
        }
    }
}

struct StageBriefing {
    let speaker: HeroID
    let line: String
    let tip: String
}

struct EnemySlot {
    let hero: HeroID
    let slot: Int
}

struct Encounter: Identifiable {
    let id: StageID
    let name: String
    let caption: String
    let enemies: [EnemySlot]
    let strength: Double
    let reward: Int
    var threats: [Threat] = []
    var objective: Objective = .victory
    var trialTeam: [EnemySlot]? = nil
    var briefing: StageBriefing
    var terrain: BattlefieldTerrain? = nil

    var boss: Bool {
        [
            .riverBoss, .passBoss, .mountainBoss, .forestBoss, .plainsBoss,
            .hulaoBoss, .changbanBoss, .hanzhongBoss, .fanchengBoss, .hefeiBoss, .nanzhongBoss, .luoyangBoss
        ].contains(id)
    }
    var isBranch: Bool {
        [
            .fireboats, .beacon, .granary, .scouts, .winch, .snow, .fireline, .supplyBoats, .woodenOx, .watchFlags,
            .xiliangCarts, .arrowTower, .rearGuard, .riverBoats, .micanGranary, .dingjunPeak,
            .floodDike, .ferryCut, .breakBridge, .burnBanners, .rattanArmor, .springValley, .luoSupply, .palaceStars
        ].contains(id)
    }
}

enum CampaignBook {
    static func enemies(_ entries: (HeroID, Int)...) -> [EnemySlot] {
        entries.map { EnemySlot(hero: $0.0, slot: $0.1) }
    }

    static func route(_ chapter: ChapterID) -> [StageID] {
        switch chapter {
        case .river: [.ferry, .fireboats, .beacon, .reed, .chain, .riverBoss]
        case .pass: [.post, .granary, .scouts, .ridge, .gate, .passBoss]
        case .mountain: [.plankRoad, .winch, .snow, .mist, .gatehouse, .mountainBoss]
        case .forest: [.xiaoting, .fireline, .supplyBoats, .bambooCamp, .dryWoods, .forestBoss]
        case .plains: [.weiBridge, .woodenOx, .watchFlags, .qishanStars, .eightFormations, .plainsBoss]
        case .hulao: [.sishuiPost, .xiliangCarts, .arrowTower, .hulaoFoot, .flyingGeneral, .hulaoBoss]
        case .changban: [.dangyangBridge, .rearGuard, .riverBoats, .changbanSlope, .qinggangCharge, .changbanBoss]
        case .hanzhong: [.yangpingGate, .micanGranary, .dingjunPeak, .hanshuiBack, .xieguAmbush, .hanzhongBoss]
        case .fancheng: [.xiangyangOut, .floodDike, .ferryCut, .sevenArmies, .moonBlade, .fanchengBoss]
        case .hefei: [.xiaoyaoNorth, .breakBridge, .burnBanners, .ruxuFort, .ironCavalry, .hefeiBoss]
        case .nanzhong: [.lushuiFerry, .rattanArmor, .springValley, .serpentGorge, .sevenCaptures, .nanzhongBoss]
        case .luoyang: [.hanguPass, .luoSupply, .palaceStars, .jinyongFort, .imperialArray, .luoyangBoss]
        }
    }

    static var totalCampaignStages: Int {
        ChapterID.allCases.reduce(0) { $0 + route($1).count }
    }

    static var totalPlayableStages: Int {
        totalCampaignStages + drills.count
    }

    static let drills: [StageID] = [
        .guardDrill, .timeDrill, .comboDrill, .antidoteDrill, .wingDrill,
        .burstDrill, .sustainDrill, .stormDrill
    ]

    /// 1-based global stage index (1...80) used for unified "第XX回合" labels
    static func stageNumber(for id: StageID) -> Int {
        let all = ChapterID.allCases.flatMap(route) + drills
        return (all.firstIndex(of: id) ?? 0) + 1
    }

    static func encounter(_ id: StageID) -> Encounter {
        switch id {
        case .ferry:
            Encounter(id: id, name: "白马渡口", caption: "渡过浅滩，试试你的第一支队伍。",
                      enemies: enemies((.xiahoudun, 1), (.diaochan, 4)), strength: 0.70, reward: 8,
                      briefing: StageBriefing(speaker: .liubei,
                                              line: "夜雾初起，夏侯惇正守在中路浅滩。让张飞迎面顶住，孙尚香与我居后支援即可。",
                                              tip: "同列优先接敌；点击武将再点空位可随时换阵。"))
        case .fireboats:
            Encounter(id: id, name: "截火船", caption: "获胜后，章末首领失去「列火」。",
                      enemies: enemies((.guanyu, 0), (.zhouyu, 4), (.lusu, 5)), strength: 0.78, reward: 10,
                      briefing: StageBriefing(speaker: .zhugeliang,
                                              line: "若今夜先截断敌军火船，章末决战时周瑜便无法点燃中路「列火」！",
                                              tip: "分岔抉择：此战获胜将永久关闭本章首领的「列火」招式。"))
        case .beacon:
            Encounter(id: id, name: "夺烽台", caption: "获胜后，章末首领失去「水寨增援」。",
                      enemies: enemies((.xiahoudun, 1), (.zhangliao, 2), (.sunshangxiang, 4)), strength: 0.79, reward: 10,
                      briefing: StageBriefing(speaker: .guanyu,
                                              line: "先夺下江岸烽台、切断号令，待攻打赤壁主舰时敌军便无援兵可调！",
                                              tip: "分岔抉择：此战获胜将阻止本章首领在第 3 回合召唤「水寨增援」。"))
        case .reed:
            Encounter(id: id, name: "芦荡伏阵", caption: "弓兵藏在后阵，留意同列守将。",
                      enemies: enemies((.xiahoudun, 0), (.zhangfei, 2), (.sunshangxiang, 3), (.diaochan, 5)), strength: 0.83, reward: 11,
                      briefing: StageBriefing(speaker: .sunshangxiang,
                                              line: "芦苇荡里埋伏着弓手与谋士，先布好前排双盾，再用穿云箭点杀后军！",
                                              tip: "此时上阵上限已升至 4 人，别忘了招募或从候阵派人上场。"))
        case .chain:
            Encounter(id: id, name: "铁索横江", caption: "在主船靠岸前清理守阵。",
                      enemies: enemies((.guanyu, 1), (.xiahoudun, 2), (.zhouyu, 4), (.lusu, 5)), strength: 0.91, reward: 12, threats: [.ward],
                      briefing: StageBriefing(speaker: .zhangfei,
                                              line: "铁索连船守得密不透风，第 3 回合还会补盾！趁早把同名武将升到二星破阵！",
                                              tip: "招募三张同名一星武将即可自动合成强力二星武将。"))
        case .riverBoss:
            Encounter(id: id, name: "赤壁主舰", caption: "江风已起，周瑜在灯火中等待。",
                      enemies: enemies((.zhangfei, 0), (.guanyu, 2), (.zhouyu, 4), (.lusu, 5)), strength: 1.05, reward: 18, threats: [.columnFire, .reserve],
                      briefing: StageBriefing(speaker: .zhouyu,
                                              line: "能在夜渡中一路闯到主舰之前，倒有几分胆识。且看你能否挡住我江东水师！",
                                              tip: "打开「敌情」查看哪一项首领招式已被你的分岔战果解除，针对剩下一招布阵！"))
        case .post:
            Encounter(id: id, name: "北岸岗哨", caption: "沿着车辙，找到关外立旗的守军。",
                      enemies: enemies((.zhangliao, 1), (.xiahoudun, 0), (.diaochan, 4)), strength: 0.87, reward: 9,
                      briefing: StageBriefing(speaker: .guanyu,
                                              line: "踏入官渡北岸，张辽与夏侯惇已立旗迎战。此章可上阵更多武将，务必善用阵营羁绊。",
                                              tip: "同阵营上阵 2 名不同武将即可激活羁绊加成。"))
        case .granary:
            Encounter(id: id, name: "奇袭粮仓", caption: "获胜后，章末首领失去「营墙补盾」。",
                      enemies: enemies((.zhangfei, 0), (.xiahoudun, 2), (.lusu, 4), (.guanyu, 1)), strength: 0.87, reward: 11,
                      briefing: StageBriefing(speaker: .zhugeliang,
                                              line: "烧毁北岸粮草辎重，官渡决战时曹军便再难修筑「营墙补盾」！",
                                              tip: "分岔抉择：此战获胜将关闭官渡首领第 3 回合的「营墙补盾」。"))
        case .scouts:
            Encounter(id: id, name: "清除哨楼", caption: "获胜后，章末首领失去「烽台箭雨」。",
                      enemies: enemies((.caocao, 1), (.zhangliao, 2), (.sunshangxiang, 3), (.diaochan, 5)), strength: 0.88, reward: 11,
                      briefing: StageBriefing(speaker: .zhangliao,
                                              line: "拔除高台哨楼的弓弩手，能替我军脆弱的后排免去「烽台箭雨」与迟滞之危！",
                                              tip: "分岔抉择：此战获胜将关闭官渡首领第 2 回合的「烽台箭雨」。"))
        case .ridge:
            Encounter(id: id, name: "石岭岔阵", caption: "两列突击夹着一路后排援护。",
                      enemies: enemies((.xiahoudun, 0), (.zhangliao, 2), (.diaochan, 3), (.liubei, 4)), strength: 0.93, reward: 12,
                      briefing: StageBriefing(speaker: .lusu,
                                              line: "敌方左右两翼皆有突击悍将，中后排又有刘备疗伤，不妨先点杀其后援。",
                                              tip: "在「整备」中选择合适军令与补给，能大幅降低前排压力。"))
        case .gate:
            Encounter(id: id, name: "暮色营门", caption: "高攻武将守住中列，试试分散阵形。",
                      enemies: enemies((.lvbu, 1), (.zhangfei, 2), (.zhugeliang, 3), (.sunshangxiang, 4)), strength: 1.00, reward: 13,
                      briefing: StageBriefing(speaker: .lvbu,
                                              line: "想进官渡主营，先问问我手中方天画戟答不答应！",
                                              tip: "吕布中路单体爆发极高，建议用高护盾前排或控制技能应对。"))
        case .passBoss:
            Encounter(id: id, name: "官渡连营", caption: "曹操居于后阵，鼓声落下便是总攻。",
                      enemies: enemies((.xiahoudun, 0), (.zhangliao, 1), (.lvbu, 2), (.caocao, 4), (.diaochan, 5)), strength: 1.01, reward: 22, threats: [.ward, .barrage],
                      briefing: StageBriefing(speaker: .caocao,
                                              line: "十二连营已成合围之势！究竟是你的奇谋高出一筹，还是我魏武铁律不可撼动？",
                                              tip: "最终决战！检查已解除的招式，配好补给与二星主力迎战曹操。"))
        case .plankRoad, .winch, .snow, .mist, .gatehouse, .mountainBoss, .antidoteDrill, .wingDrill:
            MountainCampaign.encounter(id)
        case .xiaoting, .fireline, .supplyBoats, .bambooCamp, .dryWoods, .forestBoss,
             .weiBridge, .woodenOx, .watchFlags, .qishanStars, .eightFormations, .plainsBoss:
            LateCampaign.encounter(id)
        case .sishuiPost, .xiliangCarts, .arrowTower, .hulaoFoot, .flyingGeneral, .hulaoBoss,
             .dangyangBridge, .rearGuard, .riverBoats, .changbanSlope, .qinggangCharge, .changbanBoss,
             .yangpingGate, .micanGranary, .dingjunPeak, .hanshuiBack, .xieguAmbush, .hanzhongBoss,
             .xiangyangOut, .floodDike, .ferryCut, .sevenArmies, .moonBlade, .fanchengBoss,
             .xiaoyaoNorth, .breakBridge, .burnBanners, .ruxuFort, .ironCavalry, .hefeiBoss,
             .lushuiFerry, .rattanArmor, .springValley, .serpentGorge, .sevenCaptures, .nanzhongBoss,
             .hanguPass, .luoSupply, .palaceStars, .jinyongFort, .imperialArray, .luoyangBoss,
             .burstDrill, .sustainDrill, .stormDrill:
            EpicCampaign.encounter(id)
        case .guardDrill:
            Encounter(id: id, name: "桥头护羽", caption: "让张飞挡住穿列进攻，护孙尚香过关。",
                      enemies: enemies((.lvbu, 1), (.zhangliao, 2), (.diaochan, 4)), strength: 0.76, reward: 8,
                      objective: .backline, trialTeam: enemies((.zhangfei, 1), (.liubei, 0), (.sunshangxiang, 4)),
                      briefing: StageBriefing(speaker: .zhangfei,
                                              line: "演武第一课：守阵护脆皮！把俺老张顶在吕布正前方，绝不让他碰着孙尚香！",
                                              tip: "确保孙尚香留在后排且存活至战斗胜利。"))
        case .timeDrill:
            Encounter(id: id, name: "鼓响破阵", caption: "将火力集中在同一列，抢在鼓声落下前取胜。",
                      enemies: enemies((.xiahoudun, 1), (.lusu, 4)), strength: 0.83, reward: 8,
                      objective: .fast(4), trialTeam: enemies((.lvbu, 1), (.guanyu, 0), (.sunshangxiang, 4)),
                      briefing: StageBriefing(speaker: .lvbu,
                                              line: "演武第二课：速战速决！把强攻主力对准中路，4 回合内一鼓作气击破敌阵！",
                                              tip: "集中火力尽快击杀夏侯惇与鲁肃，切忌拖延回合。"))
        case .comboDrill:
            Encounter(id: id, name: "东风接火", caption: "周瑜先点火，诸葛亮随即向灼烧目标借风。",
                      enemies: enemies((.xiahoudun, 0), (.zhangfei, 1), (.lusu, 5)), strength: 0.95, reward: 10,
                      objective: .combo, trialTeam: enemies((.zhangfei, 1), (.zhouyu, 3), (.zhugeliang, 4), (.liubei, 5)),
                      briefing: StageBriefing(speaker: .zhugeliang,
                                              line: "演武第三课：奥义配合！周瑜速度更快，先以赤焰灼烧敌阵，亮再借东风一举定局！",
                                              tip: "保护好后排周瑜与诸葛亮，待周瑜施加灼烧后诸葛亮释放「借东风」即可达成。"))
        }
    }

    static func suppression(_ chapter: ChapterID, branch: Branch?) -> Threat? {
        guard let branch else { return nil }
        switch (chapter, branch) {
        case (.river, .upper): return .columnFire
        case (.river, .lower): return .reserve
        case (.pass, .upper): return .ward
        case (.pass, .lower): return .barrage
        case (.mountain, .upper): return .rockfall
        case (.mountain, .lower): return .raid
        case (.forest, .upper): return .wildfireSpread
        case (.forest, .lower): return .forestAmbush
        case (.plains, .upper): return .eightTrigrams
        case (.plains, .lower): return .starBarrage
        case (.hulao, .upper): return .rockfall
        case (.hulao, .lower): return .barrage
        case (.changban, .upper): return .raid
        case (.changban, .lower): return .reserve
        case (.hanzhong, .upper): return .ward
        case (.hanzhong, .lower): return .rockfall
        case (.fancheng, .upper): return .columnFire
        case (.fancheng, .lower): return .reserve
        case (.hefei, .upper): return .raid
        case (.hefei, .lower): return .barrage
        case (.nanzhong, .upper): return .wildfireSpread
        case (.nanzhong, .lower): return .forestAmbush
        case (.luoyang, .upper): return .eightTrigrams
        case (.luoyang, .lower): return .starBarrage
        }
    }

    static func unlocks(after id: StageID) -> [HeroID] {
        switch id {
        case .ferry: [.guanyu]
        case .riverBoss: [.zhugeliang, .zhouyu]
        case .post: [.zhangliao]
        case .gate: [.lvbu]
        case .passBoss: [.caocao]
        case .plankRoad: [.zhaoyun]
        case .mist: [.huatuo]
        case .gatehouse: [.luxun]
        case .mountainBoss: [.zhanghe]
        default: []
        }
    }
}
