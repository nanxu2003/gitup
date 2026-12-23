import Foundation

struct StoryBeat: Identifiable, Equatable {
    let id: Int
    let speaker: HeroID?
    let speakerName: String
    let roleTag: String
    let line: String
    let backdrop: String?

    init(id: Int, speaker: HeroID?, speakerName: String? = nil, roleTag: String? = nil, line: String, backdrop: String? = nil) {
        self.id = id
        self.speaker = speaker
        self.speakerName = speakerName ?? speaker?.info.name ?? "演义旁白"
        self.roleTag = roleTag ?? speaker?.info.title ?? "演义纪事"
        self.line = line
        self.backdrop = backdrop
    }
}

struct StageStory {
    let episodeNumber: String
    let title: String
    let setting: String
    let prologue: [StoryBeat]
    let epilogue: StoryBeat
}

enum CampaignStory {
    /// Four-beat animated opening cutscene shown on first launch (and replayable anytime).
    static let openingPrologue: [StoryBeat] = [
        StoryBeat(
            id: 0, speaker: .zhugeliang,
            line: "东汉末年，江山分立，赤壁夜雾、官渡烽烟、剑门天险、夷陵林火直至洛阳定天——十二卷大阵环环相扣，静候破局之人。",
            backdrop: "SplashKeyArt"
        ),
        StoryBeat(
            id: 1, speaker: .liubei,
            line: "此番孤军远征，胜负不在人多势众，而在排兵布阵与分岔奇谋。每破前哨一翼，章末主帅便会痛失一门绝技！",
            backdrop: "Harbor"
        ),
        StoryBeat(
            id: 2, speaker: .zhangfei,
            line: "哈哈！俺老张已在白马渡口立好战旗！前排顶盾、后排穿云，三张同名还能合二星，管叫敌阵人仰马翻！",
            backdrop: "Valley"
        ),
        StoryBeat(
            id: 3, speaker: .sunshangxiang,
            line: "铜钱粮草皆已装入行囊，十二卷七十二关主线外加八场名将演武——共计八十关征途正待检阅，请主公挥旗启程！",
            backdrop: "Jianmen"
        )
    ]

    static func chapterArc(_ chapter: ChapterID) -> String {
        switch chapter {
        case .river: "卷一 · 赤壁夜渡：江雾锁舟，趁夜袭破前哨火船与烽台，直取江东主舰。"
        case .pass: "卷二 · 官渡烽烟：北岸晓雾弥漫，断粮仓或拔哨楼，正面迎击十二连营。"
        case .mountain: "卷三 · 剑门风起：沿蜀道栈桥攀崖而上，借石壁防落石、护后排防奇袭。"
        case .forest: "卷四 · 夷陵林火：七百里秋林暗藏星火，断引火索或截粮舟，破陆逊火阵。"
        case .plains: "卷五 · 五丈秋风：秋风星坛演兵问阵，破木牛道或夺望楼旗，决战八阵主坛。"
        case .hulao: "卷六 · 虎牢关前：诸侯联军叩关汜水，截西凉车或拔箭楼，三英迎战飞将吕布。"
        case .changban: "卷七 · 长坂突围：当阳桥头孤胆护民，破虎豹骑或夺汉津舟，杀穿曹军合围。"
        case .hanzhong: "卷八 · 汉中定鼎：兵出秦岭阳平关，夜袭米仓或抢占定军山巅，定鼎汉中沃土。"
        case .fancheng: "卷九 · 樊城水计：借汉水秋汛北伐襄樊，掘堤灭火或断援截渡，水淹七军决樊城。"
        case .hefei: "卷十 · 合肥惊雷：逍遥津畔激战江淮，毁桥断骑或烧旗止箭，正面迎击张辽铁骑。"
        case .nanzhong: "卷十一 · 南中平蛮：五月渡泸深入密林，破藤甲油营或绝毒泉伏兵，七擒平定南疆。"
        case .luoyang: "卷十二 · 洛阳定天：雄师东出函谷关，断洛阳粮或夺七星旗，终局一战定鼎天下。"
        }
    }

    static func story(for stage: StageID) -> StageStory {
        let roundLabel = "第\(CampaignBook.stageNumber(for: stage))回合"
        let raw = rawStory(for: stage, roundLabel: roundLabel)
        return StageStory(
            episodeNumber: roundLabel,
            title: raw.title,
            setting: raw.setting,
            prologue: raw.prologue,
            epilogue: raw.epilogue
        )
    }

    private static func rawStory(for stage: StageID, roundLabel: String) -> StageStory {
        switch stage {
        // MARK: Chapter 1 - 赤壁夜渡 (1~6)
        case .ferry:
            StageStory(
                episodeNumber: "第一回", title: "夜雾渡白马", setting: "长江北岸 · 白马浅滩",
                prologue: [
                    .init(id: 0, speaker: .liubei, line: "江面薄雾刚起，前方浅滩已见敌军巡逻灯火，夏侯惇正独守渡口中路。"),
                    .init(id: 1, speaker: .xiahoudun, line: "来者何人？想趁夜偷渡长江，先过我手中长戟这一关！"),
                    .init(id: 2, speaker: .zhangfei, line: "主公莫慌，把俺摆在中路前排顶住他，让孙尚香在后排安心放箭！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "渡口守军已退！云长闻讯赶来助阵，今后招募池中亦可寻我同行！")
            )
        case .fireboats:
            StageStory(
                episodeNumber: "第二回 · 上", title: "断链截火船", setting: "赤壁西湾 · 隐蔽船坞",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "西湾藏着数十艘满载干柴的火船，若今夜烧毁此处，章末周瑜便无火可借。"),
                    .init(id: 1, speaker: .zhouyu, line: "竟被你们寻到了火船坞？守坞将士，绝不可放他们靠近主船！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "火船已尽数倾覆江心！待攻打赤壁主舰时，敌军「列火」绝技已彻底失效。")
            )
        case .beacon:
            StageStory(
                episodeNumber: "第二回 · 下", title: "孤崖夺烽台", setting: "江岸高崖 · 报信烽台",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "崖顶烽台连着水寨号令。只要熄灭这盏信号火，章末决战敌军便调不出援兵。"),
                    .init(id: 1, speaker: .zhangliao, line: "想趁夜摸上烽台？我张辽早已在此等候多时！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "烽火已熄！主舰与后方水寨彻底失联，章末「水寨增援」已无法发动。")
            )
        case .reed:
            StageStory(
                episodeNumber: "第三回", title: "芦荡破暗箭", setting: "乌林水畔 · 芦苇深处",
                prologue: [
                    .init(id: 0, speaker: .sunshangxiang, line: "芦苇丛里有弦音轻响，敌军弓手与谋士都藏在后阵，千万守好同列防线！"),
                    .init(id: 1, speaker: .diaochan, line: "夜色正浓，铜铃一响，且看哪一列先乱了阵脚。")
                ],
                epilogue: .init(id: 99, speaker: .sunshangxiang, line: "芦荡伏兵已清！我军士气大振，前线可多调一员大将上阵了。")
            )
        case .chain:
            StageStory(
                episodeNumber: "第四回", title: "铁索横江锁", setting: "赤壁外围 · 连环船阵",
                prologue: [
                    .init(id: 0, speaker: .zhangfei, line: "好家伙，敌船用铁索连成了一整片木墙，到了第三回合还会修补护盾！"),
                    .init(id: 1, speaker: .lusu, line: "主舰就在前方，铁索未破之前，还请各位在此留步。")
                ],
                epilogue: .init(id: 99, speaker: .zhangfei, line: "铁索斩断！前方灯火通明处便是赤壁主舰，全军整备迎战都督！")
            )
        case .riverBoss:
            StageStory(
                episodeNumber: "第五回 · 终", title: "灯火决主舰", setting: "赤壁江心 · 旗舰楼船",
                prologue: [
                    .init(id: 0, speaker: .zhouyu, line: "能破铁索而来，倒真是难得的对手。江风正好，且在主舰上一决高下！"),
                    .init(id: 1, speaker: .liubei, line: "前哨奇谋已废去他一门杀招，诸将齐心，今日必克赤壁主舰！")
                ],
                epilogue: .init(id: 99, speaker: .zhouyu, line: "好一场痛快交锋！江东赤壁已通，卧龙与公瑾皆愿入你图鉴，北岸官渡已在眼前。")
            )

        // MARK: Chapter 2 - 官渡烽烟 (7~12)
        case .post:
            StageStory(
                episodeNumber: "第六回", title: "晓雾探北岸", setting: "黄河渡口 · 北岸岗哨",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "渡河北上，官渡平原晓雾未散，前方车辙尽头正是曹军外围岗哨。"),
                    .init(id: 1, speaker: .zhangliao, line: "敢闯北岸营线？先接我一招夜渡惊旗！")
                ],
                epilogue: .init(id: 99, speaker: .zhangliao, line: "阵法果然老辣。北岸岗哨已开，张辽甘拜下风，愿入麾下听调！")
            )
        case .granary:
            StageStory(
                episodeNumber: "第七回 · 上", title: "奇袭乌巢仓", setting: "官渡西岭 · 囤粮木仓",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "乌巢粮仓乃北岸营墙修筑之本。烧毁此处辎重，章末曹操便无力施展「营墙补盾」。"),
                    .init(id: 1, speaker: .xiahoudun, line: "军粮重地寸步不让，休想越雷池一步！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "粮烟冲天！官渡主营再难补修盾墙，章末「营墙补盾」已被彻底瓦解。")
            )
        case .scouts:
            StageStory(
                episodeNumber: "第七回 · 下", title: "破晓拔哨楼", setting: "北岸高坡 · 箭雨哨台",
                prologue: [
                    .init(id: 0, speaker: .zhangliao, line: "高坡哨楼居高临下，专射我军后排。先拔哨楼，便能永绝章末「烽台箭雨」之患！"),
                    .init(id: 1, speaker: .caocao, line: "竟看穿了我的哨台布局？来人，放箭迎敌！")
                ],
                epilogue: .init(id: 99, speaker: .zhangliao, line: "哨楼旌旗已倒！我军后排再无箭雨迟滞之忧，可安心蓄力破阵。")
            )
        case .ridge:
            StageStory(
                episodeNumber: "第八回", title: "石岭破夹击", setting: "石岭山道 · 岔口伏阵",
                prologue: [
                    .init(id: 0, speaker: .lusu, line: "石岭左右两翼均有突击猛将，中间又有援护回血，建议先压低残血再逐个击破。"),
                    .init(id: 1, speaker: .diaochan, line: "左右夹击之下，阁下的阵形还能纹丝不动吗？")
                ],
                epilogue: .init(id: 99, speaker: .lusu, line: "石岭畅通无阻！远处已能望见官渡主营的巍峨木门。")
            )
        case .gate:
            StageStory(
                episodeNumber: "第九回", title: "暮色闯营门", setting: "官渡外城 · 辕门大道",
                prologue: [
                    .init(id: 0, speaker: .lvbu, line: "辕门中路归我吕奉先镇守！不想被画戟一击劈碎，就好好想想怎么布阵吧！"),
                    .init(id: 1, speaker: .zhangfei, line: "三姓家奴休狂！俺老张来会会你的方天画戟！")
                ],
                epilogue: .init(id: 99, speaker: .lvbu, line: "痛快！好久没遇过能接我重击的队伍了——营门已开，奉先亦随你图鉴同行！")
            )
        case .passBoss:
            StageStory(
                episodeNumber: "第十回 · 终", title: "鼓落破连营", setting: "官渡中军 · 十二连营",
                prologue: [
                    .init(id: 0, speaker: .caocao, line: "十二连营鼓声已响！赤壁之胜或许有风势相助，今日官渡平地交锋，且看真章！"),
                    .init(id: 1, speaker: .liubei, line: "前哨已破其一计，三军稳阵向前，定要拿下官渡北岸！")
                ],
                epilogue: .init(id: 99, speaker: .caocao, line: "好一曲奇谋凯歌！北岸已定，魏武愿入名册；听说西南剑门栈道风起云涌，去闯闯吧！")
            )

        // MARK: Chapter 3 - 剑门风起 (13~18)
        case .plankRoad:
            StageStory(
                episodeNumber: "第十一回", title: "贴壁走栈道", setting: "入蜀险道 · 悬崖木栈",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "蜀道悬崖狭窄，外侧石壁正好替边列前锋挡下第一波锐气，双方都会借此地势！"),
                    .init(id: 1, speaker: .zhangliao, line: "木栈之上退无可退，狭路相逢勇者胜！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "栈道已通！常山赵子龙前来助阵，一杆银枪专破敌军同列后阵！")
            )
        case .winch:
            StageStory(
                episodeNumber: "第十二回 · 上", title: "青岩夺绞盘", setting: "剑门东崖 · 滚石绞台",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "崖顶青岩绞盘系着关前滚石。夺下此处，章末张郃便再无「栈道落石」可放！"),
                    .init(id: 1, speaker: .zhanghe, line: "滚石已备好，敢踩中路而来者，定教你们动弹不得！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "绞盘铁链尽断！剑门关前再无落石隐患，中路阵位彻底解放。")
            )
        case .snow:
            StageStory(
                episodeNumber: "第十二回 · 下", title: "踏雪断绕后", setting: "剑门西岭 · 积雪暗径",
                prologue: [
                    .init(id: 0, speaker: .zhangfei, line: "雪坡上尽是绕后偷袭的脚印！守好后排同列前锋，断了这条暗径，首领就没法「背岭奇袭」！"),
                    .init(id: 1, speaker: .zhaoyun, line: "雪径寒风正劲，诸位后军可站稳了？")
                ],
                epilogue: .init(id: 99, speaker: .zhangfei, line: "西岭暗径已封！章末决战后排可安心输出，不必再忧背岭突袭。")
            )
        case .mist:
            StageStory(
                episodeNumber: "第十三回", title: "青松拨雾障", setting: "松林隘口 · 逆风迷雾",
                prologue: [
                    .init(id: 0, speaker: .huatuo, line: "松林山雾每逢偶数回合便会吹起逆风拖慢中路，又有火势相逼，记得带好清毒解障之法。"),
                    .init(id: 1, speaker: .luxun, line: "雾深风急，正是火谋得势之时！")
                ],
                epilogue: .init(id: 99, speaker: .huatuo, line: "山雾已散！老夫华佗感佩诸君仁勇，愿随军携药箱同行。")
            )
        case .gatehouse:
            StageStory(
                episodeNumber: "第十四回", title: "横岭叩关门", setting: "剑门外关 · 横岭木楼",
                prologue: [
                    .init(id: 0, speaker: .luxun, line: "横岭关门前，赵云银枪直指左翼后阵，吕布坐镇中路——稍有大意便会被穿阵击溃。"),
                    .init(id: 1, speaker: .zhanghe, line: "能连破雾障而来，倒要看看你们如何拆解这横岭铁阵！")
                ],
                epilogue: .init(id: 99, speaker: .luxun, line: "横岭已破，陆逊佩服！前面便是剑门天关主城，我亦愿入名册相助。")
            )
        case .mountainBoss:
            StageStory(
                episodeNumber: "第十五回 · 终", title: "群峰决天关", setting: "剑门雄关 · 主城关垛",
                prologue: [
                    .init(id: 0, speaker: .zhanghe, line: "剑门一夫当关，分岔奇袭虽拆去我一计，但我魏军巧阵犹在，请赐教！"),
                    .init(id: 1, speaker: .zhaoyun, line: "既已攀至天关之前，便以龙胆之势一举贯通蜀道！")
                ],
                epilogue: .init(id: 99, speaker: .zhanghe, line: "天关洞开，张郃心服口服！前路直指「夷陵林火」，秋林星火已起，切记提防！")
            )

        // MARK: Chapter 4 - 夷陵林火 (19~24)
        case .xiaoting:
            StageStory(
                episodeNumber: "第十六回", title: "秋林探猇亭", setting: "夷陵峡口 · 猇亭前哨",
                prologue: [
                    .init(id: 0, speaker: .liubei, line: "出剑门顺江东下，夷陵峡谷秋草干枯、热风拂面，吴军前哨已遍设火盆。"),
                    .init(id: 1, speaker: .lusu, line: "林深草燥，第 2 回合焦风必燃后阵，来军切莫轻进！")
                ],
                epilogue: .init(id: 99, speaker: .liubei, line: "猇亭前哨已克！前方林道分为引火索与运粮舟两路，该择哪一计先破？")
            )
        case .fireline:
            StageStory(
                episodeNumber: "第十七回 · 上", title: "密林斩火索", setting: "夷陵南坡 · 松脂火道",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "南坡树木间暗绑松脂引火索，一旦点燃便会焚毁整片前阵。务必抢先斩断！"),
                    .init(id: 1, speaker: .luxun, line: "竟然察觉了我的引火暗线？那就用火焰留住你们吧！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "松脂火索已尽数斩断！章末夷陵火营的「连营炽焰」再也无从点起。")
            )
        case .supplyBoats:
            StageStory(
                episodeNumber: "第十七回 · 下", title: "江湾截粮舟", setting: "夷陵北岸 · 隐蔽船湾",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "北岸轻舟借林荫隐蔽行军，专为章末伏击运送奇兵。今日截住粮舟，便断其暗袭！"),
                    .init(id: 1, speaker: .sunshangxiang, line: "想动江东粮船？先问问我手中羽箭答不答应！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "粮舟尽数缴获！林中伏兵群龙无首，章末「密林伏击」已彻底瓦解。")
            )
        case .bambooCamp:
            StageStory(
                episodeNumber: "第十八回", title: "翠谷破连营", setting: "翠竹山谷 · 三盾联营",
                prologue: [
                    .init(id: 0, speaker: .sunshangxiang, line: "谷中三员猛将一字排开，华佗还在后方频频回春。得集中火力先拆一翼！"),
                    .init(id: 1, speaker: .huatuo, line: "只要我药箱尚在，前排铁壁便不会轻易倒下。")
                ],
                epilogue: .init(id: 99, speaker: .sunshangxiang, line: "翠谷连营已破！林间火光越来越近，陆逊主营就在前头。")
            )
        case .dryWoods:
            StageStory(
                episodeNumber: "第十九回", title: "枯林破烈焰", setting: "夷陵腹地 · 枯木林道",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "枯林里竟集结了吕布与周瑜两员劲敌，中路火势熊熊，务必灵活换位！"),
                    .init(id: 1, speaker: .zhouyu, line: "枯木逢火，赤焰连舟正得其所，来战吧！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "枯林伏兵尽散！踏过焦土，便是夷陵火营大帐！")
            )
        case .forestBoss:
            StageStory(
                episodeNumber: "第二十回 · 终", title: "星火定夷陵", setting: "夷陵中军 · 火令主营",
                prologue: [
                    .init(id: 0, speaker: .luxun, line: "以弱胜强，贵在借势。你虽在分岔战废我一谋，今日仍要与你堂堂正正演完这一场火战！"),
                    .init(id: 1, speaker: .liubei, line: "全军稳守阵线，破尽林火之后，便直上五丈原迎战终章！")
                ],
                epilogue: .init(id: 99, speaker: .luxun, line: "火阵既破，胜负已分！最后一道传奇战场「五丈秋风」已为你敞开！")
            )

        // MARK: Chapter 5 - 五丈秋风 (25~30)
        case .weiBridge:
            StageStory(
                episodeNumber: "第二十一回", title: "秋风渡渭桥", setting: "渭水河畔 · 石梁前桥",
                prologue: [
                    .init(id: 0, speaker: .caocao, line: "秋风飒飒，渭水前桥星辉初现。此地星阵加速双方后排蓄力，奥义对决一触即发！"),
                    .init(id: 1, speaker: .zhanghe, line: "想登五丈高原，先试试我魏阵铁律与迟滞箭锋！")
                ],
                epilogue: .init(id: 99, speaker: .caocao, line: "渭桥已克！高原上隐隐现出木牛运道与高台望楼，正是破八阵的两把钥匙。")
            )
        case .woodenOx:
            StageStory(
                episodeNumber: "第二十二回 · 上", title: "谷口破木牛", setting: "斜谷栈道 · 木牛运线",
                prologue: [
                    .init(id: 0, speaker: .zhangliao, line: "木牛流马昼夜不息，将石阵盾甲源源不断送往主坛。断其运道，便可封死「八阵困龙」！"),
                    .init(id: 1, speaker: .liubei, line: "运粮要道由仁德与神医共守，且看你如何突围！")
                ],
                epilogue: .init(id: 99, speaker: .zhangliao, line: "木牛运道已截！终章主坛再难凭空起盾困阵，「八阵困龙」已被解除。")
            )
        case .watchFlags:
            StageStory(
                episodeNumber: "第二十二回 · 下", title: "高台夺星旗", setting: "祁山高崖 · 观星望楼",
                prologue: [
                    .init(id: 0, speaker: .diaochan, line: "望楼七星旗每逢第三回合便引动全屏落星。今夜夺下星旗，决战便免受「落星连袭」！"),
                    .init(id: 1, speaker: .guanyu, line: "星旗之下不容轻犯，青龙刀锋在此候教！")
                ],
                epilogue: .init(id: 99, speaker: .diaochan, line: "七星旗已入我手！终章再无落星齐袭，可放心与卧龙正面交锋。")
            )
        case .qishanStars:
            StageStory(
                episodeNumber: "第二十三回", title: "祁山演七灯", setting: "祁山营垒 · 七星阵坪",
                prologue: [
                    .init(id: 0, speaker: .zhouyu, line: "七灯映秋夜，貂蝉断招、卧龙借风，这一关考验的正是全队的爆发与续航！"),
                    .init(id: 1, speaker: .zhugeliang, line: "秋风已起，星阵初开，且看阁下如何破解这前哨七灯阵。")
                ],
                epilogue: .init(id: 99, speaker: .zhouyu, line: "七灯阵破！前方便是八阵演兵场，距终极主坛只剩两步！")
            )
        case .eightFormations:
            StageStory(
                episodeNumber: "第二十四回", title: "八阵会群雄", setting: "五丈原前 · 八阵石门",
                prologue: [
                    .init(id: 0, speaker: .lvbu, line: "关羽、张辽、曹操、周瑜与我共守八阵石门！过得了这一关，你便配得上天下名帅之名！"),
                    .init(id: 1, speaker: .zhangfei, line: "哈哈，天下豪杰齐聚一堂，正合俺老张心意！杀啊！")
                ],
                epilogue: .init(id: 99, speaker: .lvbu, line: "八阵石门轰然洞开！秋风主坛之上，卧龙先生正独坐等候终局一战！")
            )
        case .plainsBoss:
            StageStory(
                episodeNumber: "第二十五回 · 终章", title: "秋风问道坛", setting: "五丈原顶 · 八阵主坛",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "从白马渡口一路行至五丈主坛，三十关风雨历历在目。今日一局，便是你兵法大成之试！"),
                    .init(id: 1, speaker: .liubei, line: "五方征途终汇于此——主公，请挥动手中战旗，扬名超凡三国！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "羽扇轻收，大局已定！五丈秋风已平，主公之名已镌刻于超凡三国战功簿上！")
            )

        // MARK: 5 Fixed-Lineup Hero Drills
        case .guardDrill:
            StageStory(
                episodeNumber: "演武一", title: "桥头护羽", setting: "演武校场 · 护阵兵法",
                prologue: [
                    .init(id: 0, speaker: .zhangfei, line: "后排弓手输出虽高却经不起重击！把我顶在吕布正前方，守住孙尚香直到终场！")
                ],
                epilogue: .init(id: 99, speaker: .sunshangxiang, line: "前排如山，后排穿云——护阵之道已然融会贯通！")
            )
        case .timeDrill:
            StageStory(
                episodeNumber: "演武二", title: "鼓响破阵", setting: "演武校场 · 速破兵法",
                prologue: [
                    .init(id: 0, speaker: .lvbu, line: "久攻不下必生变故！把最强火力集中在同一列，四回合鼓落前拿下胜利！")
                ],
                epilogue: .init(id: 99, speaker: .lvbu, line: "兵贵神速！四回合内雷霆破阵，痛快！")
            )
        case .comboDrill:
            StageStory(
                episodeNumber: "演武三", title: "东风接火", setting: "演武校场 · 奥义连击",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "单将逞勇不如双谋联动：先待公瑾施放赤焰灼烧敌阵，亮再借东风一举收官！")
                ],
                epilogue: .init(id: 99, speaker: .zhouyu, line: "烈焰逢东风，奥义连携果然威力倍增！")
            )
        case .antidoteDrill:
            StageStory(
                episodeNumber: "演武四", title: "松风试药", setting: "演武校场 · 祛疾兵法",
                prologue: [
                    .init(id: 0, speaker: .huatuo, line: "面对中路列火灼烧不必硬扛，诱敌放火后让老夫及时施展「祛疾回春」化解危机！")
                ],
                epilogue: .init(id: 99, speaker: .huatuo, line: "药到病除，负伤化险为夷！")
            )
        case .wingDrill:
            StageStory(
                episodeNumber: roundLabel, title: "双翼过岭", setting: "演武校场 · 两翼掩护",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "面对背岭奇袭，切忌令后排孤立无援！左右两翼各借石壁掩护，前锋护后排齐进！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "双翼俱全，无懈可击！接下来还有三场进阶名将演武正待检阅！")
            )
        default:
            EpicStageStories.story(for: stage, roundLabel: roundLabel)
        }
    }
}
