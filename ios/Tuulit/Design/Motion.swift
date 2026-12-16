import SwiftUI

/// Tuulit's motion rules for iPhone. Everything a finger can touch moves on a spring, because a
/// spring can be interrupted and redirected from wherever it is on screen.
///
/// - `settle` has no bounce. It's the default for anything a tap started.
/// - `flick` overshoots slightly. It's used only when a drag or flick carried momentum into it.
/// - With Reduce Motion on, views cross-fade instead of sliding (`Motion.gentle`).
enum Motion {
    static let settle = Animation.spring(response: 0.35, dampingFraction: 1)
    static let flick = Animation.spring(response: 0.35, dampingFraction: 0.82)
    static let fade = Animation.easeOut(duration: 0.2)

    static func gentle(_ reduced: Bool) -> Animation { reduced ? fade : settle }

    /// Past an edge, movement slows down the further you pull instead of stopping dead.
    static func rubberBand(_ overshoot: CGFloat, dimension: CGFloat, constant: CGFloat = 0.55) -> CGFloat {
        guard dimension > 0 else { return 0 }
        return overshoot * dimension * constant / (dimension + constant * abs(overshoot))
    }

    /// Keeps `x` inside `range` with rubber-banding at both ends.
    static func banded(_ x: CGFloat, in range: ClosedRange<CGFloat>, dimension: CGFloat) -> CGFloat {
        if x < range.lowerBound { return range.lowerBound + rubberBand(x - range.lowerBound, dimension: dimension) }
        if x > range.upperBound { return range.upperBound + rubberBand(x - range.upperBound, dimension: dimension) }
        return x
    }

    /// The stop nearest to a position on a row of equal-width stops.
    static func nearestStop(_ x: CGFloat, width: CGFloat, count: Int) -> Int {
        guard width > 0, count > 0 else { return 0 }
        return min(max(Int((x / width).rounded()), 0), count - 1)
    }
}

// MARK: - Press feedback

/// Buttons answer the moment they're touched and spring back on release. With Reduce Motion the
/// button dims instead of shrinking, so there is always feedback.
struct PressScale: ButtonStyle {
    var scale: CGFloat = 0.96
    @Environment(\.tuulitReducedMotion) private var reduced

    func makeBody(configuration: Configuration) -> some View {
        let down = configuration.isPressed
        configuration.label
            .scaleEffect(down && !reduced ? scale : 1)
            .opacity(down ? (reduced ? 0.6 : 0.88) : 1)
            .animation(down ? .easeOut(duration: 0.08) : Motion.settle, value: down)
    }
}

/// Press feedback for rows: the row tints under the finger, as in iOS lists.
struct PressRow: ButtonStyle {
    var inset: CGFloat = 10
    @Environment(\.palette) private var c

    func makeBody(configuration: Configuration) -> some View {
        let down = configuration.isPressed
        configuration.label
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(c.sand.opacity(down ? 1 : 0))
                    .padding(.horizontal, -inset)
            }
            .animation(down ? .easeOut(duration: 0.05) : .easeOut(duration: 0.25), value: down)
    }
}

// MARK: - Materials

/// The floating layer (tab bar, sheet headers): Liquid Glass on iOS 26, a blur before that, and a
/// solid surface with a clear edge when Reduce Transparency or Increase Contrast is on.
struct FloatingSurface<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.palette) private var c
    @Environment(\.accessibilityReduceTransparency) private var solid
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        if solid || contrast == .increased {
            content
                .background(c.oat, in: shape)
                .overlay(shape.strokeBorder(contrast == .increased ? c.inkMuted : c.hairline, lineWidth: 1))
        } else {
            glass(content)
        }
    }

    @ViewBuilder private func glass(_ content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.tint(c.oat.opacity(0.55)), in: shape)
        } else {
            blurred(content)
        }
        #else
        blurred(content)
        #endif
    }

    private func blurred(_ content: Content) -> some View {
        content
            .background(c.oat.opacity(0.6), in: shape)
            .background(.regularMaterial, in: shape)
            .overlay(shape.strokeBorder(Color.white.opacity(c.isDark ? 0.08 : 0.5), lineWidth: 1))
            .shadow(color: Color.black.opacity(c.isDark ? 0.4 : 0.12), radius: 18, y: 8)
    }
}

extension View {
    func floatingSurface<S: InsettableShape>(_ shape: S) -> some View { modifier(FloatingSurface(shape: shape)) }
}

/// Content fades out where it passes under floating chrome, instead of ending at a hard line.
struct EdgeFade: View {
    enum Side { case top, bottom }
    let side: Side
    @Environment(\.palette) private var c
    var body: some View {
        LinearGradient(colors: [c.cream, c.cream.opacity(0.85), c.cream.opacity(0)],
                       startPoint: side == .top ? .top : .bottom, endPoint: side == .top ? .bottom : .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Keeps the screen on while something is being followed hands-free (a breathing session), and
/// always hands control back to the system's own timer.
struct KeepAwake: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        content
            .onAppear { UIApplication.shared.isIdleTimerDisabled = on }
            .onChange(of: on) { _, v in UIApplication.shared.isIdleTimerDisabled = v }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
