import Foundation

enum LateCampaign {
    static func encounter(_ id: StageID) -> Encounter {
        switch id {
        // MARK: - Chapter 4: 夷陵林火 (forest)
        case .xiaoting:
            return Encounter(
                id: id, name: "猇亭前哨", caption: "穿过秋林峡口，提防焦林燥风引燃后阵。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 2), (.lusu, 4), (.sunshangxiang, 5)),
                strength: 0.85, reward: 13,
                briefing: .init(speaker: .liubei,
                                line: "夷陵山谷七百里密林相接，吴军已在猇亭前哨架起火盆。先破前哨，再探虚实。",
                                tip: "焦林燥风会在第 2 回合灼烧双方后排，带上援护或惊风铃更稳妥。"),
                terrain: .wildfire
            )
        case .fireline:
            return Encounter(
                id: id, name: "断引火索", caption: "获胜后，章末首领失去「连营炽焰」。",
                enemies: CampaignBook.enemies((.guanyu, 0), (.zhangfei, 1), (.zhouyu, 4), (.luxun, 5)),
                strength: 0.89, reward: 15, threats: [.wildfireSpread],
                briefing: .init(speaker: .zhugeliang,
                                line: "林间暗埋松脂引火索，若此刻截断，夷陵主营的陆逊便无法点燃「连营炽焰」！",
                                tip: "分岔抉择：获胜将关闭夷陵首领第 2 回合的「连营炽焰」。"),
                terrain: .wildfire
            )
        case .supplyBoats:
            return Encounter(
                id: id, name: "截粮道舟", caption: "获胜后，章末首领失去「密林伏击」。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhaoyun, 2), (.sunshangxiang, 3), (.diaochan, 5)),
                strength: 0.90, reward: 15, threats: [.forestAmbush],
                briefing: .init(speaker: .zhaoyun,
                                line: "江岸伏兵正借运粮轻舟往返潜行。趁夜截住粮舟，主帅便调不出「密林伏击」！",
                                tip: "分岔抉择：获胜将关闭夷陵首领第 3 回合的「密林伏击」。")
            )
        case .bambooCamp:
            return Encounter(
                id: id, name: "翠谷连营", caption: "敌方前排重甲林立，华佗与陆逊在后方接应。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.xiahoudun, 1), (.guanyu, 2), (.huatuo, 4), (.luxun, 5)),
                strength: 0.94, reward: 16,
                briefing: .init(speaker: .sunshangxiang,
                                line: "竹谷连营步步为营，华佗在后阵替他们疗伤解毒，得先用穿云箭打乱后排节奏！",
                                tip: "后排点杀或群伤爆发能有效压制敌方双前排+回复阵型。"),
                terrain: .wildfire
            )
        case .dryWoods:
            return Encounter(
                id: id, name: "枯林伏兵", caption: "吕布与周瑜据守枯林要道，中路烈焰逼人。",
                enemies: CampaignBook.enemies((.lvbu, 1), (.zhaoyun, 2), (.zhouyu, 3), (.lusu, 4), (.zhanghe, 5)),
                strength: 0.98, reward: 18, threats: [.columnFire],
                briefing: .init(speaker: .guanyu,
                                line: "枯木深处竟埋伏着吕布与周瑜！中列火势正烈，避其锋芒、两翼包抄方为上策。",
                                tip: "第 2 回合中列会遭「列火」灼烧，尽量让主攻避开中列或配护盾。")
            )
        case .forestBoss:
            return Encounter(
                id: id, name: "夷陵火营", caption: "陆逊手执火令坐镇主营，分岔战果已削去其一招。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.guanyu, 1), (.zhangfei, 2), (.zhouyu, 3), (.luxun, 4), (.lusu, 5)),
                strength: 1.00, reward: 28, threats: [.wildfireSpread, .forestAmbush],
                briefing: .init(speaker: .luxun,
                                line: "连营百里终究难防星火。你的前哨虽毁去我一计，且看余下这招你能否接住！",
                                tip: "查看敌情中哪一项首领阵术已被封锁，针对剩余招式备好补给。"),
                terrain: .wildfire
            )

        // MARK: - Chapter 5: 五丈秋风 (plains)
        case .weiBridge:
            return Encounter(
                id: id, name: "渭水前桥", caption: "秋风星阵令双方后排开场蓄力，抢先出手定胜负。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.caocao, 4), (.zhanghe, 5)),
                strength: 0.88, reward: 14,
                briefing: .init(speaker: .caocao,
                                line: "过了渭水前桥便是五丈高原。此地星阵清朗，双方后排皆能提前蓄力，切莫慢人一步。",
                                tip: "秋风星阵开场给双方后排 +1 蓄力，高速度后排谋士极占优势。"),
                terrain: .starlight
            )
        case .woodenOx:
            return Encounter(
                id: id, name: "破木牛道", caption: "获胜后，章末首领失去「八阵困龙」。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.zhaoyun, 1), (.liubei, 3), (.huatuo, 4)),
                strength: 0.91, reward: 16, threats: [.eightTrigrams],
                briefing: .init(speaker: .zhangliao,
                                line: "山谷间木牛流马昼夜不绝，正是八阵石垒的补给枢纽。截断此道，首领便再难结「八阵困龙」！",
                                tip: "分岔抉择：获胜将关闭五丈首领第 2 回合的「八阵困龙」。"),
                terrain: .starlight
            )
        case .watchFlags:
            return Encounter(
                id: id, name: "夺望楼旗", caption: "获胜后，章末首领失去「落星连袭」。",
                enemies: CampaignBook.enemies((.guanyu, 0), (.lvbu, 2), (.sunshangxiang, 3), (.zhugeliang, 5)),
                strength: 0.92, reward: 16, threats: [.starBarrage],
                briefing: .init(speaker: .diaochan,
                                line: "高台望楼上的星旗正是引动箭星齐发的号令。夺下望楼，决战时便不再有「落星连袭」！",
                                tip: "分岔抉择：获胜将关闭五丈首领第 3 回合的「落星连袭」。")
            )
        case .qishanStars:
            return Encounter(
                id: id, name: "祁山星阵", caption: "卧龙星阵已开，貂蝉与诸葛亮联手控场。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.xiahoudun, 1), (.zhaoyun, 2), (.diaochan, 3), (.zhugeliang, 4)),
                strength: 0.95, reward: 18,
                briefing: .init(speaker: .zhouyu,
                                line: "祁山高台七灯如星，貂蝉先手乱阵、诸葛亮随后借风。稳住前排防线，待我以烈焰反击！",
                                tip: "搭配「固守前阵」或「战鼓令」抢在敌方谋士前释放奥义。"),
                terrain: .starlight
            )
        case .eightFormations:
            return Encounter(
                id: id, name: "八阵演兵", caption: "决战前最后一道铁壁，群英齐聚八阵门前。",
                enemies: CampaignBook.enemies((.guanyu, 0), (.lvbu, 1), (.zhangliao, 2), (.caocao, 3), (.zhouyu, 5)),
                strength: 0.98, reward: 20, threats: [.ward],
                briefing: .init(speaker: .lvbu,
                                line: "闯过赤壁、官渡、剑门与夷陵，能站到八阵门前的皆是豪杰。拿出你的最强二星阵容吧！",
                                tip: "善用铜钱在阵前招募合成二星主力，并携带回春散或猛火油。"),
                terrain: .starlight
            )
        case .plainsBoss:
            return Encounter(
                id: id, name: "五丈主坛", caption: "终章大决战！诸葛亮坐镇秋风星坛，静候破阵之人。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.zhaoyun, 1), (.guanyu, 2), (.liubei, 3), (.zhugeliang, 4), (.huatuo, 5)),
                strength: 1.00, reward: 32, threats: [.eightTrigrams, .starBarrage],
                briefing: .init(speaker: .zhugeliang,
                                line: "五方征途至此终局。赤壁之风、官渡之盾、剑门之险、夷陵之火，尽化为今日五丈原上这一局！",
                                tip: "终章首领战！核对已封锁的招式，配齐军令、补给与阵营羁绊一举破阵！"),
                terrain: .starlight
            )
        default:
            preconditionFailure("Unrecognized late campaign encounter: \(id)")
        }
    }
}
