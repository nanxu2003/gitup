import Foundation

struct FieldMandate {
    enum Condition {
        case intact, within(Int), outflank, coveredRear
    }

    let title: String
    let condition: Condition
    let reward: Int

    var requirement: String {
        switch condition {
        case .intact: "取胜，且全员存活。"
        case .within(let rounds): "在 \(rounds) 回合内取胜。"
        case .outflank: "开战时中列留空，左右两列均上阵，且取得胜利。"
        case .coveredRear: "取胜，且结束时后排至少存活一人，每名存活的后排都有同列前锋。"
        }
    }

    func achieved(in report: BattleReport) -> Bool {
        guard report.objectiveMet else { return false }
        switch condition {
        case .intact:
            return report.isFlawless
        case .within(let rounds):
            return report.turns <= rounds
        case .outflank:
            let columns = Set(report.initial.filter { !$0.enemy }.map(\.column))
            return columns == [0, 2]
        case .coveredRear:
            let allies = report.finalBoard.filter { !$0.enemy && $0.alive }
            let rear = allies.filter { !$0.front }
            let fronts = Set(allies.filter(\.front).map(\.column))
            return !rear.isEmpty && rear.allSatisfy { fronts.contains($0.column) }
        }
    }
}

extension StageID {
    var mandate: FieldMandate? {
        switch self {
        case .ferry: .init(title: "全军渡口", condition: .intact, reward: 4)
        case .fireboats: .init(title: "双翼截船", condition: .outflank, reward: 7)
        case .beacon: .init(title: "鼓歇前夺旗", condition: .within(6), reward: 6)
        case .reed: .init(title: "芦荡护送", condition: .coveredRear, reward: 7)
        case .riverBoss: .init(title: "夜江无损", condition: .intact, reward: 12)
        case .post: .init(title: "初闯北岸", condition: .within(5), reward: 5)
        case .granary: .init(title: "两路截仓", condition: .outflank, reward: 8)
        case .scouts: .init(title: "破晓前拔哨", condition: .within(6), reward: 7)
        case .passBoss: .init(title: "护阵破营", condition: .coveredRear, reward: 12)
        case .plankRoad: .init(title: "贴壁进军", condition: .outflank, reward: 7)
        case .winch: .init(title: "落石间隙", condition: .within(7), reward: 8)
        case .snow: .init(title: "雪径相援", condition: .coveredRear, reward: 8)
        case .mist: .init(title: "雾尽之前", condition: .within(7), reward: 8)
        case .gatehouse: .init(title: "横岭整队", condition: .intact, reward: 10)
        case .mountainBoss: .init(title: "剑门双翼", condition: .outflank, reward: 14)
        case .xiaoting: .init(title: "猇亭速胜", condition: .within(6), reward: 8)
        case .fireline: .init(title: "无损断火", condition: .intact, reward: 9)
        case .supplyBoats: .init(title: "两翼截舟", condition: .outflank, reward: 9)
        case .forestBoss: .init(title: "夷陵全归", condition: .coveredRear, reward: 15)
        case .weiBridge: .init(title: "先声夺桥", condition: .within(5), reward: 9)
        case .woodenOx: .init(title: "双翼断道", condition: .outflank, reward: 10)
        case .plainsBoss: .init(title: "秋风完胜", condition: .intact, reward: 18)
        case .sishuiPost: .init(title: "汜水先锋", condition: .within(6), reward: 9)
        case .hulaoBoss: .init(title: "三英破关", condition: .coveredRear, reward: 18)
        case .dangyangBridge: .init(title: "桥头无损", condition: .intact, reward: 10)
        case .changbanBoss: .init(title: "汉津突围", condition: .outflank, reward: 18)
        case .yangpingGate: .init(title: "阳平速破", condition: .within(6), reward: 10)
        case .hanzhongBoss: .init(title: "定军全师", condition: .intact, reward: 20)
        case .xiangyangOut: .init(title: "襄樊两翼", condition: .outflank, reward: 10)
        case .fanchengBoss: .init(title: "水漫樊城", condition: .coveredRear, reward: 20)
        case .xiaoyaoNorth: .init(title: "逍遥速捷", condition: .within(6), reward: 11)
        case .hefeiBoss: .init(title: "江淮全胜", condition: .intact, reward: 22)
        case .lushuiFerry: .init(title: "渡泸无损", condition: .intact, reward: 11)
        case .nanzhongBoss: .init(title: "银坑两翼", condition: .outflank, reward: 22)
        case .hanguPass: .init(title: "函谷破阵", condition: .within(6), reward: 12)
        case .luoyangBoss: .init(title: "定鼎全归", condition: .intact, reward: 26)
        default: nil
        }
    }
}
