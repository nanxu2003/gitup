import XCTest

@MainActor
final class PlayerFlowTests: XCTestCase {
    func testFirstBattleShopBagCodexAndAchievement() {
        let app = XCUIApplication()
        app.launchEnvironment["LITTLE_BANNERS_TEST_SAVE"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.staticTexts["赤壁夜渡"].firstMatch.waitForExistence(timeout: 8))
        screenshot("01-冒险")
        app.buttons["ferry"].tap()
        XCTAssertTrue(app.buttons["start-battle"].waitForExistence(timeout: 5))
        screenshot("02-备战")
        app.buttons["start-battle"].tap()
        XCTAssertTrue(app.buttons["skip-battle"].waitForExistence(timeout: 5))
        app.buttons["暂停"].tap()
        XCTAssertTrue(app.buttons["继续"].waitForExistence(timeout: 5))
        screenshot("03-交锋")
        app.buttons["skip-battle"].tap()
        XCTAssertEqual(app.staticTexts["battle-outcome"].label, "交锋告捷")
        screenshot("04-战果")
        app.buttons["close-settlement"].tap()
        XCTAssertTrue(app.buttons["fireboats"].waitForExistence(timeout: 5))
        app.tabBars.buttons["坊市"].tap()
        XCTAssertTrue(app.buttons["buy-ward"].waitForExistence(timeout: 5))
        XCTAssertTrue(["铜钱 1,008", "铜钱 1008"].contains(app.descendants(matching: .any).matching(identifier: "coin-balance").firstMatch.label))
        let bag = app.buttons["open-bag"]
        let workshop = app.buttons["open-workshop"]
        XCTAssertEqual(bag.frame.minY, workshop.frame.minY, accuracy: 1)
        XCTAssertEqual(bag.frame.width, workshop.frame.width, accuracy: 1)
        XCTAssertEqual(bag.frame.height, workshop.frame.height, accuracy: 1)
        screenshot("05-坊市")
        app.buttons["buy-ward"].tap()
        XCTAssertTrue(app.buttons["confirm-purchase"].waitForExistence(timeout: 5))
        app.buttons["confirm-purchase"].tap()
        if app.alerts.buttons["好"].waitForExistence(timeout: 3) { app.alerts.buttons["好"].tap() }
        bag.tap()
        XCTAssertTrue(app.buttons.containing(.staticText, identifier: "护阵符").firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["持有 3"].exists)
        screenshot("06-行囊")
        app.tabBars.buttons["武将"].tap()
        XCTAssertTrue(app.staticTexts["7 / 16 名已解锁"].waitForExistence(timeout: 5))
        screenshot("07-图鉴")
        app.buttons["编队"].tap()
        app.buttons.containing(.staticText, identifier: "常备一阵").firstMatch.tap()
        XCTAssertTrue(app.textFields["preset-name"].exists)
        app.buttons["使用当前阵容"].tap()
        app.buttons["保存"].tap()
        if app.alerts.buttons["好"].waitForExistence(timeout: 3) { app.alerts.buttons["好"].tap() }
        app.buttons["apply-preset"].tap()
        XCTAssertTrue(app.staticTexts["已套用，可返回备战"].exists)
        screenshot("08-编队")
        app.tabBars.buttons["功绩"].tap()
        let firstVictory = app.buttons["claim-victory"]
        XCTAssertTrue(firstVictory.waitForExistence(timeout: 5))
        if !firstVictory.isHittable { app.swipeUp() }
        firstVictory.tap()
        if app.alerts.buttons["好"].waitForExistence(timeout: 3) { app.alerts.buttons["好"].tap() }
        XCTAssertFalse(firstVictory.isEnabled)
        screenshot("09-功绩")
    }

    func testInterruptedBattleResumesUsingSameSave() {
        let app = XCUIApplication()
        let save = UUID().uuidString
        app.launchEnvironment["LITTLE_BANNERS_TEST_SAVE"] = save
        app.launch()
        XCTAssertTrue(app.buttons["ferry"].waitForExistence(timeout: 5))
        app.buttons["ferry"].tap()
        app.buttons["start-battle"].tap()
        XCTAssertTrue(app.buttons["skip-battle"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["继续未结算的交锋"].waitForExistence(timeout: 5))
        app.buttons["继续未结算的交锋"].tap()
        app.buttons["skip-battle"].tap()
        XCTAssertEqual(app.staticTexts["battle-outcome"].label, "交锋告捷")
        app.buttons["close-settlement"].tap()
        XCTAssertTrue(app.buttons["fireboats"].waitForExistence(timeout: 5))
    }

    func testEqualRouteCardsAndFieldMandateFlow() {
        let app = XCUIApplication()
        app.launchEnvironment["LITTLE_BANNERS_TEST_SAVE"] = UUID().uuidString
        app.launch()
        let mountain = app.buttons["剑门风起"]
        XCTAssertTrue(mountain.waitForExistence(timeout: 8))
        mountain.tap()
        let left = app.buttons["winch"]
        let right = app.buttons["snow"]
        XCTAssertTrue(left.exists)
        XCTAssertTrue(right.exists)
        XCTAssertEqual(left.frame.minY, right.frame.minY, accuracy: 1)
        XCTAssertEqual(left.frame.width, right.frame.width, accuracy: 1)
        XCTAssertEqual(left.frame.height, right.frame.height, accuracy: 1)
        screenshot("10-剑门")
        if !left.isHittable { app.swipeUp() }
        left.tap()
        XCTAssertTrue(app.staticTexts["石壁掩护"].exists)
        XCTAssertTrue(app.staticTexts["通关后"].exists || app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "落石")).firstMatch.exists)
        screenshot("11-地势侦察")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["赤壁夜渡"].tap()
        app.buttons["ferry"].tap()
        app.buttons["战书"].tap()
        let mandate = app.buttons["accept-mandate"]
        if !mandate.isHittable { app.swipeUp() }
        XCTAssertTrue(mandate.waitForExistence(timeout: 5))
        mandate.tap()
        screenshot("12-战书")
        app.buttons["start-battle"].tap()
        XCTAssertTrue(app.buttons["skip-battle"].waitForExistence(timeout: 5))
        app.buttons["skip-battle"].tap()
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "战书达成")).firstMatch.exists ||
                      app.descendants(matching: .any).matching(identifier: "mandate-result").firstMatch.exists)
        screenshot("13-战书结算")
    }

    func testMountainOpeningBattleAndUnlock() {
        let app = XCUIApplication()
        app.launchEnvironment["LITTLE_BANNERS_TEST_SAVE"] = UUID().uuidString
        app.launchEnvironment["LITTLE_BANNERS_TEST_CHAPTER"] = "mountain"
        app.launch()
        let opening = app.buttons["plankRoad"]
        XCTAssertTrue(opening.waitForExistence(timeout: 8))
        opening.tap()
        let start = app.buttons["start-battle"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()
        let skip = app.buttons["skip-battle"]
        XCTAssertTrue(skip.waitForExistence(timeout: 5))
        app.buttons["暂停"].tap()
        XCTAssertTrue(app.buttons["继续"].waitForExistence(timeout: 5))
        screenshot("14-剑门交锋")
        skip.tap()
        XCTAssertEqual(app.staticTexts["battle-outcome"].label, "交锋告捷")
        XCTAssertTrue(app.staticTexts["图鉴已解锁 · 赵云"].exists)
        app.buttons["close-settlement"].tap()
        XCTAssertTrue(app.buttons["winch"].waitForExistence(timeout: 5))
    }

    func testCommissionsAndWorkshopFeedTheSameAdventure() {
        let app = XCUIApplication()
        app.launchEnvironment["LITTLE_BANNERS_TEST_SAVE"] = UUID().uuidString
        app.launch()
        let commissions = app.buttons["open-commissions"]
        app.tabBars.buttons["功绩"].tap()
        XCTAssertTrue(commissions.waitForExistence(timeout: 5))
        commissions.tap()
        let escort = app.buttons["commission-ferryEscort"]
        XCTAssertTrue(escort.waitForExistence(timeout: 5))
        escort.tap()
        XCTAssertTrue(app.staticTexts["进行中"].waitForExistence(timeout: 5))
        screenshot("15-军务委托")

        app.tabBars.buttons["冒险"].tap()
        app.buttons["ferry"].tap()
        app.buttons["start-battle"].tap()
        XCTAssertTrue(app.buttons["skip-battle"].waitForExistence(timeout: 5))
        app.buttons["skip-battle"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["commission-result"].firstMatch.waitForExistence(timeout: 5))
        screenshot("16-委托结算")
        app.buttons["close-settlement"].tap()
        XCTAssertTrue(app.buttons["fireboats"].waitForExistence(timeout: 5))

        app.tabBars.buttons["功绩"].tap()
        if !escort.exists { commissions.tap() }
        XCTAssertTrue(escort.waitForExistence(timeout: 5))
        XCTAssertEqual(escort.label, "交付委托")
        escort.tap()
        if app.alerts.buttons["好"].waitForExistence(timeout: 3) { app.alerts.buttons["好"].tap() }
        XCTAssertTrue(app.staticTexts["已交付"].exists)

        app.tabBars.buttons["坊市"].tap()
        let workshop = app.buttons["open-workshop"]
        XCTAssertTrue(workshop.waitForExistence(timeout: 5))
        workshop.tap()
        let craft = app.buttons["craft-drums"]
        XCTAssertTrue(craft.waitForExistence(timeout: 5))
        craft.tap()
        app.buttons["确认改制"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["crafted-item"].firstMatch.waitForExistence(timeout: 5))
        screenshot("17-补给工坊")
    }

    func testSettingsPagesAndLocalFeedbackDraft() {
        let app = XCUIApplication()
        app.launchEnvironment["LITTLE_BANNERS_TEST_SAVE"] = UUID().uuidString
        app.launch()
        let settings = app.buttons["open-settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
        XCTAssertTrue(app.buttons["setting-privacy"].waitForExistence(timeout: 5))
        screenshot("18-设置")

        for (id, header, name) in [
            ("about", "超凡三国", "19-关于我们"),
            ("terms", "使用本游戏", "20-用户协议"),
            ("privacy", "本机保存的数据", "21-隐私协议"),
            ("help", "如何开始冒险", "22-使用帮助")
        ] {
            let page = app.buttons["setting-\(id)"]
            XCTAssertTrue(page.waitForExistence(timeout: 5))
            page.tap()
            XCTAssertTrue(app.staticTexts[header].firstMatch.waitForExistence(timeout: 5))
            screenshot(name)
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }

        let feedback = app.buttons["setting-feedback"]
        feedback.tap()
        let editor = app.textViews["feedback-text"]
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        editor.tap()
        editor.typeText("Balance suggestion")
        let keyboardDone = app.buttons["收起键盘"]
        if keyboardDone.exists { keyboardDone.tap() }
        let save = app.buttons["save-feedback"]
        if !save.isHittable { app.swipeUp() }
        save.tap()
        XCTAssertTrue(app.staticTexts["草稿已保存"].waitForExistence(timeout: 5))
        screenshot("23-反馈和建议")

        app.terminate()
        app.launch()
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
        feedback.tap()
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        XCTAssertEqual(editor.value as? String, "Balance suggestion")
        let clear = app.buttons["clear-feedback"]
        if !clear.isHittable { app.swipeUp() }
        clear.tap()
        app.buttons["清除草稿"].tap()
        XCTAssertTrue(app.staticTexts["本机草稿已清除"].waitForExistence(timeout: 5))
    }

    func testSplashPrologueAndThirtyFiveStageAtlas() {
        let app = XCUIApplication()
        app.launchEnvironment["LITTLE_BANNERS_TEST_SAVE"] = UUID().uuidString
        app.launchEnvironment["LITTLE_BANNERS_TEST_INTRO"] = "1"
        app.launch()

        // 1. Launch Splash Screen
        let enterBtn = app.buttons["splash-enter"]
        XCTAssertTrue(enterBtn.waitForExistence(timeout: 8))
        screenshot("24-启动闪屏")
        enterBtn.tap()

        // 2. Opening Story Dialogue Cutscene (Typewriter + 3D Page Turn + Auto-Advance)
        let nextBtn = app.buttons["prologue-next"]
        XCTAssertTrue(nextBtn.waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts["1 / 4"].waitForExistence(timeout: 3))
        screenshot("25-开场对白")

        // Manual flip from beat 1 -> beat 2
        nextBtn.tap()
        if !app.staticTexts["2 / 4"].waitForExistence(timeout: 2) {
            nextBtn.tap()
        }
        XCTAssertTrue(app.staticTexts["2 / 4"].waitForExistence(timeout: 4))

        // Enable auto-play and verify hands-free advance from beat 2 -> beat 3
        let autoBtn = app.buttons["prologue-autoplay"]
        XCTAssertTrue(autoBtn.waitForExistence(timeout: 3))
        autoBtn.tap()
        XCTAssertTrue(app.staticTexts["自动"].waitForExistence(timeout: 2), "Auto-play label should switch to 自动")
        screenshot("25b-开场自动翻页")
        XCTAssertTrue(app.staticTexts["3 / 4"].waitForExistence(timeout: 6))
        screenshot("25c-开场第三幕")

        app.buttons["skip-prologue"].tap()

        // 3. Home Screen -> Open 12-Chapter 80-Stage World Campaign Atlas
        let atlasBtn = app.buttons["open-atlas"]
        XCTAssertTrue(atlasBtn.waitForExistence(timeout: 6))
        atlasBtn.tap()
        XCTAssertTrue(app.staticTexts["十二卷演义 · 全境八十关"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["第1回合"].waitForExistence(timeout: 3))
        screenshot("26-全境图卷")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // 4. Open 演武场 (Screenshot #4 replication)
        let arenaBtn = app.buttons["open-arena"]
        XCTAssertTrue(arenaBtn.waitForExistence(timeout: 5))
        arenaBtn.tap()
        XCTAssertTrue(app.staticTexts["演武场"].firstMatch.waitForExistence(timeout: 5))
        screenshot("27-演武场")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // 5. Open 千抽点将台 & Execute 10-Pull (Screenshot #5 replication)
        app.tabBars.buttons["千抽"].tap()
        let tenBtn = app.buttons["summon-ten"]
        XCTAssertTrue(tenBtn.waitForExistence(timeout: 5))
        screenshot("28-千抽点将台")
        tenBtn.tap()
        XCTAssertTrue(app.buttons["summon-ten-again"].waitForExistence(timeout: 5))
        screenshot("29-千抽十连结果")
    }

    private func screenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
