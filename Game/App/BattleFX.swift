import SwiftUI

// MARK: - Battlefield Slot Geometry Tracking

struct SlotKey: Hashable, Sendable {
    let enemy: Bool
    let slot: Int
}

struct SlotCenterPreferenceKey: PreferenceKey {
    static let defaultValue: [SlotKey: CGPoint] = [:]
    static func reduce(value: inout [SlotKey: CGPoint], nextValue: () -> [SlotKey: CGPoint]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

// MARK: - Impact Shake GeometryEffect

struct ShakeEffect: GeometryEffect {
    var shakes: CGFloat
    var amplitude: CGFloat = 8

    var animatableData: CGFloat {
        get { shakes }
        set { shakes = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let dx = amplitude * sin(shakes * .pi * 4.0)
        return ProjectionTransform(CGAffineTransform(translationX: dx, y: 0))
    }
}

// MARK: - VFX Styles & Active Playback State

enum FXStyle: Equatable {
    case meleeSlash(color: Color)
    case arrow(color: Color)
    case fireball
    case windGust
    case healOrb
    case shieldWave
    case threatStrike
}

struct ActiveCombatFX: Identifiable, Equatable {
    let id: Int
    let from: CGPoint?
    let to: CGPoint?
    let style: FXStyle
    let popupText: String?
    let popupColor: Color
    let isHeavy: Bool
}

extension HeroID {
    var isRangedAttacker: Bool {
        switch self {
        case .sunshangxiang, .zhugeliang, .zhouyu, .diaochan, .liubei, .lusu, .caocao, .zhanghe, .luxun, .huatuo:
            return true
        case .zhangfei, .guanyu, .xiahoudun, .zhangliao, .lvbu, .zhaoyun:
            return false
        }
    }

    func attackFXStyle(for kind: BattleEventKind) -> FXStyle {
        switch kind {
        case .heal: return .healOrb
        case .shield: return .shieldWave
        case .burn: return .fireball
        case .threat: return .threatStrike
        case .skill:
            switch self {
            case .zhouyu, .luxun: return .fireball
            case .zhugeliang: return .windGust
            case .sunshangxiang: return .arrow(color: Ink.gold)
            case .zhanghe: return .arrow(color: Color(red: 0.58, green: 0.80, blue: 1.0))
            case .liubei, .lusu, .huatuo: return .healOrb
            case .zhangfei, .caocao: return .shieldWave
            case .diaochan: return .arrow(color: Color(red: 0.98, green: 0.56, blue: 0.80))
            case .zhaoyun: return .meleeSlash(color: Ink.jadeBright)
            default: return .meleeSlash(color: Ink.gold)
            }
        case .attack, .defeat:
            switch self {
            case .sunshangxiang: return .arrow(color: Color(red: 1.0, green: 0.85, blue: 0.36))
            case .zhouyu, .luxun: return .fireball
            case .zhugeliang: return .windGust
            case .zhanghe: return .arrow(color: Color(red: 0.58, green: 0.80, blue: 1.0))
            case .diaochan: return .arrow(color: Color(red: 0.96, green: 0.62, blue: 0.82))
            case .liubei, .lusu, .caocao, .huatuo: return .arrow(color: Ink.jadeBright)
            case .zhaoyun: return .meleeSlash(color: Ink.jadeBright)
            default: return .meleeSlash(color: Color(red: 1.0, green: 0.88, blue: 0.48))
            }
        case .info:
            return .shieldWave
        }
    }
}

// MARK: - 60/120Hz Native Animatable VFX Canvas Layer

struct BattleFXCanvas: View, Animatable {
    let fx: ActiveCombatFX
    var progress: CGFloat // 0.0 -> 1.0 animated natively by SwiftUI

    nonisolated var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        ZStack {
            Canvas { context, size in
                let t = max(0, min(1, progress))
                switch fx.style {
                case .meleeSlash(let color):
                    if let to = fx.to {
                        drawSlashArc(context: &context, center: to, t: t, color: color, heavy: fx.isHeavy)
                        drawSparks(context: &context, center: to, t: max(0, (t - 0.18) / 0.82), color: color, count: fx.isHeavy ? 14 : 9)
                    }

                case .arrow(let color):
                    if let from = fx.from, let to = fx.to {
                        drawProjectile(context: &context, from: from, to: to, t: t, color: color, trailLength: 36, headRadius: 6)
                        if t > 0.48 {
                            let bt = (t - 0.48) / 0.52
                            drawShockwave(context: &context, center: to, t: bt, color: color, maxRadius: fx.isHeavy ? 52 : 36)
                            drawSparks(context: &context, center: to, t: bt, color: color, count: 10)
                        }
                    }

                case .fireball:
                    if let from = fx.from, let to = fx.to {
                        drawProjectile(context: &context, from: from, to: to, t: t, color: Color.orange, trailLength: 42, headRadius: 10)
                    }
                    if let to = fx.to {
                        let bt = fx.from == nil ? t : max(0, (t - 0.44) / 0.56)
                        if bt > 0 {
                            drawShockwave(context: &context, center: to, t: bt, color: Ink.vermilion, maxRadius: 56)
                            drawShockwave(context: &context, center: to, t: max(0, bt - 0.12), color: Ink.gold, maxRadius: 42)
                            drawSparks(context: &context, center: to, t: bt, color: Color.orange, count: 14)
                        }
                    }

                case .windGust:
                    let center = fx.to ?? CGPoint(x: size.width * 0.5, y: size.height * 0.28)
                    drawWindStreaks(context: &context, size: size, center: center, t: t)
                    drawShockwave(context: &context, center: center, t: t, color: Ink.jadeBright, maxRadius: 64)

                case .healOrb:
                    let target = fx.to ?? fx.from ?? CGPoint(x: size.width * 0.5, y: size.height * 0.72)
                    if let from = fx.from, let to = fx.to, from != to {
                        drawProjectile(context: &context, from: from, to: to, t: t, color: Ink.jadeBright, trailLength: 28, headRadius: 8)
                    }
                    let bt = (fx.from != nil && fx.to != nil && fx.from != fx.to) ? max(0, (t - 0.45) / 0.55) : t
                    if bt > 0 {
                        drawRisingSparkles(context: &context, center: target, t: bt, color: Ink.jadeBright, count: 10)
                        drawShockwave(context: &context, center: target, t: bt, color: Ink.jadeBright, maxRadius: 46)
                    }

                case .shieldWave:
                    let target = fx.to ?? fx.from ?? CGPoint(x: size.width * 0.5, y: size.height * 0.70)
                    drawShockwave(context: &context, center: target, t: t, color: Ink.shieldBlue, maxRadius: 58)
                    drawShockwave(context: &context, center: target, t: max(0, t - 0.15), color: Ink.gold, maxRadius: 44)
                    drawSparks(context: &context, center: target, t: t, color: Ink.shieldBlue, count: 8)

                case .threatStrike:
                    let center = fx.to ?? CGPoint(x: size.width * 0.5, y: size.height * 0.65)
                    drawShockwave(context: &context, center: center, t: t, color: Ink.vermilion, maxRadius: 72)
                    drawSparks(context: &context, center: center, t: t, color: Color.orange, count: 16)
                }
            }
            .allowsHitTesting(false)

            // Floating rising combat number at exact target anchor
            if let text = fx.popupText, let anchor = fx.to ?? fx.from {
                let popT = max(0, min(1, (progress - 0.25) / 0.75))
                if popT > 0 {
                    let scale: CGFloat = popT < 0.28 ? (0.55 + popT / 0.28 * 0.80) : max(1.0, 1.35 - (popT - 0.28) * 0.45)
                    let riseY: CGFloat = -14 - popT * 36
                    let alpha: Double = popT > 0.72 ? Double(1.0 - (popT - 0.72) / 0.28) : 1.0

                    Text(text)
                        .font(.system(size: fx.isHeavy ? 24 : 20, weight: .black, design: .rounded))
                        .foregroundStyle(fx.popupColor)
                        .shadow(color: .black, radius: 1.5, x: 0, y: 1.5)
                        .shadow(color: .black.opacity(0.85), radius: 3, x: 0, y: 0)
                        .scaleEffect(scale)
                        .opacity(alpha)
                        .position(x: anchor.x, y: anchor.y + riseY)
                        .allowsHitTesting(false)
                }
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Procedural High-Craft Combat Particle Primitives

    private func drawProjectile(context: inout GraphicsContext, from: CGPoint, to: CGPoint, t: CGFloat, color: Color, trailLength: CGFloat, headRadius: CGFloat) {
        let flight = min(1, t / 0.54)
        guard flight < 1.0 else { return }
        // Slight parabolic curve for dynamic cartoon feel
        let dx = to.x - from.x
        let dy = to.y - from.y
        let dist = max(1, hypot(dx, dy))
        let nx = -dy / dist
        let ny = dx / dist
        let arc = sin(flight * .pi) * min(26, dist * 0.14)

        let head = CGPoint(
            x: from.x + dx * flight + nx * arc,
            y: from.y + dy * flight + ny * arc
        )
        let tailFlight = max(0, flight - min(0.32, trailLength / dist))
        let tailArc = sin(tailFlight * .pi) * min(26, dist * 0.14)
        let tail = CGPoint(
            x: from.x + dx * tailFlight + nx * tailArc,
            y: from.y + dy * tailFlight + ny * tailArc
        )

        var trail = Path()
        trail.move(to: tail)
        trail.addLine(to: head)
        context.stroke(trail, with: .linearGradient(Gradient(colors: [color.opacity(0.0), color.opacity(0.95)]), startPoint: tail, endPoint: head), style: StrokeStyle(lineWidth: headRadius * 1.15, lineCap: .round))

        // Bright glowing core
        let coreRect = CGRect(x: head.x - headRadius, y: head.y - headRadius, width: headRadius * 2, height: headRadius * 2)
        context.fill(Path(ellipseIn: coreRect), with: .color(.white))
        let haloRect = coreRect.insetBy(dx: -headRadius * 0.6, dy: -headRadius * 0.6)
        context.fill(Path(ellipseIn: haloRect), with: .color(color.opacity(0.45)))
    }

    private func drawSlashArc(context: inout GraphicsContext, center: CGPoint, t: CGFloat, color: Color, heavy: Bool) {
        let slashT = min(1, t / 0.65)
        guard slashT > 0.05 && slashT < 1.0 else { return }
        let fade = Double(1.0 - max(0, (slashT - 0.45) / 0.55))
        let radius: CGFloat = heavy ? 46 : 36
        let startAngle = Angle.degrees(-140 + Double(slashT) * 35)
        let endAngle = Angle.degrees(-140 + Double(min(1, slashT * 1.85)) * 135)

        var arcPath = Path()
        arcPath.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        context.stroke(arcPath, with: .color(color.opacity(fade * 0.9)), style: StrokeStyle(lineWidth: heavy ? 12 : 8, lineCap: .round))
        context.stroke(arcPath, with: .color(.white.opacity(fade)), style: StrokeStyle(lineWidth: heavy ? 4.5 : 3, lineCap: .round))

        if heavy {
            var crossArc = Path()
            crossArc.addArc(center: center, radius: radius * 0.78, startAngle: Angle.degrees(20), endAngle: Angle.degrees(20 + Double(min(1, slashT * 1.8)) * 125), clockwise: false)
            context.stroke(crossArc, with: .color(Ink.vermilion.opacity(fade * 0.9)), style: StrokeStyle(lineWidth: 7, lineCap: .round))
        }
    }

    private func drawShockwave(context: inout GraphicsContext, center: CGPoint, t: CGFloat, color: Color, maxRadius: CGFloat) {
        guard t > 0 && t < 1 else { return }
        let radius = 10 + t * maxRadius
        let alpha = Double(1.0 - t)
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.stroke(Path(ellipseIn: rect), with: .color(color.opacity(alpha * 0.85)), lineWidth: max(1.5, (1.0 - t) * 5.5))
    }

    private func drawSparks(context: inout GraphicsContext, center: CGPoint, t: CGFloat, color: Color, count: Int) {
        guard t > 0 && t < 1 else { return }
        let alpha = Double(1.0 - t)
        for i in 0..<count {
            let angle = (Double(i) / Double(count)) * .pi * 2.0 + 0.35
            let speed: CGFloat = (i % 2 == 0) ? 46 : 30
            let dist = 8 + t * speed
            let px = center.x + cos(angle) * dist
            let py = center.y + sin(angle) * dist
            let size = max(2, (1.0 - t) * 7.5)
            let rect = CGRect(x: px - size / 2, y: py - size / 2, width: size, height: size)
            context.fill(Path(ellipseIn: rect), with: .color((i % 3 == 0 ? Color.white : color).opacity(alpha)))
        }
    }

    private func drawRisingSparkles(context: inout GraphicsContext, center: CGPoint, t: CGFloat, color: Color, count: Int) {
        guard t > 0 && t < 1 else { return }
        let alpha = Double(1.0 - t)
        for i in 0..<count {
            let spread = CGFloat(i - count / 2) * 8.5
            let px = center.x + spread + sin(Double(t) * 6.0 + Double(i)) * 4
            let py = center.y + 18 - t * (36 + CGFloat(i % 3) * 14)
            let s = max(2, (1.0 - t) * 6.5)
            let rect = CGRect(x: px - s / 2, y: py - s / 2, width: s, height: s)
            context.fill(Path(ellipseIn: rect), with: .color((i % 2 == 0 ? color : Ink.gold).opacity(alpha)))
        }
    }

    private func drawWindStreaks(context: inout GraphicsContext, size: CGSize, center: CGPoint, t: CGFloat) {
        let alpha = Double(sin(t * .pi))
        for i in 0..<6 {
            let y = center.y + CGFloat(i - 2) * 24 - 10
            let xStart = -60 + t * (size.width + 120) - CGFloat(i % 3) * 35
            let xEnd = xStart + 95
            var p = Path()
            p.move(to: CGPoint(x: xStart, y: y + 12))
            p.addQuadCurve(to: CGPoint(x: xEnd, y: y - 10), control: CGPoint(x: (xStart + xEnd) / 2, y: y - 18))
            context.stroke(p, with: .color(Ink.jadeBright.opacity(alpha * 0.85)), style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
        }
    }
}

// MARK: - Dramatic Ultimate Skill Cut-In Banner

struct SkillCutInBanner: View {
    let hero: HeroID?
    let title: String
    let subtitle: String?

    var body: some View {
        HStack(spacing: 12) {
            if let hero {
                ZStack(alignment: .bottomTrailing) {
                    Portrait(hero: hero)
                        .frame(width: 60, height: 60)
                        .clipShape(.rect(cornerRadius: 10))
                        .padding(3)
                        .background { NineSliceBox(kind: .cardActive) }
                    Image(hero.info.faction.crestAsset)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .offset(x: 4, y: 4)
                }
            } else {
                Image("ico_battle")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(hero.map { "\($0.info.name) · 招牌奥义" } ?? "敌阵绝技发动")
                    .font(.caption2.bold())
                    .foregroundStyle(Ink.gold)
                Text("\(title)！")
                    .font(.system(.title3, design: .serif, weight: .black))
                    .foregroundStyle(Ink.paper)
                    .shadow(color: .black.opacity(0.85), radius: 2, y: 1)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption2.italic())
                        .foregroundStyle(Ink.paper.opacity(0.88))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background { NineSliceBox(kind: .cardBoss) }
        .shadow(color: Ink.vermilion.opacity(0.55), radius: 14, y: 4)
        .padding(.horizontal, 12)
        .allowsHitTesting(false)
    }
}
