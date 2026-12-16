import SwiftUI
import UIKit
import TuulitCore

/// Tabs with their own navigation stacks, the floating pill tab bar with the banana Log button,
/// shell sheets and toasts. Android's equivalent is `Shell.kt` + `NavGraph.kt`.
struct ShellView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var c
    @Environment(\.tuulitReducedMotion) private var reduced
    /// A tab is built the first time it's opened, then kept so it remembers where you were.
    @State private var opened: Set<Tab> = [.today]
    @State private var typing = false

    private var showTabBar: Bool {
        let atRoot = model.paths[model.tab]?.isEmpty ?? true
        let quiet = model.tab == .today && model.settings.notTheDayOn == model.snapshot.today
        return atRoot && !quiet && !typing
    }

    private var chrome: AnyTransition { reduced ? .opacity : .move(edge: .bottom).combined(with: .opacity) }

    var body: some View {
        @Bindable var m = model
        ZStack(alignment: .bottom) {
            ZStack {
                tabStack(.today) { TodayView() }
                tabStack(.cycle) { CycleView() }
                tabStack(.care) { CareView() }
                tabStack(.ask) { AskHomeView() }
            }
            if showTabBar {
                EdgeFade(side: .bottom).frame(height: 110).ignoresSafeArea(edges: .bottom).transition(.opacity)
                TabBar().transition(chrome)
            }
            if let t = model.toast {
                ToastView(toast: t).id(t.id).padding(.bottom, showTabBar ? 100 : 20).transition(chrome)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in typing = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in typing = false }
        .animation(Motion.gentle(reduced), value: showTabBar)
        .animation(Motion.gentle(reduced), value: model.toast)
        .onChange(of: model.tab, initial: true) { _, t in opened.insert(t) }
        .sheet(item: $m.logDay) { d in
            LogComposerView(startDay: d.day)
                .environment(\.palette, c).environment(\.tuulitReducedMotion, reduced)
                .presentationDragIndicator(.visible)
                .presentationBackground(c.cream)
        }
        .sheet(item: $m.sheet) { s in
            Group {
                switch s {
                case .needSomething: NeedSomethingSheet()
                case .sos: SOSSheet()
                case .bananaMode: BananaModeSheet()
                }
            }
            .environment(\.palette, c).environment(\.tuulitReducedMotion, reduced)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationBackground(c.cream)
        }
    }

    @ViewBuilder private func tabStack<Root: View>(_ tab: Tab, @ViewBuilder root: @escaping () -> Root) -> some View {
        @Bindable var m = model
        let on = model.tab == tab
        if on || opened.contains(tab) {
            NavigationStack(path: Binding(get: { m.paths[tab] ?? [] }, set: { m.paths[tab] = $0 })) {
                root()
                    .environment(\.tabRoot, tab)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: Route.self) { r in RouteView(route: r).environment(\.tabRoot, nil) }
            }
            .opacity(on ? 1 : 0)
            .allowsHitTesting(on)
            .accessibilityHidden(!on)
        }
    }
}

/// Maps a route to its screen.
struct RouteView: View {
    let route: Route
    var body: some View {
        switch route {
        case .insights: InsightsView()
        case .pain: PainJournalView()
        case .history: HistoryView()
        case .session(let id): SessionView(id: id)
        case .game(let id): GameView(id: id)
        case .quiz(let id): QuizView(id: id)
        case .askChat(let tool, let topic): AskChatRouter(tool: tool, topic: topic)
        case .you: YouView()
        case .youCycle: CycleSettingsView()
        case .youBanana: BananaModeView()
        case .youPrivacy: PrivacyView()
        case .youNotifications: NotificationsView()
        case .youAppearance: AppearanceView()
        case .youAccount: AccountView()
        case .youHelp: HelpView()
        case .auth(let mode): AuthView(startMode: mode)
        case .connect: ConnectView()
        case .connectInvite: InviteView()
        case .connectAccept: AcceptInviteView()
        case .connectPerson(let id): PersonView(id: id)
        case .partner(let id): PartnerView(id: id)
        }
    }
}

/// The floating tab bar. Content scrolls underneath it, the highlight slides between tabs, and the
/// banana Log button sits on top in the middle, where either thumb reaches it.
private struct TabBar: View {
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var c
    @Environment(\.tuulitReducedMotion) private var reduced
    @Environment(\.colorSchemeContrast) private var contrast
    @Namespace private var highlight

    var body: some View {
        HStack(spacing: 0) {
            item(.today, "Today", Icons.today)
            item(.cycle, "Cycle", Icons.cycle)
            logButton.frame(width: 76)
            item(.care, "Care", Icons.care)
            item(.ask, "Ask", Icons.ask)
        }
        .padding(6)
        .floatingSurface(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .frame(maxWidth: 480)
        .padding(.horizontal, 14)
        .padding(.bottom, 2)
        // Labels stay readable without the bar taking over the screen; the large-content viewer covers the rest.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sensoryFeedback(.selection, trigger: model.tab)
    }

    private var logButton: some View {
        Button { model.openLog(model.snapshot.today) } label: {
            TIcon(Icons.plus, size: 28, color: c.onBanana)
                .frame(width: 64, height: 64)
                .background(c.banana, in: Circle())
                .overlay(Circle().strokeBorder(contrast == .increased ? c.ink : Color.white.opacity(c.isDark ? 0.15 : 0.5), lineWidth: contrast == .increased ? 2 : 1))
                .shadow(color: c.banana.opacity(c.isDark ? 0.25 : 0.55), radius: 10, y: 5)
                .contentShape(Circle())
        }
        .buttonStyle(PressScale(scale: 0.92))
        .offset(y: -12)
        .sensoryFeedback(.impact(weight: .light), trigger: model.logDay) { old, new in old == nil && new != nil }
        .accessibilityLabel("Log")
        .accessibilityHint("Log today's period, mood and symptoms")
        .accessibilityIdentifier("tab.log")
        .accessibilityShowsLargeContentViewer { Text("Log") }
    }

    private func item(_ tab: Tab, _ label: String, _ icon: IconDef) -> some View {
        let on = model.tab == tab
        return Button {
            withAnimation(Motion.gentle(reduced)) { model.select(tab) }
        } label: {
            VStack(spacing: 3) {
                TIcon(icon, size: 24, color: on ? c.periodDeep : c.ink.opacity(0.72))
                T(label, .tab, on ? c.ink : c.ink.opacity(0.72), lines: 1)
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                if on {
                    RoundedRectangle(cornerRadius: 28, style: .continuous).fill(c.peachSoft)
                        .matchedGeometryEffect(id: "tab", in: highlight)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScale(scale: 0.94))
        .accessibilityLabel(label)
        .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
        .accessibilityIdentifier("tab.\(label.lowercased())")
        .accessibilityShowsLargeContentViewer { Text(label) }
    }
}

/// A short confirmation. It rises from the bottom and leaves the same way; flick it down to
/// dismiss it early.
private struct ToastView: View {
    let toast: Toast
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var c
    @GestureState(resetTransaction: Transaction(animation: Motion.flick)) private var drag: CGFloat = 0

    var body: some View {
        HStack(spacing: 10) {
            TIcon(Icons.check, size: 18, color: c.onInk).accessibilityHidden(true)
            T(toast.text, .label, c.onInk)
            if let label = toast.actionLabel {
                Button { model.runToastAction() } label: {
                    T(label, .label, c.onInk).underline().padding(.horizontal, 8).frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(PressScale())
                .padding(.vertical, -10)
            }
        }
        .padding(.leading, 18).padding(.trailing, toast.actionLabel == nil ? 18 : 10).padding(.vertical, 13)
        .background(c.ink, in: Capsule())
        .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
        .padding(.horizontal, 20)
        .offset(y: drag)
        .gesture(
            DragGesture(minimumDistance: 8)
                .updating($drag) { v, s, _ in s = v.translation.height > 0 ? v.translation.height : Motion.rubberBand(v.translation.height, dimension: 60) }
                .onEnded { v in if v.predictedEndTranslation.height > 40 { model.dismissToast() } }
        )
        .accessibilityElement(children: .contain)
        .onAppear { UIAccessibility.post(notification: .announcement, argument: toast.text) }
    }
}
