import SwiftUI

// MARK: - 1. Animated Cartoon Launch Splash Screen

struct SplashView: View {
    var autoAdvance: Bool = true
    let onFinish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    @State private var progress: Double = 0.0
    @State private var appeared = false
    @State private var completed = false

    var body: some View {
        ZStack {
            GeometryReader { proxy in
                Image("SplashKeyArt")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .scaleEffect(appeared && !reducedMotion ? 1.06 : 1.0)
                    .clipped()
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)

            LinearGradient(
                colors: [Color.black.opacity(0.28), Color.black.opacity(0.08), Ink.ground.opacity(0.92)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                // Top-Center Emblem + Calligraphy Title + Prominent 千抽 Subtitle (cleanly above clashing 3D chibi heroes)
                VStack(spacing: 8) {
                    Image("emblem_victory")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 68, height: 68)
                        .shadow(color: Ink.gold.opacity(0.65), radius: 14, y: 4)
                        .scaleEffect(appeared ? 1.0 : 0.78)
                        .opacity(appeared ? 1.0 : 0.0)

                    Text("超凡三国")
                        .font(.system(size: 42, weight: .black, design: .serif))
                        .foregroundStyle(
                            LinearGradient(colors: [Color(red: 1.0, green: 0.96, blue: 0.80), Ink.gold, Color(red: 0.96, green: 0.62, blue: 0.20)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .shadow(color: Color(red: 0.45, green: 0.08, blue: 0.02), radius: 4, y: 3)
                        .shadow(color: .black.opacity(0.85), radius: 10, y: 4)
                        .accessibilityIdentifier("splash-title")

                    Text("千抽圣灵武将卡牌手游")
                        .font(.system(.headline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.paper)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 6)
                        .background { NineSliceBox(kind: .tagVermilion) }
                        .shadow(color: .black.opacity(0.6), radius: 6, y: 2)

                    Text("开局送 1000 铜钱畅享千抽 · 十二卷八十关 · 十连必出 S+")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.gold)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 5)
                        .background { NineSliceBox(kind: .logBar) }
                }
                .padding(.top, 36)
                .opacity(appeared ? 1.0 : 0.0)
                .offset(y: appeared ? 0 : -14)

                Spacer()

                // Loading Progress Bar + Enter Button
                VStack(spacing: 12) {
                    GameProgressTrack(value: progress, total: 1.0, tint: Ink.gold, height: 15)
                        .frame(maxWidth: 260)

                    Button {
                        finishOnce()
                    } label: {
                        Text(progress >= 0.98 || !autoAdvance ? "启程领千抽 · 立即入阵" : "正在召唤圣灵武将与千抽点将台…")
                            .frame(minWidth: 230)
                    }
                    .buttonStyle(PressedButton(accented: true))
                    .accessibilityIdentifier("splash-enter")
                }
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 24)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            finishOnce()
        }
        .task {
            withAnimation(.easeOut(duration: 0.65)) { appeared = true }
            withAnimation(.easeInOut(duration: autoAdvance ? 1.55 : 0.35)) { progress = 1.0 }
            guard autoAdvance else { return }
            try? await Task.sleep(for: .milliseconds(1800))
            finishOnce()
        }
    }

    private func finishOnce() {
        guard !completed else { return }
        completed = true
        GameAudio.shared.play(.battleStart)
        onFinish()
    }
}

// MARK: - 2. Opening Story Prologue Cutscene (Animated Visual Novel Intro)

struct PrologueView: View {
    let beats: [StoryBeat]
    let headerTitle: String
    let finishButtonTitle: String
    var defaultAutoPlay: Bool = true
    var fastTypewriter: Bool = false
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reducedMotion

    @State private var index = 0
    @State private var autoPlay: Bool
    @State private var revealedCount = 0
    @State private var isTyping = true
    @State private var autoProgress: Double = 0
    @State private var finished = false

    // Page-turn & cinematic motion states
    @State private var kenBurns = false
    @State private var pageAngle: Double = 0
    @State private var pageOffsetX: CGFloat = 0
    @State private var pageScale: CGFloat = 1.0
    @State private var pageOpacity: Double = 1.0
    @State private var sweepProgress: CGFloat = -1.2
    @State private var auraPulse: Double = 0.0
    @State private var isFlipping = false

    init(
        beats: [StoryBeat],
        headerTitle: String,
        finishButtonTitle: String,
        defaultAutoPlay: Bool = true,
        fastTypewriter: Bool = false,
        onFinish: @escaping () -> Void
    ) {
        self.beats = beats
        self.headerTitle = headerTitle
        self.finishButtonTitle = finishButtonTitle
        self.defaultAutoPlay = defaultAutoPlay
        self.fastTypewriter = fastTypewriter
        self.onFinish = onFinish
        _autoPlay = State(initialValue: defaultAutoPlay)
    }

    private var current: StoryBeat { beats[min(index, max(0, beats.count - 1))] }
    private var isLast: Bool { index >= beats.count - 1 }
    private var lineChars: [Character] { Array(current.line) }

    private var visibleLine: String {
        let count = min(revealedCount, lineChars.count)
        return String(lineChars.prefix(count))
    }

    private struct AutoPlayKey: Equatable {
        let index: Int
        let isTyping: Bool
        let autoPlay: Bool
    }

    var body: some View {
        ZStack {
            // 1. Dynamic Scenic Backdrop with Cross-Dissolve + Gentle Ken Burns Pan/Zoom
            GeometryReader { proxy in
                ZStack {
                    Image(current.backdrop ?? "Harbor")
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .scaleEffect(reducedMotion ? 1.0 : (kenBurns ? 1.08 : 1.01))
                        .offset(x: reducedMotion ? 0 : (kenBurns ? (index.isMultiple(of: 2) ? -10 : 10) : 0))
                        .clipped()
                        .id(current.backdrop ?? "Harbor-\(index)")
                        .transition(.opacity)
                }
                .animation(.easeInOut(duration: 0.7), value: index)
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)

            // Cinematic Vignette + Warm Page-Turn Aura Flash
            LinearGradient(
                colors: [Color.black.opacity(0.45), Color.black.opacity(0.14), Ink.ground.opacity(0.95)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            RadialGradient(
                colors: [Ink.gold.opacity(0.28 * auraPulse), .clear],
                center: .center,
                startRadius: 20,
                endRadius: 340
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                // Top Bar: Prologue Ribbon + Auto-Play Toggle + Skip
                HStack(spacing: 8) {
                    Text(headerTitle)
                        .font(.system(.subheadline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.gold)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 6)
                        .background { NineSliceBox(kind: .logBar) }

                    Spacer(minLength: 4)

                    Button {
                        GameAudio.shared.play(.tap)
                        autoPlay.toggle()
                        if !autoPlay {
                            withAnimation(.easeOut(duration: 0.15)) { autoProgress = 0 }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: autoPlay ? "play.circle.fill" : "pause.circle")
                                .font(.caption.bold())
                            Text(autoPlay ? "自动" : "手动")
                                .font(.caption.bold())
                        }
                        .foregroundStyle(autoPlay ? Ink.gold : Ink.paper.opacity(0.85))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background { NineSliceBox(kind: autoPlay ? .logBar : .tabInactive) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("prologue-autoplay")

                    Button {
                        finishCutscene(sound: .tap)
                    } label: {
                        Text("跳过开场")
                            .font(.caption.bold())
                            .foregroundStyle(Ink.paper)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background { NineSliceBox(kind: .tabInactive) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("skip-prologue")
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)

                Spacer()

                // 2. Expressive Hero Bust Portrait with Theatrical Slide-In/Out & Golden Halo
                if let hero = current.speaker {
                    ZStack {
                        // Soft warm halo behind incoming speaker
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Ink.gold.opacity(0.36 + 0.25 * auraPulse), .clear],
                                    center: .center, startRadius: 18, endRadius: 112
                                )
                            )
                            .frame(width: 214, height: 214)
                            .allowsHitTesting(false)

                        ZStack(alignment: .bottomTrailing) {
                            Portrait(hero: hero)
                                .frame(width: 158, height: 158)
                                .clipShape(.rect(cornerRadius: 16))
                                .padding(6)
                                .background { NineSliceBox(kind: .cardActive) }
                                .shadow(color: .black.opacity(0.55), radius: 14, y: 6)

                            Image(hero.info.faction.crestAsset)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                                .offset(x: 9, y: 9)
                        }
                        .id("portrait-\(index)-\(hero.rawValue)")
                        .transition(
                            .asymmetric(
                                insertion: .offset(x: 56, y: 12)
                                    .combined(with: .scale(scale: 0.86))
                                    .combined(with: .opacity),
                                removal: .offset(x: -56, y: -6)
                                    .combined(with: .scale(scale: 0.9))
                                    .combined(with: .opacity)
                            )
                        )
                    }
                    .padding(.bottom, 12)
                    .animation(.spring(response: 0.56, dampingFraction: 0.78), value: index)
                }

                // 3. Ornate Mahogany-Roller Parchment Scroll with 3D Page-Turn + Typewriter Text
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Text(current.speakerName)
                                .font(.system(.title3, design: .serif, weight: .black))
                                .foregroundStyle(Ink.vermilion)
                            Text(current.roleTag)
                                .font(.caption2.bold())
                                .foregroundStyle(Ink.paper)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 3)
                                .background { NineSliceBox(kind: .tagVermilion) }
                        }
                        .id("speaker-\(index)")
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            )
                        )

                        Spacer()
                        Text("\(index + 1) / \(beats.count)")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundStyle(Ink.inkSub)
                            .contentTransition(.numericText())
                    }

                    // Typewriter Text Area (fixed height reserve prevents layout jitter)
                    ZStack(alignment: .topLeading) {
                        Text(current.line)
                            .font(.system(.body, design: .serif, weight: .semibold))
                            .lineSpacing(5)
                            .opacity(0)
                            .accessibilityHidden(true)

                        Group {
                            if isTyping {
                                Text(visibleLine)
                                    .foregroundStyle(Ink.inkDark)
                                + Text(" ▍")
                                    .foregroundStyle(Ink.vermilion.opacity(0.85))
                            } else {
                                Text(visibleLine)
                                    .foregroundStyle(Ink.inkDark)
                            }
                        }
                        .font(.system(.body, design: .serif, weight: .semibold))
                        .lineSpacing(5)
                        .accessibilityLabel(current.line)
                    }
                    .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
                    .fixedSize(horizontal: false, vertical: true)

                    // Subtle Auto-Advance Countdown Line (visible while auto-play is waiting to flip)
                    GeometryReader { barGeo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Ink.line.opacity(0.45))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Ink.gold, Ink.vermilion],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .frame(width: max(0, barGeo.size.width * autoProgress))
                        }
                    }
                    .frame(height: 3)
                    .opacity(autoPlay && !isTyping ? 1.0 : 0.22)
                    .animation(.easeOut(duration: 0.2), value: isTyping)

                    // Progress Pips + Tap-to-Complete / Advance Button
                    HStack(spacing: 12) {
                        HStack(spacing: 6) {
                            ForEach(0..<beats.count, id: \.self) { i in
                                Capsule()
                                    .fill(i == index ? Ink.vermilion : (i < index ? Ink.gold : Ink.line))
                                    .frame(width: i == index ? 24 : 8, height: 6)
                                    .animation(.spring(response: 0.38, dampingFraction: 0.78), value: index)
                            }
                        }
                        Spacer()
                        Button {
                            handlePrimaryTap()
                        } label: {
                            HStack(spacing: 6) {
                                Text(primaryButtonTitle)
                                Image(systemName: primaryButtonIcon)
                                    .font(.caption.bold())
                            }
                            .frame(minWidth: 118)
                        }
                        .buttonStyle(PressedButton(accented: true))
                        .accessibilityIdentifier("prologue-next")
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 21)
                .gameCard(.modalScroll)
                .overlay {
                    // Golden ink-wash sheen sweeping across the parchment on every page flip
                    GeometryReader { geo in
                        LinearGradient(
                            colors: [.clear, Ink.gold.opacity(0.28), .clear],
                            startPoint: .leading, endPoint: .trailing
                        )
                        .frame(width: geo.size.width * 0.42)
                        .offset(x: sweepProgress * geo.size.width)
                        .allowsHitTesting(false)
                    }
                    .clipShape(.rect(cornerRadius: 16))
                }
                .rotation3DEffect(
                    .degrees(reducedMotion ? 0 : pageAngle),
                    axis: (x: 0, y: 1, z: 0),
                    anchor: .center,
                    perspective: 0.55
                )
                .offset(x: reducedMotion ? 0 : pageOffsetX)
                .scaleEffect(reducedMotion ? 1.0 : pageScale)
                .opacity(pageOpacity)
                .padding(.horizontal, 14)
                .padding(.bottom, 22)
                .contentShape(Rectangle())
                .onTapGesture {
                    handlePrimaryTap()
                }
            }
        }
        // Task 1: Typewriter Reveal + Ken Burns + Page Entrance Shimmer per Beat
        .task(id: index) {
            await runBeatEntranceAndTypewriter()
        }
        // Task 2: Hands-Free Auto-Advance Countdown once Typewriter Finishes
        .task(id: AutoPlayKey(index: index, isTyping: isTyping, autoPlay: autoPlay)) {
            guard autoPlay, !isTyping, !finished, !isFlipping else { return }
            let holdDuration: Double = isLast ? 2.8 : 2.35
            autoProgress = 0
            withAnimation(.linear(duration: holdDuration)) {
                autoProgress = 1.0
            }
            try? await Task.sleep(for: .milliseconds(Int(holdDuration * 1000)))
            guard !Task.isCancelled, autoPlay, !isTyping, !finished else { return }
            advanceWithPageTurn()
        }
    }

    private var primaryButtonTitle: String {
        if isTyping { return "显示全文" }
        return isLast ? finishButtonTitle : "下一句"
    }

    private var primaryButtonIcon: String {
        if isTyping { return "text.append" }
        return isLast ? "flag.fill" : "arrow.right"
    }

    @MainActor
    private func runBeatEntranceAndTypewriter() async {
        autoProgress = 0
        revealedCount = 0
        isTyping = true

        // Trigger fresh Ken Burns drift & subtle golden sheen on every page
        kenBurns = false
        sweepProgress = -0.6
        auraPulse = 1.0

        withAnimation(.easeOut(duration: 0.65)) {
            auraPulse = 0.0
        }
        withAnimation(.easeInOut(duration: 0.72)) {
            sweepProgress = 1.35
        }
        if !reducedMotion {
            withAnimation(.easeOut(duration: 5.2)) {
                kenBurns = true
            }
        }

        let chars = lineChars
        if reducedMotion {
            revealedCount = chars.count
            isTyping = false
            return
        }

        let step = fastTypewriter ? 4 : 1
        var cursor = 0
        while cursor < chars.count {
            if Task.isCancelled || !isTyping { return }
            cursor = min(chars.count, cursor + step)
            revealedCount = cursor
            let ch = chars[cursor - 1]
            let delayMs: Int
            if fastTypewriter {
                delayMs = 12
            } else if "。！？".contains(ch) {
                delayMs = 175
            } else if "，、；：—".contains(ch) {
                delayMs = 105
            } else {
                delayMs = 42
            }
            try? await Task.sleep(for: .milliseconds(delayMs))
        }

        if !Task.isCancelled {
            revealedCount = chars.count
            isTyping = false
        }
    }

    private func handlePrimaryTap() {
        guard !isFlipping, !finished else { return }
        if isTyping {
            // Standard visual-novel UX: first tap finishes current line immediately
            GameAudio.shared.play(.tap)
            revealedCount = lineChars.count
            isTyping = false
        } else {
            advanceWithPageTurn()
        }
    }

    private func advanceWithPageTurn() {
        guard !isFlipping, !finished else { return }
        if isLast {
            finishCutscene(sound: .battleStart)
            return
        }

        isFlipping = true
        autoProgress = 0
        GameAudio.shared.play(.tap)

        if reducedMotion {
            index += 1
            isFlipping = false
            return
        }

        // Phase 1: Parchment curls away smoothly around its center spine
        withAnimation(.easeIn(duration: 0.16)) {
            pageAngle = -8
            pageOffsetX = -10
            pageScale = 0.96
            pageOpacity = 0.72
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(160))
            guard !finished else { return }

            // Phase 2: Swap beat & position incoming page on right side without clipping
            index += 1
            pageAngle = 9
            pageOffsetX = 12
            pageScale = 0.95
            pageOpacity = 0.76

            // Phase 3: Spring-unroll the new parchment page into focus
            withAnimation(.spring(response: 0.46, dampingFraction: 0.78)) {
                pageAngle = 0
                pageOffsetX = 0
                pageScale = 1.0
                pageOpacity = 1.0
            }

            try? await Task.sleep(for: .milliseconds(220))
            isFlipping = false
        }
    }

    private func finishCutscene(sound: GameAudio.Cue) {
        guard !finished else { return }
        finished = true
        GameAudio.shared.play(sound)
        onFinish()
    }
}

// MARK: - 3. Per-Stage Interactive Story Briefing Card (PreparationView)

struct StageStoryCard: View {
    let stage: StageID
    let encounter: Encounter
    @State private var beatIndex = 0
    @State private var showFullCutscene = false

    private var story: StageStory { CampaignStory.story(for: stage) }
    private var beats: [StoryBeat] { story.prologue }
    private var activeBeat: StoryBeat { beats[min(beatIndex, max(0, beats.count - 1))] }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Episode Title & Setting Header
            HStack(spacing: 6) {
                Text(story.episodeNumber)
                    .font(.caption2.bold().monospacedDigit())
                    .lineLimit(1)
                    .foregroundStyle(Ink.paper)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background { NineSliceBox(kind: .tagVermilion) }
                Text(story.title)
                    .font(.system(.subheadline, design: .serif, weight: .black))
                    .foregroundStyle(Ink.inkDark)
                Spacer()
                Text(story.setting)
                    .font(.caption2.bold())
                    .foregroundStyle(Ink.inkSub)
            }

            // Active Story Dialogue Beat
            HStack(alignment: .top, spacing: 11) {
                if let speaker = activeBeat.speaker {
                    ZStack(alignment: .bottomTrailing) {
                        Portrait(hero: speaker)
                            .frame(width: 54, height: 54)
                            .clipShape(.rect(cornerRadius: 8))
                            .padding(4)
                            .background { NineSliceBox(kind: .cardActive) }
                        Image(speaker.info.faction.crestAsset)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 18, height: 18)
                            .offset(x: 4, y: 4)
                    }
                    .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(activeBeat.speakerName)
                            .font(.system(.caption, design: .serif, weight: .black))
                            .foregroundStyle(Ink.vermilion)
                        Text(activeBeat.roleTag)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Ink.inkSub)
                        Spacer()
                        if beats.count > 1 {
                            Button {
                                GameAudio.shared.play(.tap)
                                withAnimation(.easeOut(duration: 0.18)) {
                                    beatIndex = (beatIndex + 1) % beats.count
                                }
                            } label: {
                                Text("对话 \(beatIndex + 1)/\(beats.count) ▸")
                                    .font(.caption2.bold())
                                    .foregroundStyle(Ink.paper)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background { NineSliceBox(kind: .btnSecondary) }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text(activeBeat.line)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Ink.inkDark)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // Concise Tactical Tip Footer
            HStack(spacing: 6) {
                Image("ico_scroll").resizable().scaledToFit().frame(width: 15, height: 15)
                Text("军师提示：\(encounter.briefing.tip)")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Ink.green)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(.cardParchment)
    }
}

// MARK: - 4. World Campaign Atlas (All 12 Chapters · 72 Story Stages + 8 Drills = 80 Stages!)

struct CampaignAtlasView: View {
    let store: GameStore
    let onSelectChapter: (ChapterID) -> Void
    let onReplayPrologue: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var clearedCount: Int {
        let all = Set(ChapterID.allCases.flatMap(CampaignBook.route) + CampaignBook.drills)
        return store.save.clears.intersection(all).count
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                // Grand World Progress Banner
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("十二卷演义 · 全境八十关")
                                .font(.system(.title3, design: .serif, weight: .black))
                                .foregroundStyle(Ink.gold)
                            Text("12 大战役章节（72 关主线剧情）+ 8 场名将演武")
                                .font(.caption.bold())
                                .foregroundStyle(Ink.paper.opacity(0.88))
                        }
                        Spacer()
                        Text("\(clearedCount) / \(CampaignBook.totalPlayableStages)")
                            .font(.system(.headline, design: .rounded, weight: .black))
                            .monospacedDigit()
                            .foregroundStyle(Ink.paper)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background { NineSliceBox(kind: .tagVermilion) }
                    }

                    GameProgressTrack(value: Double(clearedCount), total: Double(CampaignBook.totalPlayableStages), tint: Ink.gold, height: 13)

                    Button {
                        GameAudio.shared.play(.tap)
                        dismiss()
                        onReplayPrologue()
                    } label: {
                        HStack(spacing: 6) {
                            Image("ico_scroll").resizable().scaledToFit().frame(width: 18, height: 18)
                            Text("重温开场序章对白")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: false))
                }
                .padding(18)
                .gameCard(.cardBoss)

                // All 12 Chapters & Their 72 Story Stages
                ForEach(ChapterID.allCases) { ch in
                    let stages = CampaignBook.route(ch)
                    let chCleared = stages.filter(store.save.clears.contains).count
                    let isUnlocked = store.isUnlocked(ch)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 11) {
                            Image(ch.art)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 68, height: 54)
                                .clipShape(.rect(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Ink.gold.opacity(0.65), lineWidth: 1.5))

                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 6) {
                                    Text("第\(ch.number)章 · \(ch.name)")
                                        .font(.system(.headline, design: .serif, weight: .black))
                                        .foregroundStyle(Ink.inkDark)
                                    Text("\(chCleared)/6")
                                        .font(.caption2.bold().monospacedDigit())
                                        .foregroundStyle(Ink.paper)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background { NineSliceBox(kind: isUnlocked ? .tagVermilion : .tabInactive) }
                                }
                                Text(CampaignStory.chapterArc(ch))
                                    .font(.caption)
                                    .foregroundStyle(Ink.inkSub)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }

                        Divider().overlay(Ink.line)

                        // All 6 story nodes inside this chapter (uniform "第XX回合" badge, zero overflow)
                        ForEach(stages, id: \.self) { stageId in
                            let enc = CampaignBook.encounter(stageId)
                            let st = CampaignStory.story(for: stageId)
                            let done = store.save.clears.contains(stageId)
                            let playableNow = store.campaign.chapter == ch && store.campaign.available.contains(stageId)
                            let row = HStack(spacing: 10) {
                                Text(st.episodeNumber)
                                    .font(.system(size: 11, weight: .bold))
                                    .monospacedDigit()
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                    .foregroundStyle(playableNow || done ? Ink.gold : Ink.paper)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .frame(minWidth: 74)
                                    .background {
                                        NineSliceBox(kind: enc.boss ? .tagVermilion : (done || playableNow ? .logBar : .tabInactive))
                                    }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(enc.name) · \(st.title)")
                                        .font(.caption.bold())
                                        .foregroundStyle(isUnlocked || done ? Ink.inkDark : Ink.inkSub)
                                        .lineLimit(1)
                                    Text(st.prologue.first?.line ?? enc.caption)
                                        .font(.caption2)
                                        .foregroundStyle(Ink.inkSub)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: done ? "checkmark.seal.fill" : (playableNow ? "chevron.right" : "lock.fill"))
                                    .font(.caption)
                                    .foregroundStyle(done ? Ink.green : (playableNow ? Ink.vermilion : Ink.inkSub.opacity(0.65)))
                            }
                            .padding(.vertical, 3)

                            if playableNow {
                                NavigationLink(value: stageId) { row }
                                    .buttonStyle(.plain)
                            } else {
                                row
                            }
                        }

                        Button {
                            GameAudio.shared.play(.tap)
                            onSelectChapter(ch)
                            dismiss()
                        } label: {
                            Text(isUnlocked ? "切换至第\(ch.number)章 · \(ch.name)" : "预览第\(ch.number)章 · \(ch.name)")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PressedButton(accented: isUnlocked, wood: !isUnlocked))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .gameCard(isUnlocked ? .cardActive : .cardParchment)
                }

                // All 8 Fixed-Lineup Hero Drills
                VStack(alignment: .leading, spacing: 9) {
                    SectionTitle(title: "名将演武 · \(CampaignBook.drills.count) 场固定阵兵法试炼", iconName: "ico_formation")
                    ForEach(CampaignBook.drills, id: \.self) { drillId in
                        let enc = CampaignBook.encounter(drillId)
                        let st = CampaignStory.story(for: drillId)
                        let done = store.save.clears.contains(drillId)
                        NavigationLink(value: drillId) {
                            HStack(spacing: 10) {
                                Text(st.episodeNumber)
                                    .font(.system(size: 11, weight: .bold))
                                    .monospacedDigit()
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                    .foregroundStyle(done ? Ink.gold : Ink.paper)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .frame(minWidth: 74)
                                    .background { NineSliceBox(kind: done ? .logBar : .tagVermilion) }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(enc.name).font(.caption.bold()).foregroundStyle(Ink.inkDark)
                                    Text(enc.objective.text).font(.caption2).foregroundStyle(Ink.inkSub).lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: done ? "checkmark.seal.fill" : "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(done ? Ink.green : Ink.vermilion)
                            }
                            .padding(.vertical, 3)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .gameCard(.cardParchment)
            }
            .scenePadding()
        }
        .inkPage(backdrop: .map)
        .navigationTitle("全境演义图卷")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar { GameNavTitle(title: "全境演义图卷") }
    }
}
