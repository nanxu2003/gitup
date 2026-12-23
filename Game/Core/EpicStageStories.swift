import Foundation

enum EpicStageStories {
    static func story(for stage: StageID, roundLabel: String) -> StageStory {
        switch stage {
        // MARK: Chapter 6 - 虎牢关前 (31~36)
        case .sishuiPost:
            return StageStory(
                episodeNumber: roundLabel, title: "联军扣汜水", setting: "司隶东道 · 汜水外营",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "诸侯联军齐聚汜水关外，西凉先锋已列阵拒敌。待我温酒未凉，先斩其前哨！"),
                    .init(id: 1, speaker: .xiahoudun, line: "汜水外营乃虎牢门户，休想轻易踏过半步！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "汜水前哨已破，联军士气大振，大旗直指虎牢关！")
            )
        case .xiliangCarts:
            return StageStory(
                episodeNumber: roundLabel, title: "夜截西凉车", setting: "关外山道 · 辎重隘口",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "山道上排满运往虎牢关的滚木礌石，趁夜截毁车队，城头便再无落石可用！"),
                    .init(id: 1, speaker: .zhanghe, line: "竟敢深入山道劫车？全军结阵护住辎重！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "滚木礌石尽数焚毁！虎牢决战时敌军「栈道落石」已被彻底封死。")
            )
        case .arrowTower:
            return StageStory(
                episodeNumber: roundLabel, title: "火拔关箭楼", setting: "虎牢东坡 · 连弩箭楼",
                prologue: [
                    .init(id: 0, speaker: .sunshangxiang, line: "东坡箭楼架满了连弩弓手，不先拔除此处，攻城时后排必定寸步难行！"),
                    .init(id: 1, speaker: .diaochan, line: "箭楼视野尽览关前，且看你们能否闯过这片箭网。")
                ],
                epilogue: .init(id: 99, speaker: .sunshangxiang, line: "箭楼火起坍塌！虎牢决战时敌军「烽台箭雨」再也无法发动。")
            )
        case .hulaoFoot:
            return StageStory(
                episodeNumber: roundLabel, title: "兵临虎牢下", setting: "虎牢关下 · 石阶古道",
                prologue: [
                    .init(id: 0, speaker: .liubei, line: "巍巍虎牢关就在眼前，敌军重甲据守石阶，我军须借阵营羁绊稳步压进。"),
                    .init(id: 1, speaker: .zhangliao, line: "关下地窄难展大军，正合我铁壁迎击！")
                ],
                epilogue: .init(id: 99, speaker: .liubei, line: "关下外阵已清，城门洞开，只闻赤兔嘶鸣由关内传来！")
            )
        case .flyingGeneral:
            return StageStory(
                episodeNumber: roundLabel, title: "飞将出关来", setting: "虎牢门前 · 演武沙场",
                prologue: [
                    .init(id: 0, speaker: .lvbu, line: "连破我关外数营，倒有几分本事！接住我这方天画戟试试！"),
                    .init(id: 1, speaker: .zhangfei, line: "燕人张翼德在此！今日定要与你大战三百回合！")
                ],
                epilogue: .init(id: 99, speaker: .zhangfei, line: "哈哈！飞将暂退关门整顿，最后一战定要叫他彻底服气！")
            )
        case .hulaoBoss:
            return StageStory(
                episodeNumber: roundLabel, title: "三英战虎牢", setting: "虎牢主关 · 烽火城头",
                prologue: [
                    .init(id: 0, speaker: .lvbu, line: "关前分岔虽折去我一计，凭我手中画戟与西凉精锐，照样横扫联军！"),
                    .init(id: 1, speaker: .liubei, line: "二弟、三弟，随我齐出！今日便破虎牢雄关，扬我小旗之威！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "虎牢雄关终破！前方长坂烟尘已起，全军休整后即刻驰援当阳！")
            )

        // MARK: Chapter 7 - 长坂突围 (37~42)
        case .dangyangBridge:
            return StageStory(
                episodeNumber: roundLabel, title: "横矛当阳桥", setting: "荆州北道 · 当阳木桥",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "追兵已逼近当阳桥头！我先率前军破开桥口曹骑，为主公争出渡河时机！"),
                    .init(id: 1, speaker: .zhangliao, line: "休教他们过了木桥！轻骑全速压上！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "桥头已稳，但曹军正分两路包抄，须择一翼先行斩断！")
            )
        case .rearGuard:
            return StageStory(
                episodeNumber: roundLabel, title: "断后破虎骑", setting: "长坂西坡 · 乱石马道",
                prologue: [
                    .init(id: 0, speaker: .zhangfei, line: "西坡这支虎豹骑专挑后排偷袭！先劈了这群绕后骑兵，决战便无后顾之忧！"),
                    .init(id: 1, speaker: .zhanghe, line: "张飞休狂，我骑军来去如风，岂容你拦路！")
                ],
                epilogue: .init(id: 99, speaker: .zhangfei, line: "虎豹骑四散溃逃！汉津决战时敌军「背岭奇袭」已彻底作废。")
            )
        case .riverBoats:
            return StageStory(
                episodeNumber: roundLabel, title: "护民夺汉舟", setting: "汉津浅湾 · 渡口码头",
                prologue: [
                    .init(id: 0, speaker: .liubei, line: "百姓仍在岸边待渡，夺下这批渡舟既能护民过江，又能断掉曹军水路增援！"),
                    .init(id: 1, speaker: .xiahoudun, line: "奉丞相之命封锁渡口，一叶扁舟也别想离岸！")
                ],
                epilogue: .init(id: 99, speaker: .liubei, line: "渡舟尽入我手，百姓安然登船！汉津决战时敌军再无「水寨增援」。")
            )
        case .changbanSlope:
            return StageStory(
                episodeNumber: roundLabel, title: "血战长坂坡", setting: "长坂古坡 · 烽烟漫道",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "坡上敌军铁壁重重，善用火攻与范围奥义方能撕开缺口，切忌久耗。"),
                    .init(id: 1, speaker: .caocao, line: "传令三军只许活捉、勿放走一人，看看常山赵子龙还能撑多久！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "重围已穿半程，前方青釭剑光闪烁，正是突围最后一道险关！")
            )
        case .qinggangCharge:
            return StageStory(
                episodeNumber: roundLabel, title: "青釭穿七阵", setting: "长坂南坡 · 冲阵要道",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "一杆银枪、一口青釭，哪怕前方虎将林立，子龙也要杀出一条血路！"),
                    .init(id: 1, speaker: .lvbu, line: "好个常山赵子龙！接我一戟再走不迟！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "七进七出阵破尘消，汉津江风已在眼前！")
            )
        case .changbanBoss:
            return StageStory(
                episodeNumber: roundLabel, title: "汉津破合围", setting: "汉津江口 · 决战大堤",
                prologue: [
                    .init(id: 0, speaker: .caocao, line: "既已退至汉津江口，我亲率大军合围于此，看你如何脱身！"),
                    .init(id: 1, speaker: .zhaoyun, line: "主公先登船，子龙与诸位同袍联手破此合围，绝不损一兵一卒！")
                ],
                epilogue: .init(id: 99, speaker: .liubei, line: "长坂突围大获全胜！休整既毕，大军挥师北上秦岭，直指汉中！")
            )

        // MARK: Chapter 8 - 汉中定鼎 (43~48)
        case .yangpingGate:
            return StageStory(
                episodeNumber: roundLabel, title: "云开阳平关", setting: "秦岭南麓 · 阳平外关",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "欲定汉中必先取阳平关。关口风势呼啸，布阵时留意高坡先手优势。"),
                    .init(id: 1, speaker: .zhanghe, line: "阳平天险易守难攻，蜀军尽管放马过来！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "外关既克，北山米仓与定军高坡遥遥相对，当择一处奇袭破局。")
            )
        case .micanGranary:
            return StageStory(
                episodeNumber: roundLabel, title: "奇袭北米仓", setting: "北山幽谷 · 魏军粮仓",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "北山米仓乃曹军守垒根本，趁夜举火烧仓，定军决战时敌军便难再修筑营盾！"),
                    .init(id: 1, speaker: .caocao, line: "何人敢闯北山粮仓？重甲前排速速合围！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "米仓化作冲天火海！定军决战时敌军「营墙补盾」已彻底失效。")
            )
        case .dingjunPeak:
            return StageStory(
                episodeNumber: roundLabel, title: "先登定军山", setting: "定军山巅 · 陡峭石坡",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "抢先夺下定军山顶石阵，居高临下压制魏营，敌军便再无滚石可用！"),
                    .init(id: 1, speaker: .zhangliao, line: "休想登顶！弓箭手与前锋齐压山脊！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "定军山巅已插上我军大旗！决战时敌军「栈道落石」再无用武之地。")
            )
        case .hanshuiBack:
            return StageStory(
                episodeNumber: roundLabel, title: "空营震汉水", setting: "汉水岸边 · 背水大营",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "偃旗息鼓、大开营门！待敌军犹豫不决之际，我军趁势全线反击！"),
                    .init(id: 1, speaker: .xiahoudun, line: "这空营计莫非真有伏兵？全军稳阵推进，切勿自乱！")
                ],
                epilogue: .init(id: 99, speaker: .liubei, line: "子龙一身是胆！汉水一役尽挫魏军锐气，直逼斜谷与定军主阵。")
            )
        case .xieguAmbush:
            return StageStory(
                episodeNumber: roundLabel, title: "斜谷破连弩", setting: "斜谷栈道 · 密林狭口",
                prologue: [
                    .init(id: 0, speaker: .liubei, line: "斜谷道窄箭密，配好护盾与净化补给，稳步清除两翼弓弩手。"),
                    .init(id: 1, speaker: .sunshangxiang, line: "山谷回声阵阵，我已锁定敌后弓手方位，随时可以穿云破阵！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "斜谷贯通，定军主营近在咫尺，汉中归属就在此终战！")
            )
        case .hanzhongBoss:
            return StageStory(
                episodeNumber: roundLabel, title: "定军定汉中", setting: "定军主营 · 金鼓高台",
                prologue: [
                    .init(id: 0, speaker: .xiahoudun, line: "定军山头乃汉中命脉！虽失一计，我魏武精锐犹在，谁敢上前领教？"),
                    .init(id: 1, speaker: .liubei, line: "三军齐进！拿下定军主营，汉中千里沃土尽归我手！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "汉中大定！传闻荆州汉水秋汛正涨，下一个战场便是襄樊水城！")
            )

        // MARK: Chapter 9 - 樊城水计 (49~54)
        case .xiangyangOut:
            return StageStory(
                episodeNumber: roundLabel, title: "秋雨扣襄阳", setting: "襄阳城外 · 汉水北岸",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "秋雨十日不止，汉水水位暴涨。先破襄阳外围巡营，封锁樊城北路！"),
                    .init(id: 1, speaker: .xiahoudun, line: "关羽亲率荆州精锐北伐，全营戒备迎战！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "外围已清！趁此秋汛，北堤引水或南岸截渡，一计可断樊城生路。")
            )
        case .floodDike:
            return StageStory(
                episodeNumber: roundLabel, title: "掘堤淹火具", setting: "汉水北堤 · 蓄水闸口",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "掘开北堤放水入营，敌军储备的干柴火油必成泽国，决战便断其「列火」！"),
                    .init(id: 1, speaker: .zhouyu, line: "想用水淹毁我火具？水陆精锐立刻守住堤口！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "滔滔汉水直灌敌营！樊城决战时敌军「列火」已彻底熄灭。")
            )
        case .ferryCut:
            return StageStory(
                episodeNumber: roundLabel, title: "锁江断援渡", setting: "汉水南渡 · 援军码头",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "樊城危在旦夕，唯靠南岸渡船源源送兵。截断此渡，樊城便无援可求！"),
                    .init(id: 1, speaker: .caocao, line: "无论如何要保住南岸渡口，援军不可断绝！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "南岸渡船尽毁！樊城决战时敌军「水寨增援」已被彻底切断。")
            )
        case .sevenArmies:
            return StageStory(
                episodeNumber: roundLabel, title: "水淹七军营", setting: "樊城北洼 · 泽国高台",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "七军尽困水泽，唯高台残营死守待援。乘舟直逼高台，一举建功！"),
                    .init(id: 1, speaker: .zhangliao, line: "水位虽涨，我军阵脚未乱，休想轻取高台！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "七军皆降，威震华夏！前方江口忽现战船旗影，须防夹击。")
            )
        case .moonBlade:
            return StageStory(
                episodeNumber: roundLabel, title: "偃月破夹击", setting: "江口沙洲 · 水陆交界",
                prologue: [
                    .init(id: 0, speaker: .lusu, line: "江口火光映水，敌军火攻与猛将齐至，务必先保前排再图反破。"),
                    .init(id: 1, speaker: .luxun, line: "水陆两栖之局最重阵型，请阁下接我这一阵试探。")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "江口夹击已破，樊城孤垒就在眼前，全军总攻！")
            )
        case .fanchengBoss:
            return StageStory(
                episodeNumber: roundLabel, title: "青龙定樊城", setting: "樊城城下 · 滔天水岸",
                prologue: [
                    .init(id: 0, speaker: .zhangliao, line: "樊城守军绝不退缩半步！纵使水漫城根，也要与君决一死战！"),
                    .init(id: 1, speaker: .guanyu, line: "既如此，便以青龙偃月敬英雄！全军破阵！")
                ],
                epilogue: .init(id: 99, speaker: .lusu, line: "樊城水计大功告成！东望江淮，合肥逍遥津正传急报，速赴新战场！")
            )

        // MARK: Chapter 10 - 合肥惊雷 (55~60)
        case .xiaoyaoNorth:
            return StageStory(
                episodeNumber: roundLabel, title: "晓雾逍遥津", setting: "江淮北岸 · 逍遥津渡",
                prologue: [
                    .init(id: 0, speaker: .zhouyu, line: "合肥扼守江淮要冲，张辽素以神速奇袭闻名。先稳破逍遥津北哨，不可冒进。"),
                    .init(id: 1, speaker: .zhangliao, line: "大军远来劳顿，正合我轻骑迎头痛击！")
                ],
                epilogue: .init(id: 99, speaker: .zhouyu, line: "北哨已克，前方小师桥与外营旗鼓二选其一，可先削去张辽一臂。")
            )
        case .breakBridge:
            return StageStory(
                episodeNumber: roundLabel, title: "毁桥绝轻骑", setting: "逍遥津东 · 小师木桥",
                prologue: [
                    .init(id: 0, speaker: .luxun, line: "小师桥乃张辽铁骑往来奇袭之捷径。毁此木桥，决战时便再无绕后之忧！"),
                    .init(id: 1, speaker: .zhanghe, line: "岂容你们动小师桥分毫？骑队全速阻截！")
                ],
                epilogue: .init(id: 99, speaker: .luxun, line: "木桥断落河心！合肥决战时敌军「背岭奇袭」已彻底失效。")
            )
        case .burnBanners:
            return StageStory(
                episodeNumber: roundLabel, title: "夜烧令旗营", setting: "合肥外郭 · 传令鼓楼",
                prologue: [
                    .init(id: 0, speaker: .sunshangxiang, line: "趁夜潜入合肥外营烧毁传令旗鼓，城头弓弩手便失了齐射号令！"),
                    .init(id: 1, speaker: .xiahoudun, line: "有敌夜袭鼓楼！弓盾齐出护住号旗！")
                ],
                epilogue: .init(id: 99, speaker: .sunshangxiang, line: "令旗化作灰烬！合肥决战时敌军「烽台箭雨」已无从号令。")
            )
        case .ruxuFort:
            return StageStory(
                episodeNumber: roundLabel, title: "对垒濡须坞", setting: "巢湖水口 · 濡须坞堡",
                prologue: [
                    .init(id: 0, speaker: .lusu, line: "濡须坞堡水陆相连，敌军盾厚兵强，配好治疗与增益军令方能稳胜。"),
                    .init(id: 1, speaker: .caocao, line: "生子当如孙仲谋，倒要看看你的旗阵能否闯过濡须防线！")
                ],
                epilogue: .init(id: 99, speaker: .zhouyu, line: "濡须防线已破，唯有张辽八百铁骑列阵城前，准备迎战！")
            )
        case .ironCavalry:
            return StageStory(
                episodeNumber: roundLabel, title: "八百破阵雷", setting: "合肥南门 · 平原马阵",
                prologue: [
                    .init(id: 0, speaker: .zhangfei, line: "听说张辽率八百铁骑专冲中军？俺老张今日就站中路接他一撞！"),
                    .init(id: 1, speaker: .zhangliao, line: "随我冲锋！今日便叫江淮记住合肥惊雷！")
                ],
                epilogue: .init(id: 99, speaker: .zhangfei, line: "痛快！这一撞打得势均力敌，合肥城头决战就在此刻！")
            )
        case .hefeiBoss:
            return StageStory(
                episodeNumber: roundLabel, title: "惊雷决合肥", setting: "合肥主城 · 逍遥大战场",
                prologue: [
                    .init(id: 0, speaker: .zhangliao, line: "外营虽失一招，合肥城仍在！全军听令，与来犯强敌一决生死！"),
                    .init(id: 1, speaker: .zhouyu, line: "江淮战旗已展，群英并肩破城，拿下合肥大捷！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "合肥惊雷终歇！南疆泸水忽传异动，五月渡泸平南中，即刻南行！")
            )

        // MARK: Chapter 11 - 南中平蛮 (61~66)
        case .lushuiFerry:
            return StageStory(
                episodeNumber: roundLabel, title: "五月渡泸水", setting: "南中边陲 · 泸水南渡",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "五月渡泸深入不毛，林间燥火暗藏。先破泸水南岸守军，稳扎营寨。"),
                    .init(id: 1, speaker: .luxun, line: "南疆密林地形复杂，火势随风而走，切莫大意。")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "大军安然渡泸！前方藤甲油营与密谷泉口分列两翼，宜先除一患。")
            )
        case .rattanArmor:
            return StageStory(
                episodeNumber: roundLabel, title: "巧破藤甲营", setting: "南中密林 · 桐油军寨",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "藤甲刀枪难入却浸满桐油。先夺其油营、断其火源，决战便再无「连营炽焰」！"),
                    .init(id: 1, speaker: .zhouyu, line: "桐油营寨重兵把守，想夺我火源先过这一阵！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "桐油火具尽数收缴！银坑决战时敌军「连营炽焰」已彻底熄灭。")
            )
        case .springValley:
            return StageStory(
                episodeNumber: roundLabel, title: "清瘴绝毒泉", setting: "南疆幽谷 · 暗泉石口",
                prologue: [
                    .init(id: 0, speaker: .huatuo, line: "山谷暗泉旁藏着大队伏兵与瘴气。待我施药清瘴、封住谷口，决战便无伏击！"),
                    .init(id: 1, speaker: .diaochan, line: "幽谷迷雾重重，进得来未必出得去哟。")
                ],
                epilogue: .init(id: 99, speaker: .huatuo, line: "毒泉已封、伏兵尽散！银坑决战时敌军「密林伏击」已无从施展。")
            )
        case .serpentGorge:
            return StageStory(
                episodeNumber: roundLabel, title: "激战盘蛇谷", setting: "南中深山 · 盘蛇狭谷",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "盘蛇谷蜿蜒险峻，敌军火攻谋士居后压阵。速派精锐穿列破敌！"),
                    .init(id: 1, speaker: .lvbu, line: "山谷虽窄，也足够我方天画戟横扫全场！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "盘蛇谷火息烟散，前方七擒阵眼已现轮廓！")
            )
        case .sevenCaptures:
            return StageStory(
                episodeNumber: roundLabel, title: "攻心破阵眼", setting: "银坑外谷 · 石垒大阵",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "用兵之道攻心为上。破开这座石垒阵眼，南中诸部便再无死战之心。"),
                    .init(id: 1, speaker: .zhangfei, line: "讲道理的事交给军师，砸石头拆阵眼的事交给俺老张！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "七擒阵眼既破，银坑总坛大门洞开，南中平定就在今朝！")
            )
        case .nanzhongBoss:
            return StageStory(
                episodeNumber: roundLabel, title: "定鼎银坑洞", setting: "南中总坛 · 银坑火台",
                prologue: [
                    .init(id: 0, speaker: .luxun, line: "能安然走过泸水、盘蛇谷与七擒阵，确非凡辈。接下南疆最后这一阵吧！"),
                    .init(id: 1, speaker: .zhugeliang, line: "羽扇轻挥、诸将齐发，平定南中后便直取中原洛阳！")
                ],
                epilogue: .init(id: 99, speaker: .liubei, line: "南疆既平、再无后顾之忧！十二卷终章——洛阳定天，全军北伐！")
            )

        // MARK: Chapter 12 - 洛阳定天 (67~72)
        case .hanguPass:
            return StageStory(
                episodeNumber: roundLabel, title: "雄师扣函谷", setting: "中原西门 · 函谷雄关",
                prologue: [
                    .init(id: 0, speaker: .liubei, line: "历经十一大征途，我军终于站到函谷关前！星阵已启，稳抢先手破关！"),
                    .init(id: 1, speaker: .caocao, line: "函谷乃洛阳屏障，孤已亲设星阵，专候天下英雄来破！")
                ],
                epilogue: .init(id: 99, speaker: .liubei, line: "函谷雄关洞开！洛阳外围粮道与星坛旗楼分立左右，先斩其一！")
            )
        case .luoSupply:
            return StageStory(
                episodeNumber: roundLabel, title: "截断洛阳粮", setting: "洛水河畔 · 官仓粮道",
                prologue: [
                    .init(id: 0, speaker: .zhugeliang, line: "洛阳大阵极耗粮秣军资。截断洛水官仓粮道，终局之战敌军便结不成「八阵困龙」！"),
                    .init(id: 1, speaker: .lusu, line: "官仓重地关乎城防根基，守军全力顶住！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "洛水粮道已断！洛阳终局中敌军「八阵困龙」已被彻底瓦解。")
            )
        case .palaceStars:
            return StageStory(
                episodeNumber: roundLabel, title: "夺取七星旗", setting: "洛阳东坛 · 七星高楼",
                prologue: [
                    .init(id: 0, speaker: .diaochan, line: "七星高楼上的星旗正汇聚天星箭势。夺下此旗，洛阳决战便再无「落星连袭」！"),
                    .init(id: 1, speaker: .zhouyu, line: "星坛之下岂容轻犯？烈焰长风迎敌！")
                ],
                epilogue: .init(id: 99, speaker: .diaochan, line: "七星令旗应声倒下！洛阳终局中敌军「落星连袭」已彻底熄灭。")
            )
        case .jinyongFort:
            return StageStory(
                episodeNumber: roundLabel, title: "强攻金墉城", setting: "洛阳西北 · 金墉古垒",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "金墉古垒乃洛阳最后一座外城，魏武精锐尽聚于此，拿出最强二星主力硬撼！"),
                    .init(id: 1, speaker: .zhangliao, line: "守住金墉便守住中原！列阵死战！")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "金墉城破，洛阳宫阙已然在望，唯有天子仪阵挡在宫门前！")
            )
        case .imperialArray:
            return StageStory(
                episodeNumber: roundLabel, title: "检阅天子阵", setting: "洛阳御道 · 宫门仪场",
                prologue: [
                    .init(id: 0, speaker: .caocao, line: "群雄名将尽聚御道，这一阵不计私怨，只论兵法与旗阵高低！"),
                    .init(id: 1, speaker: .zhugeliang, line: "以智破力、以阵定局，且看我军如何演完这最后一战前奏！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "御道清朗，洛阳主殿大旗迎风猎猎，最终决战就在眼前！")
            )
        case .luoyangBoss:
            return StageStory(
                episodeNumber: roundLabel, title: "小旗定天下", setting: "洛阳正殿 · 十二卷终局",
                prologue: [
                    .init(id: 0, speaker: .caocao, line: "从白马渡口一路杀到洛阳正殿，八十关风云尽汇聚于今日一局！请布阵吧！"),
                    .init(id: 1, speaker: .liubei, line: "群英同心、战旗所指，今日便以超凡三国定鼎天下！")
                ],
                epilogue: .init(id: 99, speaker: .zhugeliang, line: "十二卷演义、八十关征途圆满功成！天下小旗归心，阁下堪称当世无双大都督！")
            )

        // MARK: Additional Hero Drills (78~80)
        case .burstDrill:
            return StageStory(
                episodeNumber: roundLabel, title: "演武 · 破盾速决", setting: "名将校场 · 速攻试炼",
                prologue: [
                    .init(id: 0, speaker: .zhaoyun, line: "重盾当前不可恋战！把高爆发与灼烧集中到同一列，五回合内速战速决！"),
                    .init(id: 1, speaker: .lvbu, line: "画戟所指无盾不破，看好了！")
                ],
                epilogue: .init(id: 99, speaker: .zhaoyun, line: "疾风破盾！集中优势火力单点撕开缺口，是克制铁壁阵的绝佳法门。")
            )
        case .sustainDrill:
            return StageStory(
                episodeNumber: roundLabel, title: "演武 · 铁壁双翼", setting: "名将校场 · 守翼试炼",
                prologue: [
                    .init(id: 0, speaker: .guanyu, line: "左右两列分摊承伤、双医居后稳血，此乃以守代攻之正法！"),
                    .init(id: 1, speaker: .huatuo, line: "前锋只要立稳双翼，老夫自保诸位安然无恙。")
                ],
                epilogue: .init(id: 99, speaker: .guanyu, line: "双翼岿然不动！稳健布防与续航配合，在长线首领战中屡建奇功。")
            )
        case .stormDrill:
            return StageStory(
                episodeNumber: roundLabel, title: "演武 · 雷火齐发", setting: "名将校场 · 双谋终试",
                prologue: [
                    .init(id: 0, speaker: .zhouyu, line: "终极演武试炼！前排死守两轮，待我赤焰燎原，孔明立刻借东风横扫全场！"),
                    .init(id: 1, speaker: .zhugeliang, line: "火借风势、风助火威，这便是最畅快的双谋奥义连携！")
                ],
                epilogue: .init(id: 99, speaker: .zhouyu, line: "八场名将演武悉数通关！护阵、速破、连携、祛疾、守翼皆已炉火纯青！")
            )

        default:
            preconditionFailure("Unrecognized epic stage story: \(stage)")
        }
    }
}
