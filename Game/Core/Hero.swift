import Foundation

enum Faction: String, CaseIterable, Codable {
    case shu = "蜀", wei = "魏", wu = "吴", qun = "群"

    var badgeName: String {
        switch self {
        case .shu: "同仇"
        case .wei: "铁律"
        case .wu: "借风"
        case .qun: "奇锋"
        }
    }

    var synergy: String {
        switch self {
        case .shu: "同仇 · 蜀将在开场获得护盾"
        case .wei: "铁律 · 魏将受到的伤害降低"
        case .wu: "借风 · 吴将首回合结束额外蓄力"
        case .qun: "奇锋 · 群雄攻击提高"
        }
    }

    var crestAsset: String {
        switch self {
        case .shu: "crest_shu"
        case .wei: "crest_wei"
        case .wu: "crest_wu"
        case .qun: "crest_qun"
        }
    }
}

enum Role: String, CaseIterable, Codable {
    case guarder = "护卫", striker = "强攻", strategist = "谋士", support = "援护"

    var tip: String {
        switch self {
        case .guarder: "宜居前排，承伤护阵"
        case .striker: "高额爆发，撕裂敌阵"
        case .strategist: "控场群伤，决胜奇谋"
        case .support: "疗伤增盾，稳固全军"
        }
    }
}

enum HeroRarity: String, Codable, CaseIterable {
    case sp = "S+"
    case a = "A"
    case b = "B"

    var stars: Int {
        switch self {
        case .sp: 5
        case .a: 4
        case .b: 3
        }
    }

    var title: String {
        switch self {
        case .sp: "圣灵"
        case .a: "名将"
        case .b: "良将"
        }
    }

    var frameAsset: String {
        switch self {
        case .sp: "frame_rarity_sp"
        case .a: "frame_rarity_a"
        case .b: "frame_rarity_b"
        }
    }

    var duplicateCoins: Int {
        switch self {
        case .sp: 2
        case .a: 1
        case .b: 0
        }
    }
}

enum HeroID: String, Codable, CaseIterable, Identifiable {
    case liubei, guanyu, zhangfei, zhugeliang, caocao, xiahoudun, zhangliao, sunshangxiang, zhouyu, lusu, lvbu, diaochan
    case zhaoyun, zhanghe, luxun, huatuo
    var id: Self { self }

    var rarity: HeroRarity {
        switch self {
        case .lvbu, .guanyu, .zhugeliang, .zhouyu, .zhaoyun, .caocao:
            return .sp
        case .zhangliao, .luxun, .huatuo, .diaochan, .zhanghe:
            return .a
        case .liubei, .zhangfei, .xiahoudun, .sunshangxiang, .lusu:
            return .b
        }
    }
}

struct Hero {
    let name: String
    let title: String
    let faction: Faction
    let role: Role
    let hp: Int
    let attack: Int
    let speed: Int
    let price: Int
    let skill: String
    let effect: String
    let quote: String
    let story: String
    let unlock: String
    let partners: [HeroID]
}

extension HeroID {
    var info: Hero {
        switch self {
        case .liubei:
            Hero(name: "刘备", title: "仁德汉主", faction: .shu, role: .support, hp: 142, attack: 24, speed: 23, price: 4,
                 skill: "仁心相援", effect: "回复生命比例最低的友军 56 点生命，并授予 14 点护盾。",
                 quote: "「军中无小事，先顾袍泽安危。」",
                 story: "行军经过桃林，他先把干粮分给了守桥人。每逢恶战前夜，他总在营火旁替伤兵换药，因此麾下士卒虽遇强敌也不肯轻退一步。",
                 unlock: "初始拥有", partners: [.zhangfei, .guanyu])
        case .guanyu:
            Hero(name: "关羽", title: "青龙武圣", faction: .shu, role: .striker, hp: 168, attack: 36, speed: 31, price: 6,
                 skill: "青龙横扫", effect: "对敌方存活前排造成 135% 攻击伤害。",
                 quote: "「青龙偃月所向，前阵岂能久守！」",
                 story: "披一袭青袍，渡口的旗子随他的长刀一同迎风。三军未动，刀锋已先震慑敌方前排，常在两三个回合内替全队撕开缺口。",
                 unlock: "通关白马渡口", partners: [.liubei, .zhangfei])
        case .zhangfei:
            Hero(name: "张飞", title: "当阳猛将", faction: .shu, role: .guarder, hp: 212, attack: 29, speed: 24, price: 4,
                 skill: "当阳护阵", effect: "为己方后排全员授予 36 点护盾。",
                 quote: "「有俺老张在桥头，谁敢伤后军分毫！」",
                 story: "嗓门压过渡口的鼓声，却记得为每个新兵留一碗热汤。列阵中路时如铜墙铁壁，一声大喝便能替脆弱的后排撑起厚重护盾。",
                 unlock: "初始拥有", partners: [.sunshangxiang, .liubei])
        case .zhugeliang:
            Hero(name: "诸葛亮", title: "卧龙军师", faction: .shu, role: .strategist, hp: 134, attack: 34, speed: 34, price: 7,
                 skill: "借东风", effect: "对敌方全体造成 75% 攻击伤害。",
                 quote: "「江风已至，且看东风破连营！」",
                 story: "江面起雾前，他已经在木简上画好了三条航路。羽扇轻摇间洞察天时与风向，若配合灼烧火势更能打出令敌阵崩溃的奇谋连击。",
                 unlock: "完成赤壁夜渡", partners: [.zhouyu, .guanyu])
        case .caocao:
            Hero(name: "曹操", title: "北岸魏武", faction: .wei, role: .support, hp: 154, attack: 30, speed: 27, price: 5,
                 skill: "鼓行北岸", effect: "所有友军获得 9 点攻击及 12 点护盾。",
                 quote: "「三军听我号令，齐头并进！」",
                 story: "看着北岸营火连成一线，他敲了敲案上的行军图。善于统筹全局，一声令下便能让全队攻守兼备，越战越勇。",
                 unlock: "首次通关官渡烽烟", partners: [.zhangliao, .xiahoudun])
        case .xiahoudun:
            Hero(name: "夏侯惇", title: "独目悍将", faction: .wei, role: .guarder, hp: 200, attack: 31, speed: 22, price: 5,
                 skill: "守戟还锋", effect: "自身获得 48 点护盾，并对面前敌人还击。",
                 quote: "「这点轻伤算什么，吃我一戟！」",
                 story: "他把破旧的护腕系紧，独自站在船板最前端。哪怕箭矢如雨，也只管稳稳立盾反击，是魏阵最令人安心的前锋支柱。",
                 unlock: "初始拥有", partners: [.caocao, .zhangliao])
        case .zhangliao:
            Hero(name: "张辽", title: "奇袭先锋", faction: .wei, role: .striker, hp: 165, attack: 34, speed: 38, price: 6,
                 skill: "夜渡惊旗", effect: "连续两次攻击敌方生命最低的存活武将。",
                 quote: "「趁夜色未散，直取敌阵薄弱处！」",
                 story: "夜色刚沉，他便从芦苇间找到了敌阵最安静的一列。身法极快，专挑残血目标连斩两次，令敌方援护来不及施救。",
                 unlock: "通关第二章岗哨", partners: [.caocao, .diaochan])
        case .sunshangxiang:
            Hero(name: "孙尚香", title: "江东枭姬", faction: .wu, role: .striker, hp: 129, attack: 35, speed: 37, price: 4,
                 skill: "羽箭穿云", effect: "优先攻击敌方生命最低的后排，造成 185% 攻击伤害。",
                 quote: "「躲在后排也别想逃过我的羽箭！」",
                 story: "弓弦一响，江上的闲谈就突然安静下来。她最擅长越过敌方重甲前排，一箭精准点杀藏在阵后的谋士与弓手。",
                 unlock: "初始拥有", partners: [.zhouyu, .zhangfei])
        case .zhouyu:
            Hero(name: "周瑜", title: "赤壁都督", faction: .wu, role: .strategist, hp: 153, attack: 37, speed: 35, price: 7,
                 skill: "赤焰连舟", effect: "攻击当前目标所在的整列，并施加两轮灼烧。",
                 quote: "「烈焰随江风而起，整列皆化火海！」",
                 story: "他用扇柄拨了拨灯芯，等江风从船缝钻过。谈笑间火船齐发，既能穿透整列敌阵，又能以持久灼烧压制高盾守将。",
                 unlock: "首次通关赤壁夜渡", partners: [.zhugeliang, .lusu])
        case .lusu:
            Hero(name: "鲁肃", title: "同舟良谋", faction: .wu, role: .support, hp: 147, attack: 22, speed: 26, price: 4,
                 skill: "同舟济渡", effect: "全队回复 22 点生命，生命比例最低者额外获得护盾。",
                 quote: "「大局为重，先稳住全军气力。」",
                 story: "无论渡口姓谁，他总会先问船上的人吃过饭没有。在拉锯战中持续为全军回血护盾，是吴阵续航与蓄力的幕后功臣。",
                 unlock: "初始拥有", partners: [.zhouyu, .sunshangxiang])
        case .lvbu:
            Hero(name: "吕布", title: "无双飞将", faction: .qun, role: .striker, hp: 187, attack: 41, speed: 33, price: 7,
                 skill: "辕门重击", effect: "对当前敌人造成 210% 攻击伤害。",
                 quote: "「画戟之下，何人敢接我一击！」",
                 story: "双翎越过营门时，守旗人都忍不住踮脚张望。凭着无人能及的正面爆发力，一记辕门重击往往足以直接击溃敌方主坦。",
                 unlock: "通关第二章营门", partners: [.diaochan, .guanyu])
        case .diaochan:
            Hero(name: "貂蝉", title: "闭月奇谋", faction: .qun, role: .strategist, hp: 132, attack: 30, speed: 40, price: 5,
                 skill: "回雪乱阵", effect: "令生命最低的敌人在下次行动时失去一次出手机会。",
                 quote: "「铜铃轻摇，敌阵节奏已乱。」",
                 story: "傍晚的帘幕一卷，院里几枚铜铃摇成了不同的节奏。全场最快出手速度搭配精准断招，常能在关键回合瓦解敌方核心爆发。",
                 unlock: "初始拥有", partners: [.lvbu, .zhangliao])
        case .zhaoyun:
            Hero(name: "赵云", title: "白骑龙胆", faction: .shu, role: .striker, hp: 172, attack: 37, speed: 39, price: 6,
                 skill: "照胆穿阵", effect: "跃击敌方同列后排，造成 160% 攻击伤害。同列后排空置时，攻击当前目标。",
                 quote: "「阵门虽窄，一骑足矣。」",
                 story: "峡中转马不易，赵云教士卒把队伍拆作三股。敌旗还未调转，他已从缝隙里看见了守军的后阵。",
                 unlock: "通关入蜀栈道", partners: [.zhangfei, .liubei])
        case .zhanghe:
            Hero(name: "张郃", title: "飞羽巧将", faction: .wei, role: .strategist, hp: 155, attack: 32, speed: 36, price: 6,
                 skill: "分锋迟敌", effect: "击中敌方目标所在整列，造成 95% 攻击伤害，并令存活目标迟滞两轮。",
                 quote: "「看清风向，再换锋线。」",
                 story: "在陡坡上争快只会失足。张郃用三面小旗引开探骑，带领主队悄悄折回横岭。",
                 unlock: "通关剑门天关", partners: [.caocao, .xiahoudun])
        case .luxun:
            Hero(name: "陆逊", title: "青简火谋", faction: .wu, role: .strategist, hp: 138, attack: 34, speed: 32, price: 6,
                 skill: "燎原接势", effect: "引爆所有灼烧中的敌人，造成 115% 攻击伤害。若没有灼烧目标，则进攻当前目标并点燃两轮。",
                 quote: "「火候到了，自然借势而起。」",
                 story: "年轻的陆逊习惯观察火光和旗帜，他会等前锋第一次点燃敌阵，才亮出袖里的最后一枚火令。",
                 unlock: "通关横岭营门", partners: [.zhouyu, .lusu])
        case .huatuo:
            Hero(name: "华佗", title: "行囊神医", faction: .qun, role: .support, hp: 150, attack: 23, speed: 30, price: 5,
                 skill: "祛疾回春", effect: "优先选择受负面状态影响的友军，清除灼烧、迟滞和乱阵，并回复 46 点生命。",
                 quote: "「药要对症，别急着用完。」",
                 story: "山雾里最先到的往往是一声药铃。华佗沿途照料负伤的旅人，也带来山道清毒解困的方子。",
                 unlock: "通关青松雾障", partners: [.lvbu, .diaochan])
        }
    }
}
