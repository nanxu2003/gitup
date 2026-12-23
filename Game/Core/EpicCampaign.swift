import Foundation

enum EpicCampaign {
    static func encounter(_ id: StageID) -> Encounter {
        switch id {
        // MARK: - Chapter 6: 虎牢关前 (hulao)
        case .sishuiPost:
            return Encounter(
                id: id, name: "汜水前哨", caption: "联军初抵汜水关外，先破西凉前锋稳住营盘。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.diaochan, 4), (.lusu, 5)),
                strength: 0.88, reward: 14,
                briefing: .init(speaker: .guanyu,
                                line: "汜水关外鼓角连天，西凉前锋已摆开拒马阵。先借关羽与张飞强破前哨，莫让敌军合围。",
                                tip: "前排双盾承伤，后排集中火力迅速击破中路前锋。")
            )
        case .xiliangCarts:
            return Encounter(
                id: id, name: "截西凉车", caption: "获胜后，章末首领失去「栈道落石」。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.xiahoudun, 2), (.zhanghe, 3), (.sunshangxiang, 5)),
                strength: 0.90, reward: 16, threats: [.rockfall],
                briefing: .init(speaker: .zhaoyun,
                                line: "山道上正运送大量礌石滚木往虎牢关！若今夜截毁西凉辎重车，虎牢决战便再无「栈道落石」！",
                                tip: "分岔抉择：获胜将永久关闭虎牢首领的「栈道落石」。"),
                terrain: .flanks
            )
        case .arrowTower:
            return Encounter(
                id: id, name: "拔关箭楼", caption: "获胜后，章末首领失去「烽台箭雨」。",
                enemies: CampaignBook.enemies((.guanyu, 1), (.zhangliao, 2), (.sunshangxiang, 4), (.diaochan, 5)),
                strength: 0.90, reward: 16, threats: [.barrage],
                briefing: .init(speaker: .sunshangxiang,
                                line: "关前木楼架满了连弩弓手。趁夜拔除箭楼，决战时我军后排便免受「烽台箭雨」迟滞！",
                                tip: "分岔抉择：获胜将永久关闭虎牢首领的「烽台箭雨」。")
            )
        case .hulaoFoot:
            return Encounter(
                id: id, name: "虎牢关下", caption: "雄关高耸，敌军借高坡居高临下压阵。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 1), (.zhangliao, 2), (.zhouyu, 4), (.lusu, 5)),
                strength: 0.94, reward: 18,
                briefing: .init(speaker: .liubei,
                                line: "已至虎牢雄关之下，敌军三前锋固守关门，后排又有谋士压阵。切记善用军令与阵营羁绊。",
                                tip: "善用蜀汉或东吴羁绊，配合破甲或灼烧迅速撕开前排。"),
                terrain: .flanks
            )
        case .flyingGeneral:
            return Encounter(
                id: id, name: "飞将阵前", caption: "吕布亲率铁骑出关搦战，锋芒极盛。",
                enemies: CampaignBook.enemies((.lvbu, 1), (.zhaoyun, 2), (.diaochan, 3), (.zhanghe, 4), (.huatuo, 5)),
                strength: 0.97, reward: 20, threats: [.ward],
                briefing: .init(speaker: .zhangfei,
                                line: "三姓家奴竟敢亲自出关叫阵！俺老张顶在中路接他画戟，兄弟们从两翼抄他后排！",
                                tip: "吕布中路爆发极强，用高护盾前排对位并尽快点杀后排华佗。")
            )
        case .hulaoBoss:
            return Encounter(
                id: id, name: "虎牢决战", caption: "吕布横戟关前，联军三英齐出决胜负！",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.lvbu, 1), (.zhangliao, 2), (.diaochan, 3), (.caocao, 5)),
                strength: 1.00, reward: 28, threats: [.rockfall, .barrage],
                briefing: .init(speaker: .lvbu,
                                line: "十八路诸侯又如何？今日虎牢关前，赤兔所指之处，谁敢与我方天画戟一战！",
                                tip: "章末首领战！查看分岔已封锁的招式，针对余下一招调整站位与补给。"),
                terrain: .flanks
            )

        // MARK: - Chapter 7: 长坂突围 (changban)
        case .dangyangBridge:
            return Encounter(
                id: id, name: "当阳渡桥", caption: "长坂烟尘四起，先在木桥稳住撤退阵脚。",
                enemies: CampaignBook.enemies((.zhangliao, 0), (.xiahoudun, 1), (.sunshangxiang, 4), (.zhanghe, 5)),
                strength: 0.88, reward: 14,
                briefing: .init(speaker: .zhaoyun,
                                line: "曹军轻骑追至当阳桥头！请主公放心，子龙定当杀穿重围，护全军渡桥！",
                                tip: "赵云具备高机动与突击能力，配张飞守桥十分稳健。")
            )
        case .rearGuard:
            return Encounter(
                id: id, name: "断后破骑", caption: "获胜后，章末首领失去「背岭奇袭」。",
                enemies: CampaignBook.enemies((.zhangliao, 0), (.zhaoyun, 2), (.diaochan, 3), (.zhanghe, 5)),
                strength: 0.91, reward: 16, threats: [.raid],
                briefing: .init(speaker: .zhangfei,
                                line: "曹军虎豹骑正绕向侧翼企图偷袭后排！先截住这支绕后轻骑，决战便再无「背岭奇袭」！",
                                tip: "分岔抉择：获胜将永久关闭长坂首领的「背岭奇袭」。")
            )
        case .riverBoats:
            return Encounter(
                id: id, name: "护民夺舟", caption: "获胜后，章末首领失去「水寨增援」。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.guanyu, 1), (.lusu, 4), (.zhouyu, 5)),
                strength: 0.91, reward: 16, threats: [.reserve],
                briefing: .init(speaker: .liubei,
                                line: "汉津渡口尚有敌军快船准备运兵增援。先夺渡舟护送百姓，决战时曹军便无「水寨增援」！",
                                tip: "分岔抉择：获胜将永久关闭长坂首领的「水寨增援」。")
            )
        case .changbanSlope:
            return Encounter(
                id: id, name: "长坂坡道", caption: "尘土蔽日，敌军重盾配双谋步步紧逼。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 1), (.zhangliao, 2), (.caocao, 3), (.lusu, 5)),
                strength: 0.94, reward: 18,
                briefing: .init(speaker: .zhugeliang,
                                line: "长坂坡地势开阔，敌军前排厚重而曹操居后号令。以群伤或灼烧削弱全军防线最为奏效。",
                                tip: "周瑜与诸葛亮的群伤组合能快速压低敌方全体血线。")
            )
        case .qinggangCharge:
            return Encounter(
                id: id, name: "青釭冲阵", caption: "曹军虎将结阵拦路，突围就在眼前。",
                enemies: CampaignBook.enemies((.lvbu, 0), (.xiahoudun, 1), (.zhanghe, 2), (.sunshangxiang, 3), (.huatuo, 4)),
                strength: 0.97, reward: 20, threats: [.columnFire],
                briefing: .init(speaker: .zhaoyun,
                                line: "七进七出唯此一战！敌阵虽密，却留有边路破绽，随我一鼓作气杀向汉津！",
                                tip: "注意避开第 2 回合中列灼烧，优先集火击倒后排华佗。")
            )
        case .changbanBoss:
            return Encounter(
                id: id, name: "汉津决阵", caption: "曹操亲率追兵合围汉津，突围终战打响！",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.zhanghe, 2), (.caocao, 4), (.diaochan, 5)),
                strength: 1.00, reward: 29, threats: [.raid, .reserve],
                briefing: .init(speaker: .caocao,
                                line: "长坂坡上竟真有一员常山虎将！既至汉津渡口，便让我看看你们能否从我大军铁壁中突围！",
                                tip: "若「背岭奇袭」仍在，务必确保后排核心同列有前锋掩护。")
            )

        // MARK: - Chapter 8: 汉中定鼎 (hanzhong)
        case .yangpingGate:
            return Encounter(
                id: id, name: "阳平关口", caption: "秦岭古道云深雾重，先夺阳平外关。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhanghe, 1), (.diaochan, 3), (.lusu, 5)),
                strength: 0.89, reward: 15,
                briefing: .init(speaker: .zhugeliang,
                                line: "汉中乃益州咽喉，阳平关更是入汉中第一险隘。借高坡风势稳推中路即可。",
                                tip: "山谷强风会影响后排与中路站位，留意敌方阵型。"),
                terrain: .flanks
            )
        case .micanGranary:
            return Encounter(
                id: id, name: "夜袭米仓", caption: "获胜后，章末首领失去「营墙补盾」。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.xiahoudun, 1), (.caocao, 4), (.huatuo, 5)),
                strength: 0.92, reward: 17, threats: [.ward],
                briefing: .init(speaker: .zhaoyun,
                                line: "北山米仓堆积如山，正是曹军筑垒修墙之本。烧毁米仓，定军决战便再无「营墙补盾」！",
                                tip: "分岔抉择：获胜将永久关闭汉中首领的「营墙补盾」。")
            )
        case .dingjunPeak:
            return Encounter(
                id: id, name: "抢占定军", caption: "获胜后，章末首领失去「栈道落石」。",
                enemies: CampaignBook.enemies((.zhangliao, 0), (.zhanghe, 2), (.sunshangxiang, 3), (.zhouyu, 4)),
                strength: 0.92, reward: 17, threats: [.rockfall],
                briefing: .init(speaker: .guanyu,
                                line: "先登定军山巅占住制高点，敌军便再难居高滚石！破此一关，决战必失「栈道落石」！",
                                tip: "分岔抉择：获胜将永久关闭汉中首领的「栈道落石」。"),
                terrain: .flanks
            )
        case .hanshuiBack:
            return Encounter(
                id: id, name: "汉水背阵", caption: "背水结营诱敌深入，考验前排承压与续航。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.lvbu, 2), (.lusu, 4), (.diaochan, 5)),
                strength: 0.95, reward: 19,
                briefing: .init(speaker: .zhaoyun,
                                line: "汉水之畔敌众我寡，先守住前两回合猛攻，待我军奥义蓄满便可一举反扑！",
                                tip: "携带「护阵符」或「回春散」稳住前排血线。")
            )
        case .xieguAmbush:
            return Encounter(
                id: id, name: "斜谷伏兵", caption: "斜谷幽深，敌军双弓配重盾封锁退路。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.guanyu, 1), (.zhanghe, 2), (.sunshangxiang, 3), (.zhugeliang, 5)),
                strength: 0.98, reward: 21, threats: [.barrage],
                briefing: .init(speaker: .liubei,
                                line: "斜谷道窄，箭雨频发。用高星前锋顶开缺口，切莫让后排久陷迟滞。",
                                tip: "装备「惊风铃」或上阵华佗可及时解除迟滞。"),
                terrain: .flanks
            )
        case .hanzhongBoss:
            return Encounter(
                id: id, name: "定军决战", caption: "定军山头金鼓齐鸣，汉中归属在此一战！",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.zhanghe, 2), (.caocao, 3), (.sunshangxiang, 4), (.huatuo, 5)),
                strength: 1.00, reward: 30, threats: [.ward, .rockfall],
                briefing: .init(speaker: .xiahoudun,
                                line: "汉中之地岂容轻让！全军依定军山势结阵，且看你们如何破我魏军铁壁！",
                                tip: "核对敌情中仍生效的首领招式，针对性避开中列或强攻破盾。"),
                terrain: .flanks
            )

        // MARK: - Chapter 9: 樊城水计 (fancheng)
        case .xiangyangOut:
            return Encounter(
                id: id, name: "襄阳外围", caption: "汉水秋汛将至，先肃清襄樊外围巡营。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 2), (.sunshangxiang, 3), (.lusu, 5)),
                strength: 0.89, reward: 15,
                briefing: .init(speaker: .guanyu,
                                line: "秋雨连绵，汉水水位日涨。先扫清襄阳外围斥候，为水淹七军做好准备。",
                                tip: "多观察敌方各列兵力，集中两列优势兵力逐个击破。")
            )
        case .floodDike:
            return Encounter(
                id: id, name: "掘堤引水", caption: "获胜后，章末首领失去「列火」。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.guanyu, 1), (.zhouyu, 4), (.luxun, 5)),
                strength: 0.92, reward: 17, threats: [.columnFire],
                briefing: .init(speaker: .zhugeliang,
                                line: "掘开北堤引汉水灌营，敌军干柴火具尽数浸湿，决战时便再无法施展「列火」！",
                                tip: "分岔抉择：获胜将永久关闭樊城首领的「列火」。")
            )
        case .ferryCut:
            return Encounter(
                id: id, name: "断援截渡", caption: "获胜后，章末首领失去「水寨增援」。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhanghe, 2), (.diaochan, 3), (.caocao, 5)),
                strength: 0.92, reward: 17, threats: [.reserve],
                briefing: .init(speaker: .guanyu,
                                line: "截断汉水南岸援军渡船，樊城便成孤城一座，决战时再无「水寨增援」！",
                                tip: "分岔抉择：获胜将永久关闭樊城首领的「水寨增援」。")
            )
        case .sevenArmies:
            return Encounter(
                id: id, name: "七军水营", caption: "洪水漫营，敌军残部依托高台顽抗。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.zhanghe, 2), (.lusu, 4), (.huatuo, 5)),
                strength: 0.95, reward: 19,
                briefing: .init(speaker: .guanyu,
                                line: "七军已乱，唯高台主营尚存战意。趁其立足未稳，一鼓作气攻破水营！",
                                tip: "敌方后排双续航，优先高爆发集火或带「猛火油」。")
            )
        case .moonBlade:
            return Encounter(
                id: id, name: "偃月锁江", caption: "吴魏精锐夹击江口，双翼压力陡增。",
                enemies: CampaignBook.enemies((.guanyu, 0), (.lvbu, 1), (.zhaoyun, 2), (.zhouyu, 3), (.luxun, 5)),
                strength: 0.98, reward: 21, threats: [.wildfireSpread],
                briefing: .init(speaker: .lusu,
                                line: "江口火船与重甲齐至，稳住阵脚、切勿让灼烧拖垮前排。",
                                tip: "携带「惊风铃」或上阵华佗可轻松化解连营灼烧。"),
                terrain: .wildfire
            )
        case .fanchengBoss:
            return Encounter(
                id: id, name: "樊城决战", caption: "汉水涛声震天，樊城城下展开水陆总决战！",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.guanyu, 2), (.zhouyu, 4), (.luxun, 5)),
                strength: 1.00, reward: 30, threats: [.columnFire, .reserve],
                briefing: .init(speaker: .zhangliao,
                                line: "威震华夏又如何？樊城坚壁在此，今日便与君分个水陆高下！",
                                tip: "确认已被解除的首领招式，把二星主力排在最有利对位列。")
            )

        // MARK: - Chapter 10: 合肥惊雷 (hefei)
        case .xiaoyaoNorth:
            return Encounter(
                id: id, name: "逍遥津北", caption: "晨雾未散，逍遥津北岸已闻铁蹄轰鸣。",
                enemies: CampaignBook.enemies((.zhangliao, 0), (.xiahoudun, 1), (.sunshangxiang, 4), (.diaochan, 5)),
                strength: 0.90, reward: 16,
                briefing: .init(speaker: .zhouyu,
                                line: "合肥乃江淮锁钥，张辽素善奇袭。切不可轻敌，先肃清逍遥津北岸暗哨。",
                                tip: "保持前后排同列掩护，防备敌军轻骑直切后排。")
            )
        case .breakBridge:
            return Encounter(
                id: id, name: "毁桥断骑", caption: "获胜后，章末首领失去「背岭奇袭」。",
                enemies: CampaignBook.enemies((.zhangliao, 0), (.zhanghe, 2), (.zhaoyun, 1), (.diaochan, 4)),
                strength: 0.92, reward: 18, threats: [.raid],
                briefing: .init(speaker: .luxun,
                                line: "拆毁小师桥断其绕后骑道，张辽决战时便施展不出「背岭奇袭」！",
                                tip: "分岔抉择：获胜将永久关闭合肥首领的「背岭奇袭」。")
            )
        case .burnBanners:
            return Encounter(
                id: id, name: "袭营烧旗", caption: "获胜后，章末首领失去「烽台箭雨」。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.guanyu, 2), (.sunshangxiang, 3), (.caocao, 5)),
                strength: 0.92, reward: 18, threats: [.barrage],
                briefing: .init(speaker: .sunshangxiang,
                                line: "夜袭合肥外营烧毁传令旗鼓，城头弓弩手便无法齐射「烽台箭雨」！",
                                tip: "分岔抉择：获胜将永久关闭合肥首领的「烽台箭雨」。")
            )
        case .ruxuFort:
            return Encounter(
                id: id, name: "濡须坞口", caption: "江淮要塞重兵云集，攻防节奏极快。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.zhangliao, 1), (.xiahoudun, 2), (.zhouyu, 3), (.lusu, 5)),
                strength: 0.96, reward: 20,
                briefing: .init(speaker: .lusu,
                                line: "濡须坞乃水陆交汇重地，敌军前排厚重而中后排火力密集，需步步为营。",
                                tip: "活用「稳阵续气」与群疗保障持久战优势。")
            )
        case .ironCavalry:
            return Encounter(
                id: id, name: "铁骑突阵", caption: "八百轻骑如惊雷突进，考验阵型厚度。",
                enemies: CampaignBook.enemies((.lvbu, 0), (.zhangliao, 1), (.zhanghe, 2), (.caocao, 4), (.diaochan, 5)),
                strength: 0.98, reward: 22, threats: [.ward],
                briefing: .init(speaker: .zhangfei,
                                line: "来得好！张辽铁骑虽猛，撞上俺老张的盾阵也得崩掉两颗牙！",
                                tip: "前排尽量摆满三员硬汉，防止敌军穿列撕裂阵型。")
            )
        case .hefeiBoss:
            return Encounter(
                id: id, name: "合肥决战", caption: "张辽威震逍遥津，江淮第一猛将正面迎敌！",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.zhanghe, 2), (.caocao, 3), (.sunshangxiang, 4), (.diaochan, 5)),
                strength: 1.00, reward: 31, threats: [.raid, .barrage],
                briefing: .init(speaker: .zhangliao,
                                line: "合肥城下岂容大军轻越？八百铁骑今日再震逍遥津，看招！",
                                tip: "注意前锋掩护后排，针对余下首领技能配好补给与军令。")
            )

        // MARK: - Chapter 11: 南中平蛮 (nanzhong)
        case .lushuiFerry:
            return Encounter(
                id: id, name: "泸水渡津", caption: "五月渡泸瘴雾迷漫，先破南岸先锋。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.zhaoyun, 1), (.luxun, 4), (.huatuo, 5)),
                strength: 0.90, reward: 16,
                briefing: .init(speaker: .zhugeliang,
                                line: "南中密林炎热燥烈，五月渡泸须防林火与瘴气。先稳住泸水南岸渡口。",
                                tip: "焦林燥风会在第 2 回合灼烧后排，带华佗或惊风铃十分克制。"),
                terrain: .wildfire
            )
        case .rattanArmor:
            return Encounter(
                id: id, name: "破藤甲阵", caption: "获胜后，章末首领失去「连营炽焰」。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 1), (.zhouyu, 3), (.luxun, 5)),
                strength: 0.93, reward: 18, threats: [.wildfireSpread],
                briefing: .init(speaker: .zhugeliang,
                                line: "藤甲油浸最怕火星，却也藏着引火油脂。先破藤甲油营，决战便断其「连营炽焰」！",
                                tip: "分岔抉择：获胜将永久关闭南中首领的「连营炽焰」。"),
                terrain: .wildfire
            )
        case .springValley:
            return Encounter(
                id: id, name: "绝毒泉口", caption: "获胜后，章末首领失去「密林伏击」。",
                enemies: CampaignBook.enemies((.guanyu, 0), (.zhanghe, 2), (.diaochan, 3), (.sunshangxiang, 5)),
                strength: 0.93, reward: 18, threats: [.forestAmbush],
                briefing: .init(speaker: .huatuo,
                                line: "密谷泉口正是蛮军伏兵藏身处。封住谷口并清瘴，决战时便不再有「密林伏击」！",
                                tip: "分岔抉择：获胜将永久关闭南中首领的「密林伏击」。")
            )
        case .serpentGorge:
            return Encounter(
                id: id, name: "盘蛇密谷", caption: "山路盘曲如蛇，敌军火攻与突袭交错。",
                enemies: CampaignBook.enemies((.lvbu, 0), (.xiahoudun, 1), (.zhaoyun, 2), (.zhouyu, 4), (.luxun, 5)),
                strength: 0.96, reward: 20,
                briefing: .init(speaker: .zhaoyun,
                                line: "盘蛇谷内火势易起，快速斩断敌方后排火攻谋士乃致胜关键。",
                                tip: "穿列输出或高爆发主力可快速清除敌后谋士。"),
                terrain: .wildfire
            )
        case .sevenCaptures:
            return Encounter(
                id: id, name: "七擒阵眼", caption: "攻心为上，破此阵眼便可直入银坑洞。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.guanyu, 1), (.zhangliao, 2), (.zhugeliang, 3), (.huatuo, 4)),
                strength: 0.98, reward: 22, threats: [.eightTrigrams],
                briefing: .init(speaker: .zhugeliang,
                                line: "七擒七纵旨在攻心。敌阵已借山石布成护盾阵眼，稳扎稳打逐列击破即可。",
                                tip: "第 2 回合敌阵会获护盾，可配「猛火油」破盾提速。")
            )
        case .nanzhongBoss:
            return Encounter(
                id: id, name: "银坑决战", caption: "南中总坛火光冲天，平定南疆在此一役！",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.lvbu, 1), (.xiahoudun, 2), (.zhouyu, 3), (.luxun, 4), (.huatuo, 5)),
                strength: 1.00, reward: 32, threats: [.wildfireSpread, .forestAmbush],
                briefing: .init(speaker: .luxun,
                                line: "山高林密、星火燎原！闯过七擒之局来到银坑洞前，让我见识你的真本事！",
                                tip: "核对分岔解除的招式，配好续航与净化稳取胜局。"),
                terrain: .wildfire
            )

        // MARK: - Chapter 12: 洛阳定天 (luoyang)
        case .hanguPass:
            return Encounter(
                id: id, name: "函谷前关", caption: "兵临中原腹地，星阵之光映照函谷雄关。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.caocao, 4), (.zhugeliang, 5)),
                strength: 0.91, reward: 18,
                briefing: .init(speaker: .liubei,
                                line: "历经十一卷烽火，大军终于兵临函谷关下！前方星阵初开，切记抢占先手。",
                                tip: "秋风星阵开场给双方后排 +1 蓄力，高速度谋士先手优势巨大。"),
                terrain: .starlight
            )
        case .luoSupply:
            return Encounter(
                id: id, name: "断洛阳粮", caption: "获胜后，章末首领失去「八阵困龙」。",
                enemies: CampaignBook.enemies((.zhangfei, 0), (.guanyu, 1), (.lusu, 3), (.huatuo, 5)),
                strength: 0.94, reward: 20, threats: [.eightTrigrams],
                briefing: .init(speaker: .zhugeliang,
                                line: "截断洛阳城外粮道辎重，皇城守军便再难维系「八阵困龙」大阵！",
                                tip: "分岔抉择：获胜将永久关闭洛阳终局的「八阵困龙」。"),
                terrain: .starlight
            )
        case .palaceStars:
            return Encounter(
                id: id, name: "破星坛旗", caption: "获胜后，章末首领失去「落星连袭」。",
                enemies: CampaignBook.enemies((.lvbu, 0), (.zhaoyun, 2), (.sunshangxiang, 3), (.zhouyu, 5)),
                strength: 0.94, reward: 20, threats: [.starBarrage],
                briefing: .init(speaker: .diaochan,
                                line: "皇城外坛高悬七星令旗，夺下此旗，决战时便能彻底熄灭「落星连袭」！",
                                tip: "分岔抉择：获胜将永久关闭洛阳终局的「落星连袭」。"),
                terrain: .starlight
            )
        case .jinyongFort:
            return Encounter(
                id: id, name: "金墉古垒", caption: "中原最后一道坚城，群雄精锐齐守城门。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangliao, 1), (.zhanghe, 2), (.caocao, 3), (.diaochan, 5)),
                strength: 0.97, reward: 22,
                briefing: .init(speaker: .guanyu,
                                line: "金墉城厚墙高，魏国精锐尽出。唯有二星主力配阵营羁绊方可摧枯拉朽！",
                                tip: "优先把主力前锋与输出合至二星，并选好战前军令。"),
                terrain: .starlight
            )
        case .imperialArray:
            return Encounter(
                id: id, name: "天子仪阵", caption: "洛阳宫门大开，名将云集共迎终章检验。",
                enemies: CampaignBook.enemies((.guanyu, 0), (.lvbu, 1), (.zhaoyun, 2), (.zhouyu, 3), (.zhugeliang, 5)),
                strength: 0.99, reward: 25, threats: [.ward],
                briefing: .init(speaker: .caocao,
                                line: "能走完十二卷征途立于洛阳宫门前，天下英雄屈指可数！接下这最后一阵考验吧！",
                                tip: "合理搭配补给与阵型对位，为最终大决战留足状态。"),
                terrain: .starlight
            )
        case .luoyangBoss:
            return Encounter(
                id: id, name: "洛阳终局", caption: "十二卷全境大决战！天下群雄共证小旗定鼎！",
                enemies: CampaignBook.enemies((.lvbu, 0), (.zhangliao, 1), (.zhaoyun, 2), (.caocao, 3), (.zhugeliang, 4), (.zhouyu, 5)),
                strength: 0.92, reward: 40, threats: [.eightTrigrams, .starBarrage],
                briefing: .init(speaker: .caocao,
                                line: "赤壁至洛阳，八十关风云尽汇于此！今日洛阳城下，且看谁能以小旗定天下！",
                                tip: "终极大决战！检查已封锁的招式，配齐最强二星阵容与补给一举登顶！"),
                terrain: .starlight
            )

        // MARK: - Additional Hero Drills (Drills 6–8 -> Total 80 Stages!)
        case .burstDrill:
            return Encounter(
                id: id, name: "破盾速决", caption: "集中爆发与灼烧，在五回合内粉碎双盾防线。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 1), (.lusu, 4)),
                strength: 0.84, reward: 10,
                objective: .fast(5),
                trialTeam: CampaignBook.enemies((.lvbu, 1), (.zhaoyun, 0), (.zhouyu, 4), (.sunshangxiang, 3)),
                briefing: .init(speaker: .zhaoyun,
                                line: "演武第六课：破盾速决！把吕布与赵云对准敌方主盾，配合周瑜灼烧，五回合内结束战斗！",
                                tip: "集中火力先打穿一列，避免伤害分散拖长回合。")
            )
        case .sustainDrill:
            return Encounter(
                id: id, name: "铁壁双翼", caption: "合理分摊承伤，确保左、右两列均有我军存活。",
                enemies: CampaignBook.enemies((.zhangliao, 0), (.zhanghe, 2), (.diaochan, 4)),
                strength: 0.78, reward: 10,
                objective: .flank,
                trialTeam: CampaignBook.enemies((.zhangfei, 0), (.guanyu, 2), (.liubei, 3), (.huatuo, 5)),
                briefing: .init(speaker: .guanyu,
                                line: "演武第七课：铁壁双翼！左右两列由张飞与云长分守，刘备与华佗居后续航，寸土不让！",
                                tip: "保持左右两列前锋稳健，胜利时左右两列皆须有存活友军。")
            )
        case .stormDrill:
            return Encounter(
                id: id, name: "雷火齐发", caption: "借周瑜赤焰与诸葛亮东风，完成高难度奥义连携。",
                enemies: CampaignBook.enemies((.xiahoudun, 0), (.zhangfei, 1), (.caocao, 2), (.huatuo, 4)),
                strength: 0.88, reward: 12,
                objective: .combo,
                trialTeam: CampaignBook.enemies((.zhangfei, 1), (.zhaoyun, 0), (.zhouyu, 3), (.zhugeliang, 4)),
                briefing: .init(speaker: .zhouyu,
                                line: "演武终课：雷火齐发！护住后排双谋，待我火烧连营后，孔明立刻借东风席卷全场！",
                                tip: "确保周瑜与诸葛亮安全站位，触发灼烧后接「借东风」即可达成。")
            )

        default:
            preconditionFailure("Unrecognized epic campaign encounter: \(id)")
        }
    }
}
