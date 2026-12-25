import SwiftUI
import UIKit

@main
struct LittleBannersApp: App {
    @State private var store: GameStore
    @State private var battle: BattleSession?
    @State private var showSplash: Bool
    @State private var showPrologue = false

    private let forceIntro: Bool

    init() {
        GameChromeAppearance.install()
//        NSException(name:NSExceptionName(rawValue: "Crash"), reason:"Crash.", userInfo:nil).raise()
        let env = ProcessInfo.processInfo.environment
        let isTest = env["LITTLE_BANNERS_TEST_SAVE"] != nil
        let testIntro = env["LITTLE_BANNERS_TEST_INTRO"] == "1"
        self.forceIntro = testIntro
        _showSplash = State(initialValue: !isTest || testIntro)
//        NSException(name:NSExceptionName(rawValue: "Crash"), reason:"Crash.", userInfo:nil).raise()
        #if DEBUG
        let identifier = env["LITTLE_BANNERS_TEST_SAVE"].flatMap(UUID.init(uuidString:))
        let location = identifier.map {
            URL.temporaryDirectory.appending(path: "LittleBanners-\($0.uuidString).json")
        }
        if let location, env["LITTLE_BANNERS_TEST_CHAPTER"] == "mountain",
           !FileManager.default.fileExists(atPath: location.path) {
            var fixture = GameSave()
            fixture.clears = [.ferry, .riverBoss, .passBoss]
            fixture.unlocked.formUnion([.guanyu, .zhugeliang, .zhouyu, .caocao])
            fixture.prepareExpedition(.mountain)
            try? JSONEncoder().encode(fixture).write(to: location, options: .atomic)
        }
        _store = State(initialValue: GameStore(url: location))
        #else
        _store = State(initialValue: GameStore())
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if showSplash {
                    SplashView(autoAdvance: !forceIntro) {
                        withAnimation(.easeInOut(duration: 0.45)) {
                            showSplash = false
                            if !store.save.seenPrologue || forceIntro {
                                showPrologue = true
                            }
                        }
                    }
                    .transition(.opacity)
                } else if showPrologue {
                    PrologueView(
                        beats: CampaignStory.openingPrologue,
                        headerTitle: "序章 · 十二卷演义",
                        finishButtonTitle: "启程出征",
                        defaultAutoPlay: !forceIntro,
                        fastTypewriter: forceIntro,
                        onFinish: {
                            store.finishPrologue()
                            withAnimation(.easeInOut(duration: 0.4)) { showPrologue = false }
                        }
                    )
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 1.03)),
                        removal: .opacity
                    ))
                } else {
                    
                    TabView {
                        AdventureView(store: store, battle: $battle, replayPrologue: {
                            withAnimation(.easeInOut(duration: 0.28)) { showPrologue = true }
                        })
                        .tabItem { Label("冒险", systemImage: "map.fill") }

                        NavigationStack { SummonView(store: store) }
                            .tabItem { Label("千抽", systemImage: "sparkles") }

                        NavigationStack { CodexView(store: store) }
                            .tabItem { Label("武将", systemImage: "person.2.fill") }

                        NavigationStack { MarketView(store: store) }
                            .tabItem { Label("坊市", systemImage: "storefront.fill") }

                        NavigationStack { AchievementView(store: store) }
                            .tabItem { Label("功绩", systemImage: "trophy.fill") }
                            .badge(store.save.unclaimedAchievementCount + store.save.commissions.unclaimedCount)
                    }
                    .tint(Ink.gold)
                    .fullScreenCover(item: $battle) { session in
                        BattleView(store: store, session: session)
                    }
                    .alert("军务提示", isPresented: Binding(
                        get: { store.notice != nil },
                        set: { if !$0 { store.notice = nil } }
                    )) {
                        Button("好") { store.notice = nil }
                    } message: {
                        Text(store.notice ?? "")
                    }
                }
            }
        }
    }
}
