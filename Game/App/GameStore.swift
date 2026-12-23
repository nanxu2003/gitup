import Foundation
import Observation

struct SummonPull: Identifiable, Equatable {
    let id = UUID()
    let hero: HeroID
    let isNew: Bool
    let bonusCoins: Int
}

@MainActor @Observable
final class GameStore {
    private(set) var save: GameSave
    var notice: String?
    @ObservationIgnored private let url: URL

    init(url: URL? = nil) {
        let root = URL.applicationSupportDirectory.appending(path: "LittleBanners", directoryHint: .isDirectory)
        let location = url ?? root.appending(path: "campaign-v1.json")
        self.url = location
        do {
            save = try JSONDecoder().decode(GameSave.self, from: Data(contentsOf: location))
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            save = GameSave()
        } catch {
            let backup = location.appendingPathExtension("backup")
            if let data = try? Data(contentsOf: backup),
               let restored = try? JSONDecoder().decode(GameSave.self, from: data) {
                save = restored
                notice = "已从上一份存档恢复。"
            } else {
                save = GameSave()
                notice = "存档无法读取，已打开一份新档。"
            }
        }
    }

    @discardableResult
    private func commit(_ change: (inout GameSave) -> Void) -> Bool {
        var next = save
        change(&next)
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            if let previous = try? Data(contentsOf: url),
               (try? JSONDecoder().decode(GameSave.self, from: previous)) != nil {
                try previous.write(to: url.appendingPathExtension("backup"), options: .atomic)
            }
            try encoder.encode(next).write(to: url, options: .atomic)
            save = next
            return true
        } catch {
            notice = "保存失败。请检查设备储存空间后重试。"
            return false
        }
    }

    var campaign: Expedition { save.expedition }
    var reserve: [Unit] { save.units.filter { !save.lineup.contains($0.id) } }
    var chosen: Encounter? { campaign.chosen.map(CampaignBook.encounter) }
    var canStartCampaignBattle: Bool { save.pending == nil && chosen != nil && save.lineup.contains { $0 != nil } }

    func closeGuide() { commit { $0.seenGuide = true } }
    func finishPrologue() { commit { $0.seenPrologue = true } }

    func select(_ stage: StageID) {
        guard save.pending == nil, campaign.available.contains(stage), campaign.chosen != stage else { return }
        GameAudio.shared.play(.tap)
        commit { state in
            state.expedition.chosen = stage
            state.expedition.acceptedMandate = nil
        }
    }

    func acceptMandate(for stage: StageID) {
        guard save.pending == nil, campaign.chosen == stage, stage.mandate != nil,
              !save.completedMandates.contains(stage) else { return }
        commit { state in
            state.expedition.acceptedMandate = state.expedition.acceptedMandate == stage ? nil : stage
        }
        GameAudio.shared.play(.tap)
    }

    func isUnlocked(_ chapter: ChapterID) -> Bool {
        chapter.requirement.map(save.clears.contains) ?? true
    }

    func startChapter(_ chapter: ChapterID) {
        guard save.pending == nil, isUnlocked(chapter) else { return }
        GameAudio.shared.play(.battleStart)
        commit { $0.prepareExpedition(chapter) }
    }

    func place(_ unit: UUID, in slot: Int) {
        guard save.pending == nil, save.lineup.indices.contains(slot), save.units.contains(where: { $0.id == unit }) else { return }
        let origin = save.lineup.firstIndex(of: unit)
        if origin == nil, save.lineup[slot] == nil,
           save.lineup.compactMap({ $0 }).count >= campaign.population {
            notice = "当前最多上阵 \(campaign.population) 名武将。可点已有武将的位置换人。"
            return
        }
        GameAudio.shared.play(.tap)
        commit { state in
            let previous = state.lineup[slot]
            state.lineup[slot] = unit
            if let origin, origin != slot { state.lineup[origin] = previous }
        }
    }

    func bench(_ unit: UUID) {
        guard save.pending == nil, let slot = save.lineup.firstIndex(of: unit) else { return }
        GameAudio.shared.play(.tap)
        commit { $0.lineup[slot] = nil }
    }

    func sellValue(for unit: Unit) -> Int {
        max(2, (unit.hero.info.price * (unit.star == 2 ? 3 : 1)) / 2)
    }

    func sell(_ unitId: UUID) {
        guard save.pending == nil, save.units.count > 1,
              let unit = save.units.first(where: { $0.id == unitId }) else {
            notice = "至少保留一名武将，无法遣散。"
            return
        }
        let refund = sellValue(for: unit)
        if commit({ state in
            if let slot = state.lineup.firstIndex(of: unitId) { state.lineup[slot] = nil }
            state.units.removeAll { $0.id == unitId }
            state.coins += refund
        }) {
            GameAudio.shared.play(.coin)
            notice = "已遣散\(unit.hero.info.name)，返还 \(refund) 枚铜钱。"
        }
    }

    func autoArrange(against encounter: Encounter?) {
        guard save.pending == nil, !save.units.isEmpty else { return }
        let sorted = save.units.sorted { a, b in
            if a.star != b.star { return a.star > b.star }
            let pa = a.hero.info.hp + a.hero.info.attack * 4
            let pb = b.hero.info.hp + b.hero.info.attack * 4
            return pa > pb
        }
        let picked = Array(sorted.prefix(campaign.population))
        let frontCandidates = picked.filter { $0.hero.info.role == .guarder }
        let strikers = picked.filter { $0.hero.info.role == .striker }
        let backCandidates = picked.filter { $0.hero.info.role == .strategist || $0.hero.info.role == .support }

        // Prefer center front slot (1) first, or enemy front columns
        let enemyCols = Set((encounter?.enemies ?? []).map { $0.slot % 3 })
        let frontOrder = [1, 0, 2].sorted { (enemyCols.contains($0) ? 0 : 1) < (enemyCols.contains($1) ? 0 : 1) }
        let backOrder = [4, 3, 5]

        var next = Array<UUID?>(repeating: nil, count: 6)
        var frontPool = frontCandidates + strikers
        var backPool = backCandidates

        // Ensure at least 1 frontliner
        if frontPool.isEmpty, let first = backPool.first {
            frontPool.append(first)
            backPool.removeFirst()
        }
        // Keep backline roles in back, overflow into front/back gracefully
        var remaining: [Unit] = []
        for u in frontPool {
            if let slot = frontOrder.first(where: { next[$0] == nil }) {
                next[slot] = u.id
            } else {
                remaining.append(u)
            }
        }
        for u in backPool + remaining {
            if let slot = backOrder.first(where: { next[$0] == nil }) ?? frontOrder.first(where: { next[$0] == nil }) {
                next[slot] = u.id
            }
        }
        if commit({ $0.lineup = next }) {
            GameAudio.shared.play(.recruit)
        }
    }

    func recruit(_ index: Int) {
        guard save.pending == nil, campaign.shop.indices.contains(index), let hero = campaign.shop[index] else { return }
        let cost = hero.info.price
        guard save.coins >= cost else { notice = "铜钱不足，需要 \(cost) 枚。"; return }
        let copies = save.units.filter { $0.hero == hero && $0.star == 1 }
        guard save.units.count < 12 || copies.count == 2 else { notice = "名册已满，合成二星时仍可招募。"; return }
        let merging = copies.count == 2
        if commit({ state in
            state.coins -= cost
            state.expedition.shop[index] = nil
            if copies.count == 2, let first = copies.first {
                let keep = copies.first { state.lineup.contains($0.id) } ?? first
                for old in copies where old.id != keep.id {
                    if let slot = state.lineup.firstIndex(of: old.id) { state.lineup[slot] = nil }
                    state.units.removeAll { $0.id == old.id }
                }
                if let index = state.units.firstIndex(where: { $0.id == keep.id }) {
                    state.units[index].star = 2
                    state.upgraded = true
                }
            } else {
                state.units.append(Unit(hero))
            }
        }) {
            GameAudio.shared.play(merging ? .merge : .recruit)
        }
    }

    func refresh() {
        guard save.pending == nil else { return }
        guard !campaign.lockShop else { notice = "先解锁货架，再刷新招募。"; return }
        guard save.coins >= 2 else { notice = "刷新需要 2 枚铜钱。"; return }
        if commit({ $0.coins -= 2; $0.rollShop() }) {
            GameAudio.shared.play(.coin)
        }
    }

    func toggleLock() {
        guard save.pending == nil else { return }
        GameAudio.shared.play(.tap)
        commit { $0.expedition.lockShop.toggle() }
    }

    func setOrder(_ order: WarOrder?) {
        guard save.pending == nil else { return }
        GameAudio.shared.play(.tap)
        commit { $0.expedition.order = order }
    }

    func setSupply(_ item: Item?) {
        guard save.pending == nil, item.map({ $0.isSupply && save.count($0) > 0 }) ?? true else { return }
        GameAudio.shared.play(.tap)
        commit { $0.expedition.supply = item }
    }

    func itemUnlocked(_ item: Item) -> Bool {
        item.prerequisite.map(save.clears.contains) ?? true
    }

    @discardableResult
    func buy(_ item: Item, quantity: Int = 1) -> Bool {
        guard save.pending == nil, let price = item.price, itemUnlocked(item),
              (1...(item.isSupply ? 5 : 1)).contains(quantity) else { return false }
        guard item.isSupply || save.count(item) == 0 else { notice = "已拥有这面战旗。"; return false }
        let cost = price * quantity
        guard save.coins >= cost else { notice = "铜钱不足，需要 \(cost) 枚。"; return false }
        if commit({
            $0.coins -= cost
            $0.inventory[item, default: 0] += quantity
            $0.shopPurchases += quantity
        }) {
            GameAudio.shared.play(.coin)
            notice = "\(item.name) ×\(quantity) 已放入行囊。"
            return true
        }
        return false
    }

    @discardableResult
    func craft(_ recipe: WorkshopRecipe) -> Bool {
        guard recipe.canCraft(in: save) else { return false }
        if commit({ state in
            state.coins -= recipe.coins
            state.inventory[recipe.input, default: 0] -= 1
            state.inventory[recipe.output, default: 0] += 1
        }) {
            GameAudio.shared.play(.merge)
            return true
        }
        return false
    }

    func accept(_ commission: Commission) {
        guard save.pending == nil, isUnlocked(commission.chapter),
              save.commissions.active != commission,
              save.commissions.progress(commission) < commission.target else { return }
        if commit({ $0.commissions.active = commission }) {
            GameAudio.shared.play(.tap)
        }
    }

    func claim(_ commission: Commission) {
        guard save.pending == nil, save.commissions.canClaim(commission) else { return }
        if commit({ state in
            state.coins += commission.reward
            state.commissions.claim(commission)
        }) {
            GameAudio.shared.play(.coin)
            notice = "已交付「\(commission.title)」，获得 \(commission.reward) 枚铜钱。"
        }
    }

    func wear(_ flag: Item?) {
        guard save.pending == nil, flag.map({ !$0.isSupply && save.count($0) > 0 }) ?? true else { return }
        GameAudio.shared.play(.tap)
        commit { $0.flag = flag }
    }

    func claim(_ achievement: Achievement) {
        guard save.pending == nil, !save.claimed.contains(achievement),
              save.progress(achievement) >= achievement.target else { return }
        grantAchievements([achievement])
    }

    func claimAllAchievements() {
        guard save.pending == nil else { return }
        let available = save.claimableAchievements
        guard !available.isEmpty else { return }
        grantAchievements(available)
    }

    private func grantAchievements(_ achievements: [Achievement]) {
        if commit({ state in
            for achievement in achievements {
                state.claimed.insert(achievement)
                state.coins += achievement.coins
                if let flag = achievement.flag { state.inventory[flag, default: 0] += 1 }
                if achievement.awardsTitle && state.equippedTitle == nil { state.equippedTitle = achievement }
            }
        }) {
            GameAudio.shared.play(.merge)
            if let achievement = achievements.first, achievements.count == 1 {
                notice = "已领取「\(achievement.title)」。"
            } else {
                notice = "已领取 \(achievements.count) 项成就奖励。"
            }
        }
    }

    func equipTitle(_ title: Achievement) {
        guard save.pending == nil, title.awardsTitle, save.claimed.contains(title) else { return }
        GameAudio.shared.play(.tap)
        commit { $0.equippedTitle = title }
    }

    func updatePreset(_ preset: FormationPreset) {
        guard save.pending == nil, save.presets.indices.contains(preset.id), preset.slots.count == 6 else { return }
        let name = preset.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { notice = "请输入编队名称。"; return }
        var clean = preset
        clean.name = String(name.prefix(14))
        GameAudio.shared.play(.tap)
        commit { $0.presets[preset.id] = clean }
    }

    func missing(_ preset: FormationPreset) -> [HeroID] {
        var available = save.units.map(\.hero)
        var result: [HeroID] = []
        for hero in preset.slots.compactMap({ $0 }) {
            if let index = available.firstIndex(of: hero) { available.remove(at: index) }
            else { result.append(hero) }
        }
        return result
    }

    func apply(_ preset: FormationPreset) {
        guard save.pending == nil, preset.slots.count == 6 else { return }
        var pool = save.units.sorted { $0.star > $1.star }
        var result = Array<UUID?>(repeating: nil, count: 6)
        var remaining = campaign.population
        for (slot, hero) in preset.slots.enumerated() {
            guard remaining > 0, let hero, let index = pool.firstIndex(where: { $0.hero == hero }) else { continue }
            result[slot] = pool.remove(at: index).id
            remaining -= 1
        }
        guard result.contains(where: { $0 != nil }) else { notice = "当前名册没有该编队的武将。"; return }
        GameAudio.shared.play(.recruit)
        commit { $0.lineup = result }
    }

    func begin(_ stage: StageID, drillFormation: [Unit?]? = nil) -> BattleSession? {
        guard save.pending == nil else { return save.pending?.stage == stage ? save.pending : nil }
        let encounter = CampaignBook.encounter(stage)
        let roster: [Unit?]
        if let fixed = encounter.trialTeam {
            if let drillFormation {
                let expected = fixed.map(\.hero).sorted { $0.rawValue < $1.rawValue }
                let actual = drillFormation.compactMap { $0?.hero }.sorted { $0.rawValue < $1.rawValue }
                guard drillFormation.count == 6, actual == expected else { return nil }
                roster = drillFormation
            } else {
                roster = (0..<6).map { slot in fixed.first { $0.slot == slot }.map { Unit($0.hero) } }
            }
        } else {
            guard canStartCampaignBattle, campaign.chosen == stage else { return nil }
            roster = save.equipped
        }
        let practice = encounter.trialTeam != nil
        let suppression = encounter.boss ? CampaignBook.suppression(campaign.chapter, branch: campaign.branch) : nil
        let report = Battle.resolve(BattleInput(encounter: encounter, lineup: roster, suppressed: suppression,
                                               order: practice ? nil : campaign.order, supply: practice ? nil : campaign.supply))
        let battle = BattleSession(id: UUID(), stage: stage, chapter: campaign.chapter, report: report,
                                   acceptedMandate: campaign.acceptedMandate == stage ? true : nil,
                                   suppressedThreat: suppression)
        if commit({ $0.pending = battle; $0.last = nil }) {
            GameAudio.shared.play(.battleStart)
            return battle
        }
        return nil
    }

    @discardableResult
    func settle(_ session: BattleSession) -> Settlement? {
        if save.last?.battle.id == session.id { return save.last }
        guard let active = save.pending, active.id == session.id else { return nil }
        let stage = CampaignBook.encounter(active.stage)
        let practice = stage.trialTeam != nil
        let win = active.report.objectiveMet
        let first = !save.clears.contains(active.stage)
        let mandateAward: Int?
        if active.acceptedMandate == true, let mandate = active.stage.mandate {
            mandateAward = !save.completedMandates.contains(active.stage) && mandate.achieved(in: active.report) ? mandate.reward : 0
        } else {
            mandateAward = nil
        }
        let coins = (win && (!practice || first) ? stage.reward : 0) + (mandateAward ?? 0)
        let item: Item? = win && first ? [.ferry: .ward, .chain: .cleanse, .riverBoss: .salve, .gate: .salve, .plankRoad: .ward, .mist: .cleanse, .mountainBoss: .fireoil][active.stage] : nil
        let newHeroes = win ? CampaignBook.unlocks(after: active.stage).filter { !save.unlocked.contains($0) } : []
        let advance = save.commissions.advance(for: active)
        let settlement = Settlement(battle: active, coins: coins, item: item, newHeroes: newHeroes,
                                    mandateAward: mandateAward, commissionAdvance: advance)
        let result = commit { state in
            if let supply = active.report.usedSupply {
                state.inventory[supply] = max(0, state.count(supply) - 1)
                state.expedition.supply = nil
                state.suppliesTriggered += 1
            }
            if win {
                if let advance { state.commissions.record(advance) }
                state.clears.insert(active.stage)
                state.coins += coins
                if let mandateAward, mandateAward > 0 { state.completedMandates.insert(active.stage) }
                state.totalBattlesWon += 1
                if active.report.isFlawless && !practice {
                    state.flawlessClears.insert(active.stage)
                }
                let prevBest = state.bestTurns[active.stage] ?? Int.max
                state.bestTurns[active.stage] = min(prevBest, active.report.turns)
                if let item { state.inventory[item, default: 0] += 1 }
                state.unlocked.formUnion(newHeroes)
                if !practice {
                    state.victoriousFactions.formUnion(active.report.initial.filter { !$0.enemy }.map { $0.hero.info.faction })
                    if state.expedition.step == 1 {
                        let second = CampaignBook.route(state.expedition.chapter)[1]
                        state.expedition.branch = active.stage == second ? .upper : .lower
                    }
                    if active.stage == CampaignBook.route(state.expedition.chapter).last,
                       let branch = state.expedition.branch {
                        state.recordBranchClear(chapter: state.expedition.chapter, branch: branch)
                    }
                    state.expedition.step += 1
                    state.expedition.chosen = nil
                    state.expedition.acceptedMandate = nil
                    if !state.expedition.lockShop { state.rollShop() }
                }
            }
            state.last = settlement
            state.pending = nil
        }
        return result ? settlement : nil
    }

    /// Perform 1 or 10 offline summons spending copper coins directly (1 coin per draw, 10 coins per 10-pull).
    @discardableResult
    func performSummon(count: Int) -> [SummonPull] {
        guard count > 0, save.coins >= count else { return [] }
        let spPool = HeroID.allCases.filter { $0.rarity == .sp }
        let aPool = HeroID.allCases.filter { $0.rarity == .a }
        let bPool = HeroID.allCases.filter { $0.rarity == .b }

        var pulls: [SummonPull] = []
        commit { state in
            state.coins -= count
            state.totalSummons += count
            var guaranteedSPlus = false

            for i in 0..<count {
                state.pityCounter += 1
                let needPity = (state.pityCounter >= 10) || (count == 10 && i == count - 1 && !guaranteedSPlus)
                let hero: HeroID
                if needPity {
                    let lockedSP = spPool.filter { !state.unlocked.contains($0) }
                    hero = (lockedSP.randomElement() ?? spPool.randomElement()) ?? .lvbu
                    state.pityCounter = 0
                    guaranteedSPlus = true
                } else {
                    let roll = Int.random(in: 0..<100)
                    if roll < 12 {
                        hero = spPool.randomElement() ?? .lvbu
                        state.pityCounter = 0
                        guaranteedSPlus = true
                    } else if roll < 40 {
                        hero = aPool.randomElement() ?? .zhangliao
                    } else {
                        hero = bPool.randomElement() ?? .zhangfei
                    }
                }
                let isNew = !state.unlocked.contains(hero)
                state.unlocked.insert(hero)
                let bonus = isNew ? 0 : hero.rarity.duplicateCoins
                state.coins += bonus
                pulls.append(SummonPull(hero: hero, isNew: isNew, bonusCoins: bonus))
            }

            // Place the highest-rarity pull first so S+ shines at the top-left of the 2-3-3-2 grid (matching Promo #5)
            pulls.sort { lhs, rhs in
                if lhs.hero.rarity.stars != rhs.hero.rarity.stars {
                    return lhs.hero.rarity.stars > rhs.hero.rarity.stars
                }
                return lhs.isNew && !rhs.isNew
            }
        }
        return pulls
    }
}
