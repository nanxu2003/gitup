import SwiftUI

struct BattleView: View {
    let store: GameStore
    let session: BattleSession
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    @Environment(\.scenePhase) private var phase

    @State private var frame = 0
    @State private var paused = false
    @State private var speed = 1
    @State private var inspecting: Fighter?
    @State private var result: Settlement?
    @State private var exitPrompt = false

    // Dynamic Combat Motion & VFX State
    @State private var slotCenters: [SlotKey: CGPoint] = [:]
    @State private var activeFX: ActiveCombatFX?
    @State private var fxProgress: CGFloat = 0
    @State private var lungeFighterId: Int?
    @State private var lungeVector: CGSize = .zero
    @State private var lungeTilt: Double = 0
    @State private var impactTargetId: Int?
    @State private var impactFlashColor: Color?
    @State private var targetShakeCounter: [Int: CGFloat] = [:]
    @State private var arenaShakeCounter: CGFloat = 0
    @State private var cutInHero: HeroID?
    @State private var cutInTitle: String?
    @State private var cutInQuote: String?
    @State private var idleBreath = false

    private var isUITesting: Bool {
        ProcessInfo.processInfo.environment["LITTLE_BANNERS_TEST_SAVE"] != nil
    }

    private var scenario: Encounter { CampaignBook.encounter(session.stage) }
    private var event: BattleEvent? { frame > 0 ? session.report.events[frame - 1] : nil }
    private var fighters: [Fighter] { event?.board ?? session.report.initial }
    private var enemyAlive: Int { fighters.filter { $0.enemy && $0.alive }.count }
    private var enemyTotal: Int { fighters.filter { $0.enemy }.count }
    private var allyAlive: Int { fighters.filter { !$0.enemy && $0.alive }.count }
    private var allyTotal: Int { fighters.filter { !$0.enemy }.count }

    var body: some View {
        NavigationStack {
            if let result {
                SettlementView(result: result, close: { dismiss() })
            } else {
                battlefield
            }
        }
        .interactiveDismissDisabled()
        .task(id: paused || phase != .active || inspecting != nil) {
            guard !paused, phase == .active, inspecting == nil else { return }
            while result == nil, frame < session.report.events.count {
                let nextEvent = session.report.events[frame]
                let stepDelayMs: Int
                if frame == 0 {
                    stepDelayMs = 480
                } else if nextEvent.skillTitle != nil {
                    stepDelayMs = 740
                } else if nextEvent.kind == .attack || nextEvent.kind == .skill || nextEvent.kind == .heal || nextEvent.kind == .shield || nextEvent.kind == .burn || nextEvent.kind == .defeat {
                    stepDelayMs = 520
                } else {
                    stepDelayMs = 240
                }

                // Trigger 2-beat choreography for the upcoming combat event
                await triggerChoreography(for: nextEvent, totalMs: max(110, stepDelayMs / speed))
                guard !Task.isCancelled, result == nil, !paused, phase == .active, inspecting == nil else { return }
            }
            if result == nil && frame == session.report.events.count { finish() }
        }
        .confirmationDialog("暂停并返回冒险？", isPresented: $exitPrompt, titleVisibility: .visible) {
            Button("保留交锋并返回") { dismiss() }
            Button("取消", role: .cancel) { paused = false }
        } message: {
            Text("这场交锋已保存，下次可从开场继续。")
        }
        .sheet(item: $inspecting) { fighter in
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 12) {
                            UnitTile(hero: fighter.hero, vital: fighter)
                                .frame(width: 94)
                            VStack(alignment: .leading, spacing: 5) {
                                Text(fighter.hero.info.name)
                                    .font(.system(.title2, design: .serif, weight: .black))
                                    .foregroundStyle(Ink.inkDark)
                                Text("\(fighter.hero.info.faction.rawValue) · \(fighter.hero.info.role.rawValue)")
                                    .font(.caption.bold())
                                    .foregroundStyle(fighter.hero.info.faction.color)
                                Text("生命 \(fighter.health)/\(fighter.maxHealth) · 护盾 \(fighter.shield)")
                                    .font(.caption.bold().monospacedDigit())
                                    .foregroundStyle(Ink.green)
                                Text("攻击 \(fighter.attack) · 蓄力 \(fighter.charge)/3")
                                    .font(.caption.bold().monospacedDigit())
                                    .foregroundStyle(Ink.vermilion)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .gameCard(.cardParchment)

                        VStack(alignment: .leading, spacing: 6) {
                            SectionTitle(title: "招牌技 · \(fighter.hero.info.skill)", detail: fighter.hero.info.effect)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .gameCard(.cardActive)
                    }
                    .scenePadding()
                }
                .inkPage(backdrop: .hall)
                .navigationTitle("阵中武将")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    GameNavTitle(title: "阵中武将")
                    ToolbarItem(placement: .confirmationAction) {
                        Button("完成") { inspecting = nil }.foregroundStyle(Ink.vermilion)
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }

    // MARK: - 2-Beat Combat Choreography (Lunge/Projectile -> Impact/Shake/Damage)

    private func triggerChoreography(for nextEvent: BattleEvent, totalMs: Int) async {
        let boardBefore = fighters
        let actorUnit = nextEvent.actor.flatMap { id in boardBefore.first(where: { $0.id == id }) ?? nextEvent.board.first(where: { $0.id == id }) }
        let targetUnit = nextEvent.target.flatMap { id in boardBefore.first(where: { $0.id == id }) ?? nextEvent.board.first(where: { $0.id == id }) }

        let fromPt = actorUnit.flatMap { slotCenters[SlotKey(enemy: $0.enemy, slot: $0.slot)] }
        let toPt = targetUnit.flatMap { slotCenters[SlotKey(enemy: $0.enemy, slot: $0.slot)] }

        let isActionEvent = (nextEvent.kind != .info) || nextEvent.skillTitle != nil

        // Beat 1: Wind-up / Lunge / Launch Projectile / Skill Cut-In
        if !reducedMotion && isActionEvent {
            if let skillTitle = nextEvent.skillTitle {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                    cutInHero = actorUnit?.hero
                    cutInTitle = skillTitle
                    cutInQuote = actorUnit?.hero.info.quote
                }
                arenaShakeCounter += 1
            } else {
                cutInTitle = nil
            }

            if let actor = actorUnit {
                lungeFighterId = actor.id
                if !actor.hero.isRangedAttacker, let from = fromPt, let to = toPt, nextEvent.kind == .attack || nextEvent.kind == .skill || nextEvent.kind == .defeat {
                    // Melee dash 54% of the exact vector toward target!
                    let dx = (to.x - from.x) * 0.54
                    let dy = (to.y - from.y) * 0.54
                    lungeVector = CGSize(width: dx, height: dy)
                    lungeTilt = dx >= 0 ? 10 : -10
                } else {
                    // Ranged / Caster step-up & aura pop
                    lungeVector = CGSize(width: 0, height: actor.enemy ? 10 : -10)
                    lungeTilt = actor.enemy ? -4 : 4
                }
            }

            let style = actorUnit?.hero.attackFXStyle(for: nextEvent.kind) ?? (nextEvent.kind == .burn ? .fireball : .threatStrike)
            let popup = popupLabel(for: nextEvent)
            let durationSec = max(0.24, Double(totalMs) / 1000.0 * 0.92)
            fxProgress = 0
            activeFX = ActiveCombatFX(
                id: nextEvent.id,
                from: fromPt,
                to: toPt,
                style: style,
                popupText: popup.text,
                popupColor: popup.color,
                isHeavy: nextEvent.skillTitle != nil || nextEvent.kind == .defeat || abs(nextEvent.delta) >= 45
            )
            withAnimation(.linear(duration: durationSec)) {
                fxProgress = 1.0
            }

            // Wait beat 1 (~38% of action duration) for dash/projectile flight before impact
            let beat1 = max(50, Int(Double(totalMs) * 0.36))
            do { try await Task.sleep(for: .milliseconds(beat1)) } catch { return }
            guard !Task.isCancelled, !paused, phase == .active, inspecting == nil else { return }
        }

        // Beat 2: Impact! Advance board state, flash & shake target, play sound!
        frame += 1
        playAudio(for: nextEvent)

        if !reducedMotion, let target = targetUnit {
            impactTargetId = target.id
            switch nextEvent.kind {
            case .heal: impactFlashColor = Ink.jadeBright
            case .shield: impactFlashColor = Ink.shieldBlue
            case .burn, .threat: impactFlashColor = Color.orange
            default: impactFlashColor = Ink.vermilion
            }
            if nextEvent.delta < 0 || nextEvent.kind == .defeat || nextEvent.kind == .burn || nextEvent.kind == .threat {
                targetShakeCounter[target.id, default: 0] += 1
            }
        }

        // Return attacker cleanly back to slot while impact sparks finish
        let beat2a = max(60, Int(Double(totalMs) * 0.30))
        do { try await Task.sleep(for: .milliseconds(beat2a)) } catch { return }
        guard !Task.isCancelled else { return }

        lungeVector = .zero
        lungeTilt = 0
        lungeFighterId = nil
        impactFlashColor = nil

        let beat2b = max(50, Int(Double(totalMs) * 0.34))
        do { try await Task.sleep(for: .milliseconds(beat2b)) } catch { return }
        guard !Task.isCancelled else { return }

        if cutInTitle != nil {
            withAnimation(.easeOut(duration: 0.16)) { cutInTitle = nil }
        }
    }

    private func popupLabel(for ev: BattleEvent) -> (text: String?, color: Color) {
        guard ev.delta != 0 else { return (nil, Ink.gold) }
        if ev.delta < 0 {
            let suffix = ev.kind == .defeat ? " 破!" : (abs(ev.delta) >= 50 ? "!" : "")
            return ("\(ev.delta)\(suffix)", ev.kind == .burn ? Color.orange : Color(red: 1.0, green: 0.34, blue: 0.24))
        }
        if ev.kind == .heal {
            return ("+\(ev.delta)", Ink.jadeBright)
        }
        if ev.kind == .shield {
            return ("盾 +\(ev.delta)", Ink.shieldBlue)
        }
        return (nil, Ink.gold)
    }

    // MARK: - Screenshot #3 Replication: 青山灵瀑 · 双阵竖版激战 (Left Allies vs Right Enemies)

    private var actionOrderUnits: [Fighter] {
        fighters.filter(\.alive).sorted { $0.hero.info.speed > $1.hero.info.speed }
    }

    private var battlefield: some View {
        VStack(spacing: 6) {
            // 1. Top VS Header Bar (Matching Screenshot #3: Left Faction/Power vs Right Stage/Round)
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    // Left Ally Faction & Power Pill
                    HStack(spacing: 6) {
                        Image(fighters.first(where: { !$0.enemy })?.hero.info.faction.crestAsset ?? "crest_shu")
                            .resizable().scaledToFit().frame(width: 24, height: 24)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("超凡主公")
                                .font(.system(size: 11, weight: .black, design: .serif))
                                .foregroundStyle(Ink.paper)
                            Text("我方 \(allyAlive)/\(allyTotal)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Ink.jadeBright)
                        }
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background { NineSliceBox(kind: .logBar) }

                    Spacer(minLength: 2)

                    // Center Turn Counter
                    Text("第 \(max(1, event?.turn ?? 1))/12 回合")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Ink.paper)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background { NineSliceBox(kind: .tagVermilion) }

                    Spacer(minLength: 2)

                    // Right Enemy Stage & Count Pill
                    HStack(spacing: 6) {
                        VStack(alignment: .trailing, spacing: 1) {
                            Text(scenario.name)
                                .font(.system(size: 11, weight: .black, design: .serif))
                                .foregroundStyle(Ink.gold)
                                .lineLimit(1)
                            Text("敌阵 \(enemyAlive)/\(enemyTotal)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Color(red: 1.0, green: 0.62, blue: 0.56))
                        }
                        Image(fighters.first(where: { $0.enemy })?.hero.info.faction.crestAsset ?? "crest_wei")
                            .resizable().scaledToFit().frame(width: 24, height: 24)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background { NineSliceBox(kind: .logBar) }
                }

                // Action-Order Speed Strip (Matching Screenshot #3 top mini-portrait bar)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        Text("先手序")
                            .font(.system(size: 9, weight: .black))
                            .foregroundStyle(Ink.gold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background { NineSliceBox(kind: .logBar) }

                        ForEach(actionOrderUnits) { u in
                            let active = (lungeFighterId == u.id || event?.actor == u.id)
                            Portrait(hero: u.hero)
                                .frame(width: active ? 26 : 22, height: active ? 26 : 22)
                                .clipShape(.rect(cornerRadius: 5))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(active ? Ink.gold : (u.enemy ? Ink.vermilion : Ink.jadeBright), lineWidth: active ? 2 : 1.2)
                                )
                        }
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)

            Spacer(minLength: 4)

            // 2. Left 3x2 Ally Squad vs Right 3x2 Enemy Squad across Jade Waterfall Clearing (Screenshot #3!)
            ZStack {
                HStack(alignment: .center, spacing: 10) {
                    // LEFT: Player Squad (Far-left back row [3,4,5], Inner-left front row [0,1,2])
                    VStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { row in
                            HStack(spacing: 6) {
                                battleSpot(slot: row + 3, enemy: false)
                                battleSpot(slot: row, enemy: false)
                            }
                        }
                    }

                    // Center misty waterfall clash lane
                    VStack(spacing: 6) {
                        Image("ico_battle")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 22, height: 22)
                            .shadow(color: Ink.gold.opacity(0.8), radius: 6)
                    }
                    .frame(width: 22)
                    .accessibilityHidden(true)

                    // RIGHT: Enemy Squad (Inner-right front row [0,1,2], Far-right back row [3,4,5])
                    VStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { row in
                            HStack(spacing: 6) {
                                battleSpot(slot: row, enemy: true)
                                battleSpot(slot: row + 3, enemy: true)
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)

                // Native 60/120Hz Projectiles, Crescent Slashes, Shockwaves, Sparks & Floating Combat Numbers
                if let fx = activeFX {
                    BattleFXCanvas(fx: fx, progress: paused ? 0.56 : fxProgress)
                        .id(fx.id)
                }

                // Dramatic Ultimate Skill / Boss Threat Cut-In Banner
                if let title = cutInTitle {
                    SkillCutInBanner(hero: cutInHero, title: title, subtitle: cutInQuote)
                        .transition(.asymmetric(
                            insertion: .move(edge: .leading).combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)
                        ))
                        .zIndex(50)
                }
            }
            .coordinateSpace(name: "battle-arena")
            .onPreferenceChange(SlotCenterPreferenceKey.self) { centers in
                slotCenters = centers
            }
            .modifier(ShakeEffect(shakes: arenaShakeCounter, amplitude: 5.0))
            .animation(.easeOut(duration: 0.28), value: arenaShakeCounter)

            Spacer(minLength: 4)

            // 3. Live Battle Log Ticker + Bottom Ally Spirit Portrait Strip (Screenshot #3!)
            VStack(spacing: 6) {
                HStack(spacing: 9) {
                    Image("ico_scroll")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .accessibilityHidden(true)
                    Text(event?.text ?? "两军列阵青山灵瀑，战鼓齐鸣！")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(event?.key == true ? Ink.gold : Ink.paper)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                    Spacer(minLength: 0)
                    if let flag = store.save.flag {
                        Image("item-\(flag.rawValue)")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .accessibilityLabel(flag.name)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 38, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background { NineSliceBox(kind: .logBar) }
                .accessibilityIdentifier("battle-event")

                // Bottom Ally Hero Energy Portrait Strip (Matching Screenshot #3 bottom portraits!)
                HStack(spacing: 8) {
                    ForEach(fighters.filter { !$0.enemy }) { ally in
                        VStack(spacing: 2) {
                            ZStack(alignment: .bottomTrailing) {
                                Portrait(hero: ally.hero)
                                    .frame(width: 36, height: 36)
                                    .clipShape(.circle)
                                    .saturation(ally.alive ? 1.0 : 0.0)
                                    .opacity(ally.alive ? 1.0 : 0.45)
                                    .overlay(
                                        Circle().stroke(
                                            ally.charge >= 3 ? Ink.gold : (ally.alive ? Ink.jadeBright : Color.gray),
                                            lineWidth: ally.charge >= 3 ? 2.5 : 1.5
                                        )
                                    )
                                Text("\(ally.charge)/3")
                                    .font(.system(size: 8, weight: .black, design: .rounded))
                                    .foregroundStyle(Ink.ground)
                                    .padding(.horizontal, 3)
                                    .background(ally.charge >= 3 ? Ink.gold : Ink.paper, in: Capsule())
                                    .offset(x: 4, y: 2)
                            }
                            Text(ally.hero.info.name)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Ink.paper)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background { NineSliceBox(kind: .logBar) }

                if frame >= session.report.events.count && result == nil {
                    Button("重试结算", action: finish).buttonStyle(PressedButton(accented: true))
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 6)
        }
        .onAppear {
            if !reducedMotion && !isUITesting {
                withAnimation(.easeInOut(duration: 1.35).repeatForever(autoreverses: true)) {
                    idleBreath = true
                }
            }
        }
        .background {
            if session.chapter == .mountain || session.chapter == .hanzhong {
                GameBackdrop(kind: .mountain)
            } else {
                GameBackdrop(kind: .jadeArena)
            }
        }
        .navigationTitle(scenario.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            GameNavTitle(title: scenario.name)
            ToolbarItem(placement: .topBarLeading) {
                Button("返回", systemImage: "chevron.backward") {
                    paused = true
                    exitPrompt = true
                }
                .foregroundStyle(Ink.gold)
            }
        }
        .safeAreaInset(edge: .bottom) { controls }
    }

    private func battleSpot(slot: Int, enemy: Bool) -> some View {
        let unit = fighters.last { $0.slot == slot && $0.enemy == enemy }
        let isActor = unit != nil && (lungeFighterId == unit?.id || event?.actor == unit?.id)
        let isTarget = unit != nil && (impactTargetId == unit?.id || event?.target == unit?.id)
        let haloColor: Color = enemy
            ? (isActor ? Ink.gold : Color(red: 1.0, green: 0.36, blue: 0.20))
            : (isActor ? Ink.gold : Color(red: 0.24, green: 0.88, blue: 1.0))

        return ZStack(alignment: .bottom) {
            // Ethereal Cyan / Crimson Ground Aura Ring (Matching Screenshot #3 glowing unit halos!)
            if let u = unit, u.alive {
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [haloColor.opacity(isActor ? 0.82 : 0.48), haloColor.opacity(0.14), .clear],
                            center: .center, startRadius: 3, endRadius: 36
                        )
                    )
                    .frame(width: 72, height: 22)
                    .overlay(
                        Ellipse().stroke(haloColor.opacity(0.75), lineWidth: isActor ? 2 : 1)
                            .frame(width: 62, height: 16)
                    )
                    .offset(y: 4)
                    .accessibilityHidden(true)
            }

            cell(slot: slot, enemy: enemy)
                .frame(width: 74, height: 92)
        }
        .frame(width: 74, height: 96)
    }

    private func cell(slot: Int, enemy: Bool) -> some View {
        let unit = fighters.last { $0.slot == slot && $0.enemy == enemy }
        let isActor = unit != nil && (lungeFighterId == unit?.id || event?.actor == unit?.id)
        let isTarget = unit != nil && (impactTargetId == unit?.id || event?.target == unit?.id)
        let marker: Color? = isTarget ? Ink.vermilion : (isActor ? Ink.gold : nil)

        let thisLunge: CGSize = (unit?.id == lungeFighterId) ? lungeVector : .zero
        let thisTilt: Double = (unit?.id == lungeFighterId) ? lungeTilt : (unit?.id == impactTargetId && impactFlashColor != nil ? (enemy ? -6 : 6) : 0)
        let thisFlash: Color? = (unit?.id == impactTargetId) ? impactFlashColor : nil
        let thisShake: CGFloat = unit.map { targetShakeCounter[$0.id, default: 0] } ?? 0
        let sign: CGFloat = ((slot + (enemy ? 1 : 0)) % 2 == 0) ? 1 : -1
        let breathY: CGFloat = (!reducedMotion && unit?.alive == true && lungeFighterId != unit?.id && idleBreath) ? (2.4 * sign) : 0

        return Button {
            if unit != nil { GameAudio.shared.play(.tap) }
            inspecting = unit
        } label: {
            UnitTile(
                hero: unit?.hero,
                vital: unit,
                marker: marker,
                isActor: isActor,
                isTarget: isTarget,
                compact: true,
                lungeOffset: thisLunge,
                tiltDegrees: thisTilt,
                idleOffsetY: breathY,
                hitShake: thisShake,
                hitFlashColor: thisFlash
            )
            .background(
                GeometryReader { geo in
                    let frame = geo.frame(in: .named("battle-arena"))
                    Color.clear.preference(
                        key: SlotCenterPreferenceKey.self,
                        value: [SlotKey(enemy: enemy, slot: slot): CGPoint(x: frame.midX, y: frame.midY)]
                    )
                }
            )
        }
        .buttonStyle(.plain)
        .disabled(unit == nil)
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button(paused ? "继续" : "暂停", systemImage: paused ? "play.fill" : "pause.fill") {
                GameAudio.shared.play(.tap)
                paused.toggle()
            }
            .buttonStyle(PressedButton(accented: false, wood: true))

            Button("x\(speed)", systemImage: "speedometer") {
                GameAudio.shared.play(.tap)
                speed = speed == 1 ? 2 : (speed == 2 ? 5 : 1)
            }
            .buttonStyle(PressedButton(accented: false))
            .accessibilityLabel("播放速度 \(speed) 倍")

            Spacer(minLength: 0)

            Button("跳过") {
                GameAudio.shared.play(.tap)
                frame = session.report.events.count
                finish()
            }
            .buttonStyle(PressedButton(accented: true))
            .accessibilityIdentifier("skip-battle")
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background { NineSliceBox(kind: .topBar).ignoresSafeArea(edges: .bottom) }
    }

    private func playAudio(for event: BattleEvent) {
        switch event.kind {
        case .attack: GameAudio.shared.play(.hit)
        case .skill: GameAudio.shared.play(.skill)
        case .heal: GameAudio.shared.play(.heal)
        case .shield: GameAudio.shared.play(.shield)
        case .burn, .threat: GameAudio.shared.play(.threat)
        case .defeat: GameAudio.shared.play(.hit)
        case .info: break
        }
    }

    private func finish() {
        if let settled = store.settle(session) {
            GameAudio.shared.play(settled.success ? .victory : .defeat)
            result = settled
        }
    }
}

struct SettlementView: View {
    let result: Settlement
    let close: () -> Void
    @State private var allEvents = false

    private var scenario: Encounter { CampaignBook.encounter(result.battle.stage) }
    private var events: [BattleEvent] {
        allEvents ? result.battle.report.events : result.battle.report.events.filter(\.key)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Victory / Defeat Painted Scroll Banner
                VStack(spacing: 10) {
                    Image(result.success ? "emblem_victory" : "emblem_defeat")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 88, height: 88)
                        .shadow(color: .black.opacity(0.32), radius: 6, y: 3)
                        .accessibilityHidden(true)

                    Text(result.success ? (scenario.boss ? "全章告捷" : "交锋告捷") :
                            result.won ? "演武未达成" : "本阵失利")
                        .font(.system(.largeTitle, design: .serif, weight: .black))
                        .foregroundStyle(result.success ? Ink.vermilion : Ink.inkDark)
                        .accessibilityIdentifier("battle-outcome")

                    if result.success {
                        HStack(spacing: 6) {
                            ForEach(0..<3, id: \.self) { idx in
                                Image(systemName: idx < result.battle.report.ratingStars ? "star.fill" : "star")
                                    .font(.title3)
                                    .foregroundStyle(idx < result.battle.report.ratingStars ? Ink.goldDeep : Ink.inkSub.opacity(0.35))
                            }
                        }
                    }

                    Text("\(scenario.name) · 共 \(result.battle.report.turns) 回合" + (result.battle.report.isFlawless ? " · 全军无恙" : ""))
                        .font(.subheadline.bold())
                        .foregroundStyle(Ink.inkSub)

                    // Rewards & Hero Unlocks
                    VStack(spacing: 8) {
                        if result.coins > 0 {
                            HStack(spacing: 6) {
                                Image("ico_coin").resizable().scaledToFit().frame(width: 22, height: 22)
                                Text("铜钱 +\(result.coins)")
                                    .font(.system(.headline, design: .rounded, weight: .black))
                                    .foregroundStyle(Ink.gold)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background { NineSliceBox(kind: .logBar) }
                        }

                        if let item = result.item {
                            HStack(spacing: 8) {
                                ItemIllustration(item: item, size: 36)
                                Text("行囊新增 · \(item.name)")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(Ink.green)
                            }
                        }

                        ForEach(result.newHeroes) { hero in
                            HStack(spacing: 10) {
                                Portrait(hero: hero).frame(width: 38, height: 38).clipShape(.rect(cornerRadius: 7))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("图鉴已解锁 · \(hero.info.name)")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(Ink.vermilion)
                                    Text("\(hero.info.title) · 招牌技「\(hero.info.skill)」")
                                        .font(.caption2.bold())
                                        .foregroundStyle(Ink.inkSub)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .gameCard(.cardActive)
                        }

                        if let used = result.battle.report.usedSupply {
                            Text("已触发并消耗补给 · \(used.name)")
                                .font(.caption.bold())
                                .foregroundStyle(Ink.inkSub)
                        }

                        if result.battle.acceptedMandate == true {
                            let met = (result.mandateAward ?? 0) > 0
                            Text(met ? "战书达成 · 额外铜钱 +\(result.mandateAward ?? 0)" : "战书未达成")
                                .font(.caption.bold())
                                .foregroundStyle(met ? Ink.green : Ink.inkSub)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5)
                                .gameCard(met ? .cardActive : .cardParchment)
                                .accessibilityIdentifier("mandate-result")
                        }

                        if let adv = result.commissionAdvance {
                            Text("委托进度 · \(adv.commission.title) \(adv.count)/\(adv.commission.target)")
                                .font(.caption.bold())
                                .foregroundStyle(Ink.vermilion)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5)
                                .gameCard(.cardActive)
                                .accessibilityIdentifier("commission-result")
                        }

                        if result.success {
                            let epilogue = CampaignStory.story(for: result.battle.stage).epilogue
                            HStack(alignment: .top, spacing: 9) {
                                if let speaker = epilogue.speaker {
                                    Portrait(hero: speaker)
                                        .frame(width: 38, height: 38)
                                        .clipShape(.rect(cornerRadius: 7))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("演义尾声 · \(epilogue.speakerName)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(Ink.vermilion)
                                    Text(epilogue.line)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(Ink.inkDark)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .gameCard(.cardParchment)
                        }
                    }
                    .padding(.top, 4)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 22)
                .padding(.vertical, 24)
                .gameCard(.modalScroll)

                if !result.battle.report.allyStats.isEmpty {
                    mvpSection
                }

                SectionTitle(title: "交锋战报", iconName: "ico_scroll")
                GameSegmentControl(
                    options: [("关键战报", false), ("全部记录", true)],
                    selection: $allEvents
                )

                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(events) { event in
                        HStack(alignment: .center, spacing: 10) {
                            Text(event.turn == 0 ? "入阵" : "第\(event.turn)回合")
                                .font(.caption2.bold())
                                .foregroundStyle(Ink.paper)
                                .frame(width: 58)
                                .padding(.vertical, 4)
                                .background { NineSliceBox(kind: event.key ? .tagVermilion : .tabInactive) }
                            Text(event.text)
                                .font(.footnote.weight(event.key ? .bold : .medium))
                                .foregroundStyle(event.key ? Ink.inkDark : Ink.inkSub)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 9)
                        Divider().overlay(Ink.line)
                    }
                }
                .padding(.horizontal, 17)
                .padding(.vertical, 12)
                .gameCard(.cardParchment)
            }
            .scenePadding()
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("战果")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { GameNavTitle(title: "战果") }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Button(action: close) {
                    Text(result.success ? "返回关卡" : "返回备战")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: true))
                .accessibilityIdentifier("close-settlement")
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 8)
            }
            .background { NineSliceBox(kind: .topBar).ignoresSafeArea(edges: .bottom) }
        }
    }

    private var mvpSection: some View {
        let rows = result.battle.report.allyStats
        let maxScore = max(1, rows.map(\.score).max() ?? 1)
        let mvpId = result.battle.report.mvp?.id

        return VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "将领战功统计", iconName: "ico_tab_achieve")
            VStack(spacing: 10) {
                ForEach(rows) { stat in
                    HStack(spacing: 10) {
                        Portrait(hero: stat.hero)
                            .frame(width: 40, height: 40)
                            .clipShape(.rect(cornerRadius: 7))
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(stat.hero.info.name)
                                    .font(.system(.subheadline, design: .serif, weight: .black))
                                    .foregroundStyle(Ink.inkDark)
                                if stat.id == mvpId {
                                    Text("本场首功")
                                        .font(.system(size: 10, weight: .black))
                                        .foregroundStyle(Ink.paper)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 2)
                                        .background { NineSliceBox(kind: .tagVermilion) }
                                }
                                Spacer()
                                Text("伤害 \(stat.damageDealt)" +
                                     (stat.healingDone > 0 ? " · 疗 \(stat.healingDone)" : "") +
                                     (stat.shieldGranted > 0 ? " · 盾 \(stat.shieldGranted)" : ""))
                                    .font(.caption2.bold().monospacedDigit())
                                    .foregroundStyle(Ink.inkSub)
                            }
                            GameProgressTrack(
                                value: Double(max(1, stat.score)),
                                total: Double(maxScore),
                                tint: stat.id == mvpId ? Ink.vermilion : Ink.green,
                                height: 11
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 14)
            .gameCard(.cardParchment)
        }
    }
}
