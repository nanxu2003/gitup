import SwiftUI

struct UnitTile: View {
    var hero: HeroID?
    var star: Int = 1
    var selected = false
    var vital: Fighter? = nil
    var marker: Color? = nil
    var isActor: Bool = false
    var isTarget: Bool = false
    var compact: Bool = false
    var lungeOffset: CGSize = .zero
    var tiltDegrees: Double = 0
    var idleOffsetY: CGFloat = 0
    var hitShake: CGFloat = 0
    var hitFlashColor: Color? = nil
    var floatingText: String? = nil
    var floatingColor: Color = Ink.gold

    private var frameAsset: String {
        if let vital, vital.enemy { return "ui_frame_enemy" }
        if star >= 2 || selected { return "ui_frame_gold" }
        return "ui_frame_ally"
    }

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height

            ZStack {
                if let hero {
                    // 1. Portrait mathematically fitted inside the exact transparent frame window (x:11%..89%, y:9%..74%)
                    Portrait(hero: hero)
                        .frame(width: w * 0.80, height: h * 0.67)
                        .clipShape(.rect(cornerRadius: 4))
                        .position(x: w * 0.50, y: h * 0.418)

                    // 2. Battle HP / Shield / 3-pip Charge HUD docked cleanly at the lower inner edge of portrait window
                    if let vital {
                        VStack(spacing: 2) {
                            GeometryReader { bar in
                                let ratio = max(0, min(1, Double(vital.health) / Double(max(1, vital.maxHealth))))
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.black.opacity(0.75))
                                    Capsule()
                                        .fill(vital.enemy ? Ink.vermilion : Ink.jadeBright)
                                        .frame(width: max(2, bar.size.width * ratio))
                                        .animation(.easeOut(duration: 0.25), value: vital.health)
                                    if vital.shield > 0 {
                                        let shieldRatio = max(0, min(1, Double(vital.shield) / Double(max(1, vital.maxHealth))))
                                        Capsule()
                                            .fill(Ink.shieldBlue.opacity(0.88))
                                            .frame(width: max(3, bar.size.width * shieldRatio))
                                            .animation(.easeOut(duration: 0.22), value: vital.shield)
                                    }
                                }
                            }
                            .frame(height: 5)

                            HStack(spacing: 2) {
                                ForEach(0..<3, id: \.self) { index in
                                    Capsule()
                                        .fill(index < vital.charge ? Ink.gold : Color.white.opacity(0.28))
                                        .frame(height: 2.5)
                                }
                            }
                            .accessibilityHidden(true)
                        }
                        .padding(.horizontal, 4)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.62), in: RoundedRectangle(cornerRadius: 3))
                        .frame(width: w * 0.74)
                        .position(x: w * 0.50, y: h * 0.675)
                    }

                    // 3. 1:1 Extracted hand-painted hero frame overlaid at exact natural aspect ratio
                    Image(frameAsset)
                        .resizable()
                        .interpolation(.high)
                        .accessibilityHidden(true)

                    // 4. Top-left faction crest & top-right star / status badges
                    Image(hero.info.faction.crestAsset)
                        .resizable()
                        .scaledToFit()
                        .frame(width: max(16, w * 0.22), height: max(16, w * 0.22))
                        .shadow(color: .black.opacity(0.5), radius: 1, y: 1)
                        .position(x: w * 0.16, y: h * 0.15)
                        .accessibilityHidden(true)

                    if star >= 2 {
                        HStack(spacing: 1) {
                            Image(systemName: "star.fill")
                            Image(systemName: "star.fill")
                        }
                        .font(.system(size: max(8, w * 0.095), weight: .black))
                        .foregroundStyle(Ink.gold)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background { NineSliceBox(kind: .tagVermilion) }
                        .position(x: w * 0.76, y: h * 0.15)
                    } else if let vital {
                        statusBadges(for: vital)
                            .position(x: w * 0.77, y: h * 0.15)
                    }

                    // 5. Nameplate strictly centered inside the carved wooden nameplate slot (y: 78%..93%)
                    HStack(spacing: 3) {
                        Text(hero.info.name)
                            .font(.system(size: max(10, w * 0.135), weight: .black, design: .serif))
                            .foregroundStyle(Ink.paper)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .shadow(color: .black.opacity(0.85), radius: 1, y: 1)
                        if let vital, vital.shield > 0 {
                            Text("盾\(vital.shield)")
                                .font(.system(size: max(8, w * 0.095), weight: .heavy, design: .rounded))
                                .foregroundStyle(Ink.shieldBlue)
                                .lineLimit(1)
                        }
                    }
                    .frame(width: w * 0.74, height: h * 0.14)
                    .position(x: w * 0.50, y: h * 0.855)

                    // 6. Actor golden cast aura or Target hit flash overlay
                    if isActor {
                        RoundedRectangle(cornerRadius: 9)
                            .stroke(Ink.gold, lineWidth: 2.5)
                            .padding(w * 0.03)
                            .shadow(color: Ink.gold.opacity(0.85), radius: 7)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    if let flash = hitFlashColor {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(flash.opacity(0.38))
                            .padding(w * 0.07)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    if let floatingText {
                        Text(floatingText)
                            .font(.system(.headline, design: .rounded, weight: .black))
                            .foregroundStyle(floatingColor)
                            .shadow(color: .black.opacity(0.95), radius: 2.5, y: 1)
                            .position(x: w * 0.50, y: h * 0.32)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                } else if compact {
                    // Subtle spirit-pond standing pad during live battle so jade waterfall shines cleanly
                    Ellipse()
                        .fill(Color.white.opacity(0.10))
                        .overlay(Ellipse().stroke(Color.white.opacity(0.24), lineWidth: 1))
                        .frame(width: w * 0.72, height: h * 0.22)
                        .position(x: w * 0.50, y: h * 0.86)
                        .accessibilityHidden(true)
                } else {
                    // 1:1 Extracted carved cedar-wood lotus chessboard tile
                    Image("ui_slot_empty")
                        .resizable()
                        .interpolation(.high)
                        .opacity(0.94)
                        .accessibilityHidden(true)
                }
            }
        }
        .aspectRatio(0.93, contentMode: .fit)
        .scaleEffect(isActor ? 1.09 : (isTarget && hitFlashColor != nil ? 0.92 : (selected ? 1.04 : 1.0)))
        .rotationEffect(.degrees(tiltDegrees))
        .modifier(ShakeEffect(shakes: hitShake, amplitude: 8.5))
        .offset(x: lungeOffset.width, y: lungeOffset.height + (vital?.alive == true ? idleOffsetY : 0))
        .zIndex(isActor ? 30 : (isTarget ? 15 : 1))
        .shadow(color: (marker ?? (selected ? Ink.gold : .black)).opacity(selected || marker != nil ? 0.78 : 0.28),
                radius: selected || marker != nil ? 8 : 3, y: 2)
        .opacity(vital?.alive == false ? 0.30 : 1)
        .grayscale(vital?.alive == false ? 0.90 : 0)
        .animation(.spring(response: 0.24, dampingFraction: 0.62), value: lungeOffset)
        .animation(.spring(response: 0.20, dampingFraction: 0.60), value: isActor)
        .animation(.spring(response: 0.20, dampingFraction: 0.55), value: tiltDegrees)
        .animation(.easeOut(duration: 0.28), value: hitShake)
        .animation(.spring(response: 0.22, dampingFraction: 0.72), value: selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vital.map { "\($0.hero.info.name)，生命 \($0.health)，护盾 \($0.shield)，蓄力 \($0.charge)" }
            ?? hero.map { "\($0.info.name)，\(star) 星" } ?? "空阵位")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder
    private func statusBadges(for vital: Fighter) -> some View {
        HStack(spacing: 2) {
            if vital.burn > 0 {
                Text("灼")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Ink.vermilion, in: Capsule())
            }
            if vital.slow > 0 {
                Text("迟")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color(red: 0.28, green: 0.42, blue: 0.78), in: Capsule())
            }
            if vital.stagger {
                Text("乱")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color.purple, in: Capsule())
            }
        }
    }
}

struct FormationGrid<Tile: View>: View {
    var reversed = false
    var spacing: CGFloat = 7
    @ViewBuilder let tile: (Int) -> Tile

    var body: some View {
        VStack(spacing: spacing) {
            row(reversed ? 3 : 0)
            row(reversed ? 0 : 3)
        }
    }

    private func row(_ start: Int) -> some View {
        HStack(spacing: spacing) {
            ForEach(start..<(start + 3), id: \.self) { slot in tile(slot).frame(maxWidth: .infinity) }
        }
    }
}
