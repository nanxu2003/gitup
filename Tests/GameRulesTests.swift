import XCTest
@testable import LittleBanners

@MainActor
final class GameRulesTests: XCTestCase {
    func testContentsAndBothRoutesIntoEachBoss() throws {
        XCTAssertEqual(HeroID.allCases.count, 16)
        let campaigns = ChapterID.allCases.flatMap(CampaignBook.route)
        XCTAssertEqual(ChapterID.allCases.count, 12)
        XCTAssertEqual(Set(campaigns).count, 72)
        XCTAssertEqual(CampaignBook.drills.count, 8)
        XCTAssertEqual(CampaignBook.totalPlayableStages, 80)
        for (idx, stage) in (campaigns + CampaignBook.drills).enumerated() {
            let story = CampaignStory.story(for: stage)
            XCTAssertEqual(story.episodeNumber, "第\(idx + 1)回合", stage.rawValue)
            XCTAssertFalse(story.title.isEmpty, stage.rawValue)
            XCTAssertFalse(story.prologue.isEmpty, stage.rawValue)
            XCTAssertFalse(story.epilogue.line.isEmpty, stage.rawValue)
        }

        for chapter in ChapterID.allCases {
            for branch in [Branch.upper, .lower] {
                let url = temporarySave()
                defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
                var state = GameSave()
                state.expedition = Expedition(chapter: chapter)
                let team = [Unit(.guanyu, star: 2), Unit(.zhangfei, star: 2), Unit(.sunshangxiang, star: 2),
                            Unit(.liubei, star: 2), Unit(.zhouyu, star: 2)]
                state.units = team
                state.lineup = [team[0].id, team[1].id, nil, chapter == .river ? nil : team[3].id, team[2].id, nil]
                try write(state, to: url)
                let store = GameStore(url: url)
                let route = CampaignBook.route(chapter)
                let played = [route[0], route[branch == .upper ? 1 : 2], route[3], route[4], route[5]]
                for (index, stage) in played.enumerated() {
                    if index == 2 { store.place(team[3].id, in: 3) }
                    if index == 4 { store.place(team[4].id, in: 5) }
                    XCTAssertLessThanOrEqual(store.save.lineup.compactMap { $0 }.count, store.campaign.population)
                    XCTAssertTrue(store.campaign.available.contains(stage))
                    store.select(stage)
                    let encounter = try XCTUnwrap(store.begin(stage))
                    if index == 4 {
                        let removed = try XCTUnwrap(CampaignBook.suppression(chapter, branch: branch))
                        XCTAssertTrue(encounter.report.events.contains { $0.text.contains(removed.title + "已被解除") })
                        XCTAssertFalse(encounter.report.events.contains { $0.text == "敌阵 · " + removed.title })
                        let remaining = CampaignBook.encounter(stage).threats.filter { $0 != removed }
                        XCTAssertEqual(remaining.count, 1)
                    }
                    XCTAssertTrue(try XCTUnwrap(store.settle(encounter)).success, stage.rawValue)
                }
                XCTAssertTrue(store.campaign.complete)
                XCTAssertEqual(store.campaign.branch, branch)
                XCTAssertFalse(store.save.clears.contains(route[branch == .upper ? 2 : 1]))
            }
        }
    }

    func testRemainingBossThreatExecutesWhenBattleReachesTrigger() throws {
        let army = [Unit(.zhangfei), Unit(.liubei), Unit(.sunshangxiang)]
        let layout = [nil, army[0], nil, army[1], army[2], nil]
        for chapter in ChapterID.allCases {
            let boss = CampaignBook.encounter(try XCTUnwrap(CampaignBook.route(chapter).last))
            for branch in [Branch.upper, .lower] {
                let suppressed = try XCTUnwrap(CampaignBook.suppression(chapter, branch: branch))
                let remaining = try XCTUnwrap(boss.threats.first { $0 != suppressed })
                let report = Battle.resolve(BattleInput(encounter: boss, lineup: layout, suppressed: suppressed,
                                                        order: .defend, supply: nil))
                XCTAssertTrue(report.events.contains { $0.text == "敌阵 · " + remaining.title })
                XCTAssertFalse(report.events.contains { $0.text == "敌阵 · " + suppressed.title })
            }
        }
    }

    func testPendingBattleRecoveryAndSingleSettlement() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = GameStore(url: url)
        store.select(.ferry)
        store.setSupply(.ward)
        let session = try XCTUnwrap(store.begin(.ferry))
        XCTAssertEqual(store.save.count(.ward), 1)
        let recovered = GameStore(url: url)
        let pending = try XCTUnwrap(recovered.save.pending)
        XCTAssertEqual(pending.id, session.id)
        XCTAssertEqual(pending.report.usedSupply, .ward)
        XCTAssertTrue(try XCTUnwrap(recovered.settle(session)).success)
        let after = GameStore(url: url)
        XCTAssertEqual(after.save.coins, GameSave.startingCoins + 8)
        XCTAssertEqual(after.save.count(.ward), 1)
        XCTAssertNil(after.save.pending)
        XCTAssertEqual(after.campaign.step, 1)
        XCTAssertTrue(after.save.unlocked.contains(.guanyu))
        XCTAssertNotNil(after.settle(session))
        XCTAssertEqual(after.save.coins, GameSave.startingCoins + 8)
        after.claim(.victory)
        after.claim(.victory)
        XCTAssertEqual(after.save.coins, GameSave.startingCoins + 14)
    }

    func testSupplyThatDoesNotTriggerStaysInBag() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        var state = GameSave()
        state.inventory[.cleanse] = 1
        try write(state, to: url)
        let store = GameStore(url: url)
        store.select(.ferry)
        store.setSupply(.cleanse)
        let session = try XCTUnwrap(store.begin(.ferry))
        XCTAssertNil(session.report.usedSupply)
        _ = store.settle(session)
        XCTAssertEqual(store.save.count(.cleanse), 1)
    }

    func testThousandSummonTicketsAndGuaranteedSPlusTenPull() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = GameStore(url: url)
        XCTAssertEqual(store.save.coins, 1000)
        let pulls = store.performSummon(count: 10)
        XCTAssertEqual(pulls.count, 10)
        let expectedBonus = pulls.reduce(0) { $0 + $1.bonusCoins }
        XCTAssertEqual(store.save.coins, 1000 - 10 + expectedBonus)
        XCTAssertEqual(store.save.totalSummons, 10)
        XCTAssertTrue(pulls.contains { $0.hero.rarity == .sp }, "Ten-pull must guarantee at least one S+ hero")
        let reloaded = GameStore(url: url)
        XCTAssertEqual(reloaded.save.coins, 1000 - 10 + expectedBonus)
        XCTAssertEqual(reloaded.save.totalSummons, 10)
    }

    func testFailureReturnsToSamePreparation() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = GameStore(url: url)
        store.select(.ferry)
        for unit in store.save.units where unit.hero != .liubei { store.bench(unit.id) }
        let session = try XCTUnwrap(store.begin(.ferry))
        XCTAssertFalse(try XCTUnwrap(store.settle(session)).success)
        XCTAssertEqual(store.save.coins, GameSave.startingCoins)
        XCTAssertEqual(store.campaign.chosen, .ferry)
        XCTAssertEqual(store.campaign.step, 0)
        XCTAssertTrue(store.canStartCampaignBattle)
    }

    func testRecruitMergePreservesDeployedUnitAndSingleWallet() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        var starting = GameSave()
        starting.coins = 20
        starting.expedition.shop = [.liubei, .liubei, .liubei, .liubei]
        try write(starting, to: url)
        let store = GameStore(url: url)
        let existing = try XCTUnwrap(store.save.equipped[3])
        store.buy(.ward)
        XCTAssertEqual(store.save.coins, 15)
        store.recruit(0)
        store.recruit(1)
        XCTAssertEqual(store.save.equipped[3]?.id, existing.id)
        XCTAssertEqual(store.save.equipped[3]?.star, 2)
        XCTAssertEqual(store.save.coins, 7)
        XCTAssertTrue(store.save.upgraded)
        store.startChapter(.river)
        XCTAssertEqual(store.save.coins, 7)
        XCTAssertEqual(store.save.count(.ward), 2)
    }

    func testPresetWarnsAboutMissingHeroesAndPersists() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = GameStore(url: url)
        let preset = FormationPreset(id: 1, name: "渡口守阵", slots: [.zhangfei, nil, .lvbu, nil, .sunshangxiang, nil])
        store.updatePreset(preset)
        XCTAssertEqual(store.missing(preset), [.lvbu])
        store.apply(preset)
        let restored = GameStore(url: url)
        XCTAssertEqual(restored.save.presets[1].name, "渡口守阵")
        XCTAssertEqual(restored.save.equipped[0]?.hero, .zhangfei)
        XCTAssertNil(restored.save.equipped[2])
        XCTAssertEqual(restored.save.equipped[4]?.hero, .sunshangxiang)
    }

    func testFixedDrillsAndNoRepeatCoinReward() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = GameStore(url: url)
        for id in CampaignBook.drills {
            let first = try XCTUnwrap(store.begin(id))
            let result = try XCTUnwrap(store.settle(first))
            XCTAssertTrue(result.success, id.rawValue)
            XCTAssertGreaterThan(result.coins, 0)
            let repeatAttempt = try XCTUnwrap(store.begin(id))
            XCTAssertEqual(try XCTUnwrap(store.settle(repeatAttempt)).coins, 0)
        }
        XCTAssertEqual(store.campaign.step, 0)
        XCTAssertEqual(store.save.progress(.drills), CampaignBook.drills.count)
    }

    func testMarketGatesFlagAndTitleRewardsPersist() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        var save = GameSave()
        save.coins = 30
        save.clears.insert(.passBoss)
        save.victoriousFactions = Set(Faction.allCases)
        try write(save, to: url)

        let store = GameStore(url: url)
        store.buy(.salve)
        XCTAssertEqual(store.save.coins, 30)
        XCTAssertEqual(store.save.count(.salve), 0)
        store.buy(.crimson)
        store.buy(.crimson)
        XCTAssertEqual(store.save.coins, 15)
        XCTAssertEqual(store.save.count(.crimson), 1)
        store.claim(.pass)
        store.claim(.factions)
        store.wear(.night)

        let reloaded = GameStore(url: url)
        XCTAssertEqual(reloaded.save.flag, .night)
        XCTAssertEqual(reloaded.save.count(.night), 1)
        XCTAssertEqual(reloaded.save.equippedTitle, .factions)
        XCTAssertEqual(reloaded.save.coins, 15)
    }

    func testNewSuppliesWarOrdersAndMilestones() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        var state = GameSave()
        state.coins = 30
        state.inventory[.drum] = 1
        state.inventory[.fireoil] = 1
        state.clears.insert(.ferry)
        try write(state, to: url)

        let store = GameStore(url: url)
        store.select(.ferry)
        store.setOrder(.assault)
        store.setSupply(.drum)
        let reportDrum = Battle.resolve(BattleInput(
            encounter: CampaignBook.encounter(.ferry),
            lineup: store.save.equipped,
            suppressed: nil,
            order: .assault,
            supply: .drum
        ))
        XCTAssertEqual(reportDrum.usedSupply, .drum)
        XCTAssertTrue(reportDrum.events.contains { $0.text.contains("奇袭破锋") })
        XCTAssertTrue(reportDrum.isFlawless)
        XCTAssertGreaterThanOrEqual(reportDrum.ratingStars, 2)

        let reportFireOil = Battle.resolve(BattleInput(
            encounter: CampaignBook.encounter(.ferry),
            lineup: store.save.equipped,
            suppressed: nil,
            order: .mend,
            supply: .fireoil
        ))
        XCTAssertEqual(reportFireOil.usedSupply, .fireoil)
        XCTAssertTrue(reportFireOil.events.contains { $0.text.contains("稳阵续气") })
        XCTAssertTrue(reportFireOil.events.contains { $0.text.contains("灼烧") })

        store.buy(.ward)
        store.buy(.cleanse)
        store.buy(.drum)
        XCTAssertEqual(store.save.progress(.merchant), 3)
        store.claim(.merchant)
        XCTAssertTrue(store.save.claimed.contains(.merchant))

        // Verify MVP combat stats, auto-arrange, and sell-hero economy
        XCTAssertNotNil(reportDrum.mvp)
        XCTAssertGreaterThan(reportDrum.mvp?.damageDealt ?? 0, 0)
        store.autoArrange(against: CampaignBook.encounter(.ferry))
        XCTAssertEqual(store.save.equipped.compactMap { $0 }.count, 3)
        let beforeCoins = store.save.coins
        let unitToSell = try XCTUnwrap(store.save.units.last)
        let expectedRefund = store.sellValue(for: unitToSell)
        store.sell(unitToSell.id)
        XCTAssertEqual(store.save.coins, beforeCoins + expectedRefund)
        XCTAssertEqual(store.save.units.count, 2)
    }

    func testMandateRewardSurvivesRelaunchAndCannotBeCollectedTwice() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = GameStore(url: url)
        store.select(.ferry)
        store.acceptMandate(for: .ferry)
        let session = try XCTUnwrap(store.begin(.ferry))
        let reopened = GameStore(url: url)
        XCTAssertEqual(reopened.save.pending?.acceptedMandate, true)
        let result = try XCTUnwrap(reopened.settle(session))
        XCTAssertEqual(result.mandateAward, 4)
        XCTAssertEqual(result.coins, 12)
        XCTAssertTrue(reopened.save.completedMandates.contains(.ferry))
        XCTAssertEqual(reopened.settle(session)?.mandateAward, 4)
        XCTAssertEqual(reopened.save.coins, GameSave.startingCoins + 12)

        reopened.startChapter(.river)
        reopened.select(.ferry)
        reopened.acceptMandate(for: .ferry)
        let replay = try XCTUnwrap(reopened.begin(.ferry))
        XCTAssertNil(replay.acceptedMandate)
        XCTAssertEqual(reopened.settle(replay)?.coins, 8)
    }

    func testMountainUnlockAndPreviousSaveRemainCompatible() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        var state = GameSave()
        state.coins = 42
        state.clears = [.riverBoss, .passBoss]
        state.expedition = Expedition(chapter: .pass)
        var previousKeys = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any])
        previousKeys.removeValue(forKey: "completedMandates")
        previousKeys.removeValue(forKey: "mountainBranches")
        previousKeys.removeValue(forKey: "commissions")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONSerialization.data(withJSONObject: previousKeys).write(to: url)

        let store = GameStore(url: url)
        XCTAssertEqual(store.save.coins, 42)
        XCTAssertEqual(store.campaign.chapter, .pass)
        XCTAssertTrue(store.save.completedMandates.isEmpty)
        XCTAssertNil(store.save.commissions.active)
        XCTAssertTrue(store.isUnlocked(.mountain))
        store.startChapter(.mountain)
        XCTAssertEqual(store.campaign.chapter, .mountain)
        XCTAssertEqual(store.save.coins, 42)
        XCTAssertEqual(store.campaign.available, [.plankRoad])
        XCTAssertEqual(store.save.equipped.compactMap { $0 }.count, 4)
    }

    func testMountainRaidOnlyHitsRearWithoutLivingCover() throws {
        let encounter = CampaignBook.encounter(.mountainBoss)
        let layout: [LittleBanners.Unit?] = [Unit(.zhangfei, star: 2), Unit(.xiahoudun, star: 2), nil,
                               Unit(.liubei, star: 2), nil, Unit(.huatuo, star: 2)]
        let report = Battle.resolve(BattleInput(encounter: encounter, lineup: layout, suppressed: .rockfall,
                                                order: .defend, supply: nil))
        XCTAssertTrue(report.events.contains { $0.text == "地势 · 石壁掩护" })
        let raid = report.events.filter { $0.text.hasPrefix("背岭奇袭 ·") }
        XCTAssertTrue(raid.contains { $0.text.contains("华佗") })
        XCTAssertFalse(raid.contains { $0.text.contains("刘备") })
    }

    func testCommissionAdvancesOnAdventureOnlyAndPaysOnceAfterRelaunch() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let store = GameStore(url: url)
        let commission = Commission.riverPatrol
        store.accept(.passRelief)
        XCTAssertNil(store.save.commissions.active)
        store.accept(commission)

        let drill = try XCTUnwrap(store.begin(.guardDrill))
        XCTAssertNil(store.settle(drill)?.commissionAdvance)
        store.select(.ferry)
        let first = try XCTUnwrap(store.begin(.ferry))
        XCTAssertEqual(store.settle(first)?.commissionAdvance?.count, 1)
        XCTAssertEqual(store.settle(first)?.commissionAdvance?.count, 1)
        XCTAssertEqual(store.save.commissions.progress(commission), 1)

        store.accept(.ferryEscort)
        let restored = GameStore(url: url)
        XCTAssertEqual(restored.save.commissions.active, .ferryEscort)
        XCTAssertEqual(restored.save.commissions.progress(commission), 1)
        restored.accept(commission)
        restored.startChapter(.river)
        restored.select(.ferry)
        let second = try XCTUnwrap(restored.begin(.ferry))
        XCTAssertEqual(restored.settle(second)?.commissionAdvance?.isComplete, true)
        XCTAssertNil(restored.save.commissions.active)
        let ready = GameStore(url: url)
        let coins = ready.save.coins
        ready.claim(commission)
        ready.claim(commission)
        XCTAssertEqual(ready.save.coins, coins + commission.reward)
        XCTAssertTrue(GameStore(url: url).save.commissions.claimed.contains(commission))
    }

    func testBulkPurchaseWorkshopReservationAndBatchAchievementClaim() throws {
        let url = temporarySave()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        var fixture = GameSave()
        fixture.clears.insert(.ferry)
        fixture.coins = 20
        try write(fixture, to: url)
        let store = GameStore(url: url)

        XCTAssertFalse(store.buy(.crimson, quantity: 2))
        XCTAssertFalse(store.buy(.ward, quantity: 6))
        XCTAssertTrue(store.buy(.ward, quantity: 3))
        XCTAssertEqual(store.save.count(.ward), 4)
        XCTAssertEqual(store.save.coins, 5)
        XCTAssertEqual(store.save.progress(.merchant), 3)

        store.setSupply(.ward)
        store.craft(.oils)
        XCTAssertEqual(store.save.count(.fireoil), 0)
        for _ in 0..<4 { store.craft(.drums) }
        XCTAssertEqual(store.save.count(.ward), 1)
        XCTAssertEqual(store.save.count(.drum), 3)
        XCTAssertEqual(store.campaign.supply, .ward)
        XCTAssertEqual(store.save.coins, 2)

        store.claimAllAchievements()
        store.claimAllAchievements()
        let reloaded = GameStore(url: url)
        XCTAssertEqual(reloaded.save.claimed, [.victory, .merchant])
        XCTAssertEqual(reloaded.save.coins, 2 + Achievement.victory.coins + Achievement.merchant.coins)
        XCTAssertEqual(reloaded.save.count(.drum), 3)
    }

    private func temporarySave() -> URL {
        URL.temporaryDirectory.appending(path: "little-banners-\(UUID())")
            .appending(path: "save.json")
    }

    private func write(_ state: GameSave, to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(state).write(to: url, options: .atomic)
    }
}
