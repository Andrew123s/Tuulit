import SwiftUI
import FirebaseFirestore
import FirebaseMessaging
import LocalAuthentication
import TuulitCore

struct Toast: Identifiable, Equatable {
    let id = UUID()
    let text: String
    var actionLabel: String? = nil
    static func == (a: Toast, b: Toast) -> Bool { a.id == b.id }
}

/// What the signed-in account may do. Nothing syncs, connects or is sent unless this is `ready`.
enum CloudState: Equatable {
    /// Not signed in. Tuulit works fully on this phone.
    case off
    /// Signed in, email address not confirmed.
    case needsEmail
    /// Confirmed, but the consent record couldn't be read yet (offline).
    case checking
    /// Confirmed, but the person hasn't agreed to the backup of health data.
    case needsConsent
    /// The logs on this phone belong to a different account.
    case otherOwner
    case ready
}

/// The app's dependency container and shared UI state, the iOS counterpart of Android's
/// AppContainer + CycleState + shell state. Injected through the SwiftUI environment.
@MainActor
@Observable
final class AppModel {
    // Data
    let store: TuulitStore
    let settingsStore: SettingsStore
    let tracking: TrackingRepository
    let carePlay: CarePlayRepository
    let conversations: ConversationRepository
    // Backend
    let firebase: FirebaseService
    let api: APIClient
    let auth: AuthService
    let sync: SyncService
    let connect: ConnectService
    let ai: AIService
    let media: MediaService
    let consent: ConsentService
    let reminders = ReminderScheduler()

    private(set) var settings: UserSettings
    private(set) var snapshot: CycleSnapshot
    /// Bumped on every store change so views that read repositories re-render.
    private(set) var dataVersion = 0

    // Shell state
    var tab: Tab = .today
    var paths: [Tab: [Route]] = [.today: [], .cycle: [], .care: [], .ask: []]
    var careSegment = 0
    var sheet: ShellSheet? = nil
    var logDay: LogDay? = nil
    var toast: Toast? = nil
    private var toastAction: (() -> Void)? = nil
    /// Bumped when the selected tab is tapped again, so its root screen scrolls to the top.
    private(set) var scrollToTop = 0
    var unlocked = false
    private(set) var cloud: CloudState = .off
    var backgroundedAt: Date? = nil

    struct LogDay: Identifiable, Equatable { let day: Int; var id: Int { day } }

    /// Automated tests run on an in-memory store. Debug builds only.
    nonisolated static var isUITest: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-uitest")
        #else
        return false
        #endif
    }

    init(uiTest: Bool = AppModel.isUITest) {
        if uiTest {
            store = .inMemory()
            settingsStore = MemorySettingsStore()
        } else {
            let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("tuulit.store")
            store = TuulitStore(backend: FileBackend(url: url))
            settingsStore = UserDefaultsSettingsStore()
        }
        firebase = FirebaseService(enabled: !uiTest)
        api = APIClient()
        auth = AuthService(firebase: firebase, api: api)
        conversations = ConversationRepository(store: store)
        settings = settingsStore.current
        snapshot = CycleSnapshot(today: Dates.today(), settings: settingsStore.current, cycles: [], logs: [], painLogs: [])
        sync = SyncService(firebase: firebase, auth: auth, store: store, settings: settingsStore)
        connect = ConnectService(firebase: firebase, auth: auth, api: api)
        ai = AIService(api: api, conversations: conversations)
        media = MediaService(api: api)
        consent = ConsentService(firebase: firebase)
        let syncRef = sync
        tracking = TrackingRepository(store: store, onChange: { Task { @MainActor in syncRef.scheduleSync() } })
        carePlay = CarePlayRepository(store: store, onChange: { Task { @MainActor in syncRef.scheduleSync() } })
        carePlay.seedLibraryIfEmpty()
        refresh()
        sync.allowed = { [weak self] in self?.cloud == .ready }
        _ = store.observe { [weak self] in Task { @MainActor in self?.refresh() } }
        settingsStore.observe { [weak self] s in Task { @MainActor in self?.settingsChanged(s) } }
        scheduleMidnightTick()
        #if DEBUG
        if uiTest && DemoData.isOn { DemoData.seed(self); refresh() }
        #endif
    }

    // MARK: derived state

    func refresh() {
        settings = settingsStore.current
        snapshot = CycleSnapshot(today: Dates.today(), settings: settings, cycles: tracking.cycles, logs: tracking.dailyLogs, painLogs: tracking.painLogs)
        dataVersion &+= 1
        replanReminders()
        publishSharedStatus()
    }

    private func settingsChanged(_ s: UserSettings) {
        let syncedChanged = s.syncedSettingsUpdatedAt != settings.syncedSettingsUpdatedAt
        settings = s
        UserDefaults(suiteName: "group.app.tuulit")?.set(s.discreetNotifications, forKey: "discreet")
        refresh()
        if syncedChanged { sync.scheduleSync() }
    }

    private func scheduleMidnightTick() {
        Task { [weak self] in
            while true {
                let now = Date()
                let next = Dates.calendar.nextDate(after: now, matching: DateComponents(hour: 0, minute: 0, second: 1), matchingPolicy: .nextTime) ?? now.addingTimeInterval(3600)
                try? await Task.sleep(nanoseconds: UInt64(max(1, next.timeIntervalSince(now)) * 1_000_000_000))
                guard let self else { return }
                self.refresh()
            }
        }
    }

    private var replanTask: Task<Void, Never>?
    private func replanReminders() {
        replanTask?.cancel()
        let s = settings, snap = snapshot
        replanTask = Task { [reminders] in
            try? await Task.sleep(nanoseconds: 800_000_000)
            guard !Task.isCancelled else { return }
            let minute = Dates.calendar.component(.hour, from: Date()) * 60 + Dates.calendar.component(.minute, from: Date())
            let plan = ReminderPlanner.plan(settings: s, prediction: snap.prediction, loggedDays: snap.loggedDays, today: snap.today, nowMinute: minute)
            await reminders.reschedule(plan)
        }
    }

    private var publishTask: Task<Void, Never>?
    private var lastPublished: [String] = []
    private func publishSharedStatus() {
        let p = snapshot.prediction
        let key = [String(snapshot.today), String(p.isCurrentlyMenstruating), String(p.nextPeriodStartEpochDay ?? -1), p.currentPhase.rawValue,
                   connect.myPeople.map { "\($0.id)\($0.permissions.map)" }.joined()]
        guard key != lastPublished, cloud == .ready else { return }
        lastPublished = key
        publishTask?.cancel()
        publishTask = Task { [connect] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            await connect.publishAll(prediction: p)
        }
    }

    // MARK: auth lifecycle

    private var accountRunning = false
    private var accountAgain = false
    private var lastFullPull = Date.distantPast

    /// Called when the signed-in user changes, when the app returns to the foreground and when the
    /// connection comes back. Calls that arrive while one is running are folded into one more pass.
    func onAuthOrForeground() async {
        if accountRunning { accountAgain = true; return }
        accountRunning = true
        repeat { accountAgain = false; await openAccount() } while accountAgain
        accountRunning = false
    }

    private func openAccount() async {
        if case .signedIn(_, _, false, _) = auth.state { await auth.refresh() }
        guard case let .signedIn(uid, _, verified, _) = auth.state else { closeCloud(.off); return }
        guard verified else { closeCloud(.needsEmail); return }
        let s = settingsStore.current
        // Logs on this phone may belong to someone else's account. Never merge the two silently.
        if !s.sessionUid.isEmpty && s.sessionUid != uid && hasLogsOnPhone { closeCloud(.otherOwner); return }

        if s.consentPendingUid == uid {
            await saveConsent(uid)
        } else if s.healthConsentVersion != ConsentService.version || s.sessionUid != uid {
            switch await consent.hasConsented(uid: uid) {
            case .some(true): settingsStore.setHealthConsent(version: ConsentService.version, recorded: true)
            case .some(false): closeCloud(.needsConsent); return
            case .none: closeCloud(.checking); return
            }
        } else if !s.healthConsentRecorded, await consent.record(uid: uid) {
            settingsStore.setHealthConsent(version: ConsentService.version, recorded: true)
        }
        guard auth.state.uid == uid else { accountAgain = true; return }
        settingsStore.setSessionUid(uid)
        cloud = .ready
        connect.listen(uid: uid)
        enablePush()
        // A full pull at most every ten minutes; quick app switches only push what changed.
        let full = Date().timeIntervalSince(lastFullPull) > 600
        if case let .done(_, pulled) = await sync.sync(fullPull: full) {
            if full { lastFullPull = Date() }
            if pulled > 0 && !settingsStore.current.onboardingCompleted { unlocked = true; settingsStore.markOnboarded() }
        }
        refresh()
        if let token = PushTokens.fcmToken { await connect.registerDevice(token: token) }
    }

    private func closeCloud(_ state: CloudState) {
        cloud = state
        connect.listen(uid: nil)
        lastFullPull = .distantPast
    }

    private var hasLogsOnPhone: Bool { !tracking.cycles.isEmpty || !tracking.dailyLogs.isEmpty || !tracking.painLogs.isEmpty }

    private func saveConsent(_ uid: String) async {
        settingsStore.setHealthConsent(version: ConsentService.version, recorded: false)
        if await consent.record(uid: uid) { settingsStore.setHealthConsent(version: ConsentService.version, recorded: true) }
    }

    /// "I agree" on the consent screen.
    func acceptConsent() async {
        guard let uid = auth.state.uid else { return }
        settingsStore.setConsentPendingUid(uid)
        await onAuthOrForeground()
    }

    /// "Erase and continue" when this phone holds another account's logs.
    func eraseOtherOwnerAndContinue() async {
        let pending = settingsStore.current.consentPendingUid
        wipeThisDevice()
        settingsStore.setConsentPendingUid(pending)
        await onAuthOrForeground()
    }

    /// Signs out. With `erase`, the latest logs are backed up first and then removed from this phone.
    /// Returns a message when the backup failed and nothing was changed.
    func signOut(erase: Bool) async -> String? {
        if erase && cloud == .ready, case .failed(let m) = await sync.sync() { return m }
        if let token = PushTokens.fcmToken, cloud == .ready { await connect.unregisterDevice(token: token) }
        if firebase.isConfigured {
            Messaging.messaging().isAutoInitEnabled = false
            try? await Messaging.messaging().deleteToken()
        }
        PushTokens.fcmToken = nil
        auth.signOut()
        closeCloud(.off)
        if erase { wipeThisDevice() }
        return nil
    }

    /// Creates a push token for Connect messages. Runs only for a signed-in account that agreed to the backup.
    private func enablePush() {
        guard firebase.isConfigured else { return }
        Messaging.messaging().isAutoInitEnabled = true
        UIApplication.shared.registerForRemoteNotifications()
    }

    /// Ask needs a ready account and permission to send questions to the AI provider.
    var aiAllowed: Bool { settings.aiConsentVersion == ConsentService.aiVersion }
    var canAsk: Bool { cloud == .ready && api.isConfigured && aiAllowed }
    /// True only in the debug screenshot mode.
    var isDemo: Bool {
        #if DEBUG
        return DemoData.isOn
        #else
        return false
        #endif
    }

    // MARK: navigation

    var name: String {
        let n = settings.displayName
        if !n.isBlank { return n }
        if case let .signedIn(_, _, _, displayName) = auth.state { return displayName }
        return ""
    }

    func push(_ r: Route) { paths[tab, default: []].append(r) }
    func pop() { if !(paths[tab]?.isEmpty ?? true) { paths[tab]?.removeLast() } }

    /// Follows an Android-style route string from shared content.
    func go(_ raw: String) {
        guard let target = Route.parse(raw) else { return }
        switch target {
        case .push(let r): push(r)
        case .openLog: openLog(snapshot.today)
        case .tab(let t, let seg):
            tab = t
            paths[t] = []
            if let seg { careSegment = seg }
        }
    }

    /// Tab bar taps: switch tab; on the selected tab, go back to its first screen, then to the top.
    func select(_ t: Tab) {
        if tab != t { tab = t }
        else if !(paths[t]?.isEmpty ?? true) { paths[t] = [] }
        else { scrollToTop += 1 }
    }

    func openLog(_ day: Int) { logDay = LogDay(day: min(day, Dates.today())) }

    func showToast(_ text: String, actionLabel: String? = nil, action: (() -> Void)? = nil) {
        toastAction = action
        toast = Toast(text: text, actionLabel: action == nil ? nil : (actionLabel ?? "Undo"))
        let id = toast?.id
        Task { [weak self] in
            // Longer when there's something to press, and longer again for VoiceOver.
            let seconds = (action == nil ? 3.0 : 6.0) * (UIAccessibility.isVoiceOverRunning ? 2 : 1) * (Self.isUITest ? 5 : 1) // slow CI simulators
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            if self?.toast?.id == id { self?.dismissToast() }
        }
    }

    func runToastAction() { let a = toastAction; dismissToast(); a?() }
    func dismissToast() { toast = nil; toastAction = nil }

    // MARK: app lock

    func didEnterBackground() { backgroundedAt = Date(); store.flush() }

    func willEnterForeground() {
        if let t = backgroundedAt, Date().timeIntervalSince(t) > 60 { unlocked = false }
        backgroundedAt = nil
        store.reloadIfBlocked()
        store.flush()
        if Dates.today() != snapshot.today { refresh() }
    }

    /// Face ID or Touch ID, when the person switched it on. The PIN always works too.
    func unlockWithBiometrics() async -> Bool {
        let ctx = LAContext()
        ctx.localizedFallbackTitle = ""
        guard settings.biometricUnlock, ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else { return false }
        return (try? await ctx.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Open Tuulit")) ?? false
    }

    /// "Face ID", "Touch ID" or nil when the phone has neither set up.
    static var biometricName: String? {
        let ctx = LAContext()
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else { return nil }
        switch ctx.biometryType { case .faceID: return "Face ID"; case .touchID: return "Touch ID"; default: return nil }
    }

    // MARK: account

    /// Erases everything on this phone: database, voice notes, settings and pending reminders.
    func wipeThisDevice() {
        store.wipe()
        media.deleteAllLocal()
        settingsStore.clear()
        reminders.cancelAll()
        carePlay.seedLibraryIfEmpty()
        unlocked = false
        refresh()
    }

    /// Deletes the account everywhere: through the Worker when deployed, else what the rules allow.
    func deleteAccount(password: String) async -> String? {
        guard firebase.isConfigured else { return FirebaseService.notConfiguredMessage }
        if let e = await auth.reauthenticate(password: password) { return e }
        var viaWorker = true
        do { _ = try await api.post("/v1/account/delete", [:]) }
        catch APIError.notConfigured { viaWorker = false }
        catch { return (error as? APIError)?.errorDescription ?? "Couldn't delete the account. Please try again." }
        if !viaWorker {
            await connect.deleteAllMineClientSide()
            if !(await sync.deleteCloudData()) { return "Couldn't remove your cloud backup. Please try again." }
            do { try await firebase.auth?.currentUser?.delete() } catch { return AuthService.friendly(error) }
        }
        _ = await signOut(erase: false)
        wipeThisDevice()
        return nil
    }
}

/// The latest FCM registration token (set by the AppDelegate).
enum PushTokens { @MainActor static var fcmToken: String? }
