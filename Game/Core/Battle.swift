import Foundation

struct Unit: Codable, Equatable, Identifiable {
    let id: UUID
    let hero: HeroID
    var star: Int
    init(_ hero: HeroID, star: Int = 1, id: UUID = UUID()) {
        self.id = id
        self.hero = hero
        self.star = star
    }
}

struct BattleInput {
    let encounter: Encounter
    let lineup: [Unit?]
    let suppressed: Threat?
    let order: WarOrder?
    let supply: Item?
}

struct Fighter: Codable, Identifiable {
    let id: Int
    let hero: HeroID
    let enemy: Bool
    let slot: Int
    let maxHealth: Int
    var health: Int
    var attack: Int
    var shield = 0
    var charge = 0
    var burn = 0
    var slow = 0
    var stagger = false

    var alive: Bool { health > 0 }
    var front: Bool { slot < 3 }
    var column: Int { slot % 3 }
}

enum BattleEventKind: String, Codable {
    case info, attack, skill, heal, shield, burn, threat, defeat
}

struct BattleEvent: Codable, Identifiable {
    let id: Int
    let turn: Int
    let text: String
    let key: Bool
    let actor: Int?
    let target: Int?
    let board: [Fighter]
    var kind: BattleEventKind = .info
    var delta: Int = 0
    var skillTitle: String? = nil

    enum CodingKeys: String, CodingKey {
        case id, turn, text, key, actor, target, board, kind, delta, skillTitle
    }

    init(id: Int, turn: Int, text: String, key: Bool, actor: Int?, target: Int?, board: [Fighter],
         kind: BattleEventKind = .info, delta: Int = 0, skillTitle: String? = nil) {
        self.id = id
        self.turn = turn
        self.text = text
        self.key = key
        self.actor = actor
        self.target = target
        self.board = board
        self.kind = kind
        self.delta = delta
        self.skillTitle = skillTitle
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(Int.self, forKey: .id)
        turn = try c.decode(Int.self, forKey: .turn)
        text = try c.decode(String.self, forKey: .text)
        key = try c.decode(Bool.self, forKey: .key)
        actor = try c.decodeIfPresent(Int.self, forKey: .actor)
        target = try c.decodeIfPresent(Int.self, forKey: .target)
        board = try c.decode([Fighter].self, forKey: .board)
        kind = try c.decodeIfPresent(BattleEventKind.self, forKey: .kind) ?? .info
        delta = try c.decodeIfPresent(Int.self, forKey: .delta) ?? 0
        skillTitle = try c.decodeIfPresent(String.self, forKey: .skillTitle)
    }
}

struct FighterCombatStats: Codable, Identifiable {
    let id: Int
    let hero: HeroID
    let enemy: Bool
    var damageDealt: Int = 0
    var healingDone: Int = 0
    var shieldGranted: Int = 0
    var kills: Int = 0

    var score: Int { damageDealt + healingDone + shieldGranted + kills * 40 }
}

struct BattleReport: Codable {
    let won: Bool
    let objectiveMet: Bool
    let turns: Int
    let initial: [Fighter]
    let events: [BattleEvent]
    let usedSupply: Item?
    var stats: [FighterCombatStats] = []

    enum CodingKeys: String, CodingKey {
        case won, objectiveMet, turns, initial, events, usedSupply, stats
    }

    init(won: Bool, objectiveMet: Bool, turns: Int, initial: [Fighter], events: [BattleEvent],
         usedSupply: Item?, stats: [FighterCombatStats] = []) {
        self.won = won
        self.objectiveMet = objectiveMet
        self.turns = turns
        self.initial = initial
        self.events = events
        self.usedSupply = usedSupply
        self.stats = stats
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        won = try c.decode(Bool.self, forKey: .won)
        objectiveMet = try c.decode(Bool.self, forKey: .objectiveMet)
        turns = try c.decode(Int.self, forKey: .turns)
        initial = try c.decode([Fighter].self, forKey: .initial)
        events = try c.decode([BattleEvent].self, forKey: .events)
        usedSupply = try c.decodeIfPresent(Item.self, forKey: .usedSupply)
        stats = try c.decodeIfPresent([FighterCombatStats].self, forKey: .stats) ?? []
    }

    var finalBoard: [Fighter] { events.last?.board ?? initial }
    var allyInitialCount: Int { initial.filter { !$0.enemy }.count }
    var allySurvivingCount: Int { finalBoard.filter { !$0.enemy && $0.alive }.count }
    var isFlawless: Bool { objectiveMet && allyInitialCount > 0 && allySurvivingCount == allyInitialCount }
    var ratingStars: Int {
        guard objectiveMet else { return 0 }
        if isFlawless && turns <= 6 { return 3 }
        if isFlawless || allySurvivingCount * 2 >= max(1, allyInitialCount) { return 2 }
        return 1
    }
    var allyStats: [FighterCombatStats] {
        stats.filter { !$0.enemy }.sorted { $0.score > $1.score }
    }
    var mvp: FighterCombatStats? { allyStats.first }
}

struct Battle {
    private let input: BattleInput
    private var units: [Fighter] = []
    private var stats: [FighterCombatStats] = []
    private var events: [BattleEvent] = []
    private var turn = 0
    private var usedSupply: Item?
    private var combo = false
    private var cleansedWithMedicine = false

    init(_ input: BattleInput) {
        self.input = input
    }

    static func resolve(_ input: BattleInput) -> BattleReport {
        var battle = Self(input)
        return battle.run()
    }

    private mutating func run() -> BattleReport {
        for (slot, unit) in input.lineup.enumerated() {
            guard let unit else { continue }
            add(unit.hero, at: slot, enemy: false, strength: unit.star == 2 ? 1.58 : 1)
        }
        for enemy in input.encounter.enemies {
            add(enemy.hero, at: enemy.slot, enemy: true, strength: input.encounter.strength)
        }
        let initial = units
        openBattle()
        applyTerrain()
        while turn < 16, !living(enemy: true).isEmpty, !living(enemy: false).isEmpty {
            turn += 1
            applyTerrain()
            for threat in input.encounter.threats where threat.turn == turn && threat != input.suppressed {
                apply(threat)
            }
            let order = units.indices.filter { units[$0].alive }.sorted {
                let lhs = units[$0].hero.info.speed - (units[$0].slow > 0 ? 12 : 0)
                let rhs = units[$1].hero.info.speed - (units[$1].slow > 0 ? 12 : 0)
                return lhs == rhs ? units[$0].id < units[$1].id : lhs > rhs
            }
            for actor in order where units[actor].alive {
                guard !living(enemy: !units[actor].enemy).isEmpty else { break }
                if units[actor].stagger {
                    units[actor].stagger = false
                    note("\(units[actor].hero.info.name) 失去一次行动", actor: actor, kind: .info)
                    continue
                }
                if let target = alignedTarget(actor) {
                    hit(target, amount: units[actor].attack, actor: actor, label: "普通攻击")
                }
                units[actor].charge += 1
                if units[actor].charge >= 3 && !living(enemy: !units[actor].enemy).isEmpty {
                    units[actor].charge = 0
                    cast(actor)
                } else {
                    note("\(units[actor].hero.info.name) 蓄力")
                }
            }
            if !living(enemy: true).isEmpty && !living(enemy: false).isEmpty {
                for target in units.indices where units[target].alive {
                    if units[target].burn > 0 {
                        units[target].burn -= 1
                        hit(target, amount: 11, actor: nil, label: "灼烧", key: false, kind: .burn)
                    }
                    units[target].slow = max(0, units[target].slow - 1)
                }
                if turn == 1 {
                    for index in units.indices where units[index].alive && units[index].hero.info.faction == .wu {
                        let friends = living(enemy: units[index].enemy)
                        if Set(friends.map { units[$0].hero }.filter { $0.info.faction == .wu }).count >= 2 {
                            units[index].charge += 1
                        }
                    }
                    note("首轮交锋结束")
                }
            }
        }
        let won = living(enemy: true).isEmpty && !living(enemy: false).isEmpty
        let objectiveMet: Bool
        switch input.encounter.objective {
        case .victory: objectiveMet = won
        case .backline: objectiveMet = won && living(enemy: false).contains { units[$0].hero == .sunshangxiang && !units[$0].front }
        case .fast(let limit): objectiveMet = won && turn <= limit
        case .combo: objectiveMet = won && combo
        case .cleanse: objectiveMet = won && cleansedWithMedicine
        case .flank:
            let columns = Set(living(enemy: false).map { units[$0].column })
            objectiveMet = won && columns.contains(0) && columns.contains(2)
        }
        let result = objectiveMet ? "交锋告捷" : won ? "击败敌阵，演武目标尚未达成" : "本阵失利"
        note(result, key: true, kind: objectiveMet ? .skill : .defeat)
        return BattleReport(won: won, objectiveMet: objectiveMet, turns: turn, initial: initial,
                            events: events, usedSupply: usedSupply, stats: stats)
    }

    private mutating func add(_ hero: HeroID, at slot: Int, enemy: Bool, strength: Double) {
        let info = hero.info
        let health = Int(Double(info.hp) * strength)
        let id = units.count
        units.append(Fighter(id: id, hero: hero, enemy: enemy, slot: slot,
                             maxHealth: health, health: health, attack: Int(Double(info.attack) * strength)))
        stats.append(FighterCombatStats(id: id, hero: hero, enemy: enemy))
    }

    private func living(enemy: Bool) -> [Int] {
        units.indices.filter { units[$0].alive && units[$0].enemy == enemy }
    }

    private func activeFaction(_ faction: Faction, enemy: Bool) -> Bool {
        Set(units.filter { $0.enemy == enemy && $0.hero.info.faction == faction }.map(\.hero)).count >= 2
    }

    private func alignedTarget(_ actor: Int) -> Int? {
        let targets = living(enemy: !units[actor].enemy)
        let front = targets.filter { units[$0].front }
        return (front.isEmpty ? targets : front).min {
            let origin = units[actor].column
            let left = abs(units[$0].column - origin)
            let right = abs(units[$1].column - origin)
            return left == right ? units[$0].slot < units[$1].slot : left < right
        }
    }

    private func weakest(_ candidates: [Int], relative: Bool = false) -> Int? {
        candidates.min {
            if relative {
                return units[$0].health * units[$1].maxHealth < units[$1].health * units[$0].maxHealth
            }
            return units[$0].health < units[$1].health
        }
    }

    private mutating func note(_ text: String, key: Bool = false, actor: Int? = nil, target: Int? = nil,
                               kind: BattleEventKind = .info, delta: Int = 0, skillTitle: String? = nil) {
        events.append(BattleEvent(id: events.count, turn: turn, text: text, key: key,
                                  actor: actor, target: target, board: units,
                                  kind: kind, delta: delta, skillTitle: skillTitle))
    }

    private mutating func openBattle() {
        for index in units.indices {
            let side = units[index].enemy
            switch units[index].hero.info.faction {
            case .shu where activeFaction(.shu, enemy: side): units[index].shield += 18
            case .qun where activeFaction(.qun, enemy: side): units[index].attack += 7
            default: break
            }
        }
        if let suppressed = input.suppressed {
            note("前哨战果 · \(suppressed.title)已被解除", key: true, kind: .shield)
        }
        if let order = input.order {
            switch order {
            case .defend:
                let targets = living(enemy: false).filter { units[$0].front }
                for index in targets { units[index].shield += 25 }
                if !targets.isEmpty { note("军令 · \(order.name)", key: true, kind: .shield, delta: 25) }
            case .rally:
                let targets = living(enemy: false).filter { !units[$0].front }
                for index in targets { units[index].charge += 1 }
                if !targets.isEmpty { note("军令 · \(order.name)", key: true, kind: .skill) }
            case .disrupt:
                let targets = living(enemy: true).filter { units[$0].column == 1 }
                for index in targets { units[index].slow = 1 }
                if !targets.isEmpty { note("军令 · \(order.name)", key: true, kind: .threat) }
            case .assault:
                if let ace = living(enemy: false).max(by: { units[$0].attack < units[$1].attack }) {
                    units[ace].attack += 8
                    note("军令 · \(order.name)", key: true, actor: ace, target: ace, kind: .skill, delta: 8)
                }
            case .mend:
                let targets = living(enemy: false)
                for index in targets { units[index].shield += 15 }
                if !targets.isEmpty { note("军令 · \(order.name)", key: true, kind: .shield, delta: 15) }
            }
        }
        switch input.supply {
        case .ward:
            let targets = living(enemy: false).filter { units[$0].front }
            for index in targets { units[index].shield += 22 }
            if !targets.isEmpty { consume(.ward) }
        case .drum:
            let targets = living(enemy: false)
            for index in targets { units[index].charge += 1 }
            if !targets.isEmpty { consume(.drum) }
        case .fireoil:
            let targets = living(enemy: true).filter { units[$0].front }
            let chosen = targets.isEmpty ? living(enemy: true) : targets
            for index in chosen { status(index, burn: 2) }
            if !chosen.isEmpty { consume(.fireoil) }
        default:
            break
        }
    }

    private mutating func consume(_ item: Item) {
        usedSupply = item
        note("补给 · \(item.name)已生效", key: true, kind: .shield)
    }

    private mutating func hit(_ target: Int, amount: Int, actor: Int?, label: String, key: Bool = false, kind: BattleEventKind = .attack) {
        guard units[target].alive else { return }
        let effective = units[target].hero.info.faction == .wei && activeFaction(.wei, enemy: units[target].enemy)
            ? amount * 88 / 100 : amount
        let shield = min(effective, units[target].shield)
        let health = min(units[target].health, effective - shield)
        units[target].shield -= shield
        units[target].health -= health
        if let actor, stats.indices.contains(actor) {
            stats[actor].damageDealt += (health + shield)
            if !units[target].alive { stats[actor].kills += 1 }
        }
        let name = actor.map { units[$0].hero.info.name + " · " } ?? ""
        let suffix = units[target].alive ? "" : "，退场"
        let damage = shield > 0 ? "生命 −\(health) · 护盾 −\(shield)" : "生命 −\(health)"
        let eventKind: BattleEventKind = !units[target].alive ? .defeat : kind
        note("\(name)\(label) · \(units[target].hero.info.name) \(damage)\(suffix)",
             key: key || !units[target].alive, actor: actor, target: target, kind: eventKind, delta: -(health + shield))
        if !units[target].enemy, units[target].alive, health > 0, units[target].health * 2 <= units[target].maxHealth,
           usedSupply == nil, input.supply == .salve {
            heal(target, amount: 38)
            consume(.salve)
        }
    }

    private mutating func heal(_ target: Int, amount: Int) {
        units[target].health = min(units[target].maxHealth, units[target].health + amount)
    }

    private mutating func status(_ target: Int, burn: Int = 0, slow: Int = 0) {
        guard units[target].alive else { return }
        units[target].burn = max(units[target].burn, burn)
        units[target].slow = max(units[target].slow, slow)
        if !units[target].enemy, usedSupply == nil, input.supply == .cleanse, burn > 0 || slow > 0 {
            units[target].burn = 0
            units[target].slow = 0
            consume(.cleanse)
        }
    }

    private mutating func applyTerrain() {
        guard let terrain = input.encounter.terrain, terrain.activates(turn: turn) else { return }
        switch terrain {
        case .flanks:
            for index in units.indices where units[index].alive && units[index].front && units[index].column != 1 {
                units[index].shield += 24
            }
        case .fog:
            for index in units.indices where units[index].alive && units[index].column == 1 {
                status(index, slow: 1)
            }
        case .wildfire:
            for index in units.indices where units[index].alive && !units[index].front {
                status(index, burn: 1)
            }
        case .starlight:
            for index in units.indices where units[index].alive && !units[index].front {
                units[index].charge += 1
            }
        }
        note("地势 · \(terrain.title)", key: true, kind: .threat)
    }

    private mutating func apply(_ threat: Threat) {
        let friends = living(enemy: false)
        let foes = living(enemy: true)
        switch threat {
        case .columnFire:
            for index in friends where units[index].column == 1 { status(index, burn: 2) }
        case .reserve:
            if let free = (3..<6).first(where: { slot in !foes.contains(where: { units[$0].slot == slot }) }) {
                add(.zhangliao, at: free, enemy: true, strength: 0.62)
            }
        case .ward:
            for index in foes where units[index].front { units[index].shield += 33 }
        case .barrage:
            for index in friends where !units[index].front {
                hit(index, amount: 22, actor: nil, label: threat.title, kind: .threat)
                status(index, slow: 2)
            }
        case .rockfall:
            for index in friends where units[index].column == 1 {
                hit(index, amount: 34, actor: nil, label: threat.title, kind: .threat)
                status(index, slow: 2)
            }
        case .raid:
            let cover = Set(friends.filter { units[$0].front }.map { units[$0].column })
            for index in friends where !units[index].front && !cover.contains(units[index].column) {
                hit(index, amount: 48, actor: nil, label: threat.title, kind: .threat)
            }
        case .wildfireSpread:
            for index in friends where units[index].front {
                hit(index, amount: 18, actor: nil, label: threat.title, kind: .burn)
                status(index, burn: 2)
            }
        case .forestAmbush:
            if let victim = weakest(friends) {
                hit(victim, amount: 44, actor: nil, label: threat.title, kind: .threat)
                status(victim, slow: 2)
            }
        case .eightTrigrams:
            for index in foes { units[index].shield += 24 }
            for index in friends where units[index].column == 1 { status(index, slow: 2) }
        case .starBarrage:
            for index in friends {
                hit(index, amount: 20, actor: nil, label: threat.title, kind: .threat)
            }
        }
        note("敌阵 · \(threat.title)", key: true, kind: .threat, skillTitle: threat.title)
    }

    private mutating func cast(_ actor: Int) {
        let hero = units[actor].hero
        let friends = living(enemy: units[actor].enemy)
        let foes = living(enemy: !units[actor].enemy)
        let attack = units[actor].attack
        let label = hero.info.skill
        note("\(hero.info.name) · \(label)", key: true, actor: actor, kind: .skill, skillTitle: label)
        switch hero {
        case .liubei:
            if let target = weakest(friends, relative: true) {
                heal(target, amount: 56)
                units[target].shield += 14
                if stats.indices.contains(actor) { stats[actor].healingDone += 56; stats[actor].shieldGranted += 14 }
                note("\(units[target].hero.info.name)恢复生命并获得护盾", key: true, actor: actor, target: target, kind: .heal, delta: 56)
            }
        case .guanyu:
            let fronts = foes.filter { units[$0].front }
            for target in fronts.isEmpty ? foes : fronts { hit(target, amount: attack * 135 / 100, actor: actor, label: label, kind: .skill) }
        case .zhangfei:
            let back = friends.filter { !units[$0].front }
            for target in back { units[target].shield += 36 }
            if stats.indices.contains(actor) { stats[actor].shieldGranted += back.count * 36 }
            note("后排获得护阵盾", key: true, actor: actor, kind: .shield, delta: 36)
        case .zhugeliang:
            if !units[actor].enemy && foes.contains(where: { units[$0].burn > 0 }) {
                combo = true
                note("奥义配合 · 东风接火", key: true, actor: actor, kind: .skill, skillTitle: "东风接火")
            }
            for target in foes { hit(target, amount: attack * 75 / 100, actor: actor, label: label, kind: .skill) }
        case .caocao:
            for target in friends {
                units[target].attack += 9
                units[target].shield += 12
            }
            if stats.indices.contains(actor) { stats[actor].shieldGranted += friends.count * 12 }
            note("友军获得鼓舞与护盾", key: true, actor: actor, kind: .shield, delta: 12)
        case .xiahoudun:
            units[actor].shield += 48
            if stats.indices.contains(actor) { stats[actor].shieldGranted += 48 }
            if let target = alignedTarget(actor) { hit(target, amount: attack, actor: actor, label: label, kind: .skill) }
        case .zhangliao:
            for _ in 0..<2 {
                if let target = weakest(living(enemy: !units[actor].enemy)) {
                    hit(target, amount: attack, actor: actor, label: label, kind: .skill)
                }
            }
        case .sunshangxiang:
            if let target = weakest(foes.filter { !units[$0].front }) ?? weakest(foes) {
                hit(target, amount: attack * 185 / 100, actor: actor, label: label, kind: .skill)
            }
        case .zhouyu:
            if let target = alignedTarget(actor) {
                let column = units[target].column
                for index in foes where units[index].column == column {
                    hit(index, amount: attack, actor: actor, label: label, kind: .burn)
                    status(index, burn: 2)
                }
                note("这一列陷入灼烧", key: true, actor: actor, target: target, kind: .burn)
            }
        case .lusu:
            for target in friends { heal(target, amount: 22) }
            if let target = weakest(friends, relative: true) { units[target].shield += 22 }
            if stats.indices.contains(actor) { stats[actor].healingDone += friends.count * 22; stats[actor].shieldGranted += 22 }
            note("全队恢复生命", key: true, actor: actor, kind: .heal, delta: 22)
        case .lvbu:
            if let target = alignedTarget(actor) { hit(target, amount: attack * 210 / 100, actor: actor, label: label, kind: .skill) }
        case .diaochan:
            if let target = weakest(foes) {
                units[target].stagger = true
                note("\(units[target].hero.info.name)下次行动被打断", key: true, actor: actor, target: target, kind: .skill)
            }
        case .zhaoyun:
            let behind = foes.first { !units[$0].front && units[$0].column == units[actor].column }
            if let target = behind ?? alignedTarget(actor) {
                hit(target, amount: attack * 160 / 100, actor: actor, label: label, kind: .skill)
            }
        case .zhanghe:
            if let target = alignedTarget(actor) {
                let column = units[target].column
                for index in foes where units[index].column == column {
                    hit(index, amount: attack * 95 / 100, actor: actor, label: label, kind: .skill)
                    status(index, slow: 2)
                }
                note("目标一列陷入迟滞", key: true, actor: actor, target: target)
            }
        case .luxun:
            let burning = foes.filter { units[$0].burn > 0 }
            if burning.isEmpty {
                if let target = alignedTarget(actor) {
                    hit(target, amount: attack, actor: actor, label: label, kind: .skill)
                    status(target, burn: 2)
                    note("续燃 · \(units[target].hero.info.name)遭到点燃", key: true, actor: actor, target: target, kind: .burn)
                }
            } else {
                for target in burning {
                    units[target].burn = 0
                    hit(target, amount: attack * 115 / 100, actor: actor, label: "引爆灼烧", key: true, kind: .burn)
                }
            }
        case .huatuo:
            let afflicted = friends.filter { units[$0].burn > 0 || units[$0].slow > 0 || units[$0].stagger }
            if let target = weakest(afflicted, relative: true) ?? weakest(friends, relative: true) {
                if !afflicted.isEmpty && !units[actor].enemy { cleansedWithMedicine = true }
                units[target].burn = 0
                units[target].slow = 0
                units[target].stagger = false
                let before = units[target].health
                heal(target, amount: 46)
                let restored = units[target].health - before
                stats[actor].healingDone += restored
                note(afflicted.isEmpty ? "药针 · \(units[target].hero.info.name)恢复生命" : "祛疾 · \(units[target].hero.info.name)解除负面状态",
                     key: true, actor: actor, target: target, kind: .heal, delta: restored)
            }
        }
    }
}
