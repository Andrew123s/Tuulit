import SwiftUI
import TuulitCore

/// The log sheet, opened by the centre Log button. Every tap saves (text is saved as you pause, and
/// always before the sheet closes or the day changes).
///
/// The day and "Done" stay in place while the sections scroll. Drag the date sideways to change day:
/// the page follows your finger, resists at today, and lands where the movement was heading.
struct LogComposerView: View {
    let startDay: Int
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var c
    @Environment(\.dismiss) private var dismiss
    @Environment(\.tuulitReducedMotion) private var reduced
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var phase
    @State private var day: Int
    @State private var log = DailyLog(epochDay: 0)
    @State private var loadedDay: Int? = nil
    @State private var forward = true
    @State private var moreOpen = false
    @State private var notesOpen = false
    @State private var showAllSymptoms = false
    @State private var newMood = ""
    @State private var newSymptom = ""
    @State private var saved = false
    @State private var cleared: DailyLog?
    @State private var textSave: Task<Void, Never>?
    @State private var pendingText = false
    @State private var width: CGFloat = 375
    @GestureState(resetTransaction: Transaction(animation: Motion.flick)) private var drag: CGFloat = 0

    init(startDay: Int) { self.startDay = startDay; _day = State(initialValue: startDay) }

    private let symptomIcons: [String: IconDef] = [
        "Cramps": Icons.pain, "Headache": Icons.info, "Back pain": Icons.stretch, "Breast tenderness": Icons.care, "Bloating": Icons.food,
        "Acne": Icons.spark, "Fatigue": Icons.moon, "Nausea": Icons.alert, "Food cravings": Icons.food, "Sleep problems": Icons.moon,
        "Mood changes": Icons.breath,
    ]

    private var today: Int { Dates.today() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if loadedDay == day { sections(today) }
            }
            .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 24)
            .frame(maxWidth: 600).frame(maxWidth: .infinity)
            .id(day)
            .transition(pageTransition)
            .offset(x: reduced ? 0 : drag)
            .opacity(1 - Double(min(abs(drag) / max(width, 1), 1)) * 0.7)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollClipDisabled(false)
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .background(c.cream.ignoresSafeArea())
        .background(GeometryReader { g in Color.clear.onAppear { width = g.size.width } })
        .onAppear { if loadedDay == nil { load(day) } }
        .onDisappear { finish() }
        .onChange(of: phase) { _, p in if p != .active { flushText() } }
        .sensoryFeedback(.selection, trigger: log.flow) { _, _ in loadedDay == day }
        .sensoryFeedback(.selection, trigger: log.moodScore) { _, _ in loadedDay == day }
        .sensoryFeedback(.selection, trigger: day)
    }

    private var pageTransition: AnyTransition {
        reduced ? .opacity : .asymmetric(insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                                         removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity))
    }

    // MARK: pinned header and footer

    private var dayTitle: String { day == today ? "Today" : day == today - 1 ? "Yesterday" : Dates.day(day) }

    private var header: some View {
        HStack {
            IconBtn(Icons.chevL, "Previous day") { go(-1) }
            VStack(spacing: 2) {
                T(dayTitle, .headline, lines: 1).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader)
                HStack(spacing: 4) {
                    if saved { TIcon(Icons.check, size: 12, color: c.inkMuted).transition(.scale.combined(with: .opacity)) }
                    T(saved ? "Saved" : "\(Dates.day(day)) · saves as you tap", .caption, c.inkMuted, lines: 1).minimumScaleFactor(0.8).contentTransition(.opacity)
                }
            }
            .frame(maxWidth: .infinity)
            .offset(x: reduced ? 0 : drag * 0.35)
            .accessibilityElement(children: .combine)
            .accessibilityAdjustableAction { go($0 == .increment ? 1 : -1) }
            IconBtn(Icons.chevR, "Next day", enabled: day < today) { go(1) }
        }
        .padding(.horizontal, 20).padding(.top, 22).padding(.bottom, 10)
        .frame(maxWidth: 600).frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .simultaneousGesture(daySwipe)
        .background(c.cream)
        .overlay(alignment: .bottom) { EdgeFade(side: .top).frame(height: 14).offset(y: 14) }
        .zIndex(1)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            if cleared != nil {
                HStack(spacing: 10) {
                    T("Day cleared", .label, c.onInk).frame(maxWidth: .infinity, alignment: .leading)
                    Button { undoClear() } label: { T("Undo", .label, c.onInk).underline().padding(.horizontal, 8).frame(minHeight: 44).contentShape(Rectangle()) }
                        .buttonStyle(PressScale())
                        .accessibilityIdentifier("log.undo")
                }
                .padding(.leading, 18).padding(.trailing, 10)
                .background(c.ink, in: Capsule())
                .transition(reduced ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
            TButton("Done", kind: .banana, icon: Icons.check, fullWidth: true) {
                flushText()
                model.showToast(log.isEmpty ? "Nothing logged for this day" : "Saved for \(Dates.short(day))")
                dismiss()
            }
            .accessibilityIdentifier("log.done")
        }
        .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 8)
        .frame(maxWidth: 600).frame(maxWidth: .infinity)
        .background(c.cream.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { EdgeFade(side: .bottom).frame(height: 18).offset(y: -18) }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: changing day

    private var daySwipe: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($drag) { v, s, _ in
                guard s != 0 || abs(v.translation.width) > abs(v.translation.height) else { return }
                // There is nothing after today, so dragging that way only stretches.
                s = day >= today && v.translation.width < 0 ? Motion.rubberBand(v.translation.width, dimension: width) : v.translation.width
            }
            .onEnded { v in
                guard abs(v.translation.width) > abs(v.translation.height) else { return }
                let projected = v.predictedEndTranslation.width
                if projected > width * 0.35 { go(-1, flicked: true) } else if projected < -width * 0.35 { go(1, flicked: true) }
            }
    }

    private func go(_ by: Int, flicked: Bool = false) {
        let target = day + by
        guard target <= today else { return }
        finish()
        forward = by > 0
        withAnimation(reduced ? Motion.fade : flicked ? Motion.flick : Motion.settle) { day = target; load(target) }
    }

    private func load(_ d: Int) {
        log = model.tracking.dailyLog(d) ?? DailyLog(epochDay: d)
        loadedDay = d
        saved = false
    }

    // MARK: saving

    private func change(debounce: Bool = false, _ f: (inout DailyLog) -> Void) {
        if cleared != nil { commitClear() }
        withAnimation(reduced ? nil : Motion.settle) { f(&log) }
        textSave?.cancel()
        if debounce {
            pendingText = true
            textSave = Task { try? await Task.sleep(nanoseconds: 600_000_000); if !Task.isCancelled { save() } }
        } else {
            save()
        }
    }

    private func save() {
        pendingText = false
        model.tracking.saveDailyLog(log)
        if !log.isEmpty { model.carePlay.unlock(.FIRST_LOG) }
        if log.flow.level >= FlowIntensity.LIGHT.level { model.carePlay.unlock(.FIRST_PERIOD) }
        withAnimation(Motion.fade) { saved = true }
    }

    /// Writes typed text that is still waiting for a pause in typing.
    private func flushText() {
        textSave?.cancel()
        if pendingText { save() }
    }

    private func finish() { flushText(); commitClear() }

    private func clearDay() {
        flushText()
        let before = log
        model.tracking.deleteDailyLog(day)
        withAnimation(Motion.gentle(reduced)) { load(day); cleared = before }
        UIAccessibility.post(notification: .announcement, argument: "Day cleared. Undo is at the bottom.")
    }

    private func undoClear() {
        guard let before = cleared else { return }
        model.tracking.saveDailyLog(before)
        withAnimation(Motion.gentle(reduced)) { cleared = nil; load(day) }
    }

    /// The day's recording is only removed once Undo is no longer offered.
    private func commitClear() {
        guard let before = cleared else { return }
        model.media.deleteLocal(before.epochDay)
        withAnimation(Motion.gentle(reduced)) { cleared = nil }
    }

    @ViewBuilder private func sections(_ today: Int) -> some View {
        let big = typeSize.isAccessibilitySize
        GroupTitle("Period").padding(.top, 6)
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: big ? 3 : 5), spacing: 10) {
            ForEach(FlowIntensity.allCases, id: \.self) { f in
                FlowStep(flow: f, on: log.flow == f) { change { $0.flow = f } }
            }
        }
        .padding(.top, 4)
        if log.flow.level >= FlowIntensity.LIGHT.level {
            TButton(day == today ? "My period ended today" : "My period ended on \(Dates.short(day))", kind: .text) {
                model.tracking.logPeriodEnd(day)
                withAnimation(Motion.fade) { saved = true }
                UIAccessibility.post(notification: .announcement, argument: "Period end saved")
            }
        }

        GroupTitle("Mood").padding(.top, 18)
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: big ? 3 : 5), spacing: 10) {
            ForEach(1...5, id: \.self) { s in
                let on = log.moodScore == s
                Button { change { $0.moodScore = $0.moodScore == s ? 0 : s } } label: {
                    VStack(spacing: 2) {
                        MoodBlob(score: s, selected: on, size: 52)
                        T(TrackingCatalog.moodFaceLabels[s - 1], .caption, on ? c.ink : c.inkMuted, lines: 1).minimumScaleFactor(0.8)
                    }.frame(maxWidth: .infinity)
                }
                .buttonStyle(PressScale())
                .accessibilityLabel(TrackingCatalog.moodFaceLabels[s - 1])
                .accessibilityAddTraits(on ? [.isSelected] : [])
            }
        }
        FlowLayout(spacing: 8) {
            ForEach(uniq(TrackingCatalog.defaultMoods + model.settings.customMoods), id: \.self) { m in
                Chip(m, selected: log.moods.contains(m)) {
                    change { l in if l.moods.contains(m) { l.moods.removeAll { $0 == m } } else { l.moods.append(m) } }
                }
            }
        }
        .padding(.top, 10)
        HStack {
            Field(label: "", text: $newMood, placeholder: "Add your own mood", submitLabel: .done, onSubmit: addMood)
            TButton("Add", kind: .text, enabled: !newMood.isBlank, action: addMood)
        }
        .padding(.top, 8)

        GroupTitle("Symptoms").padding(.top, 18)
        T("Tap to add. Tap again for moderate, then severe.", .caption, c.inkFaint).padding(.bottom, 8)
        let all = uniq(TrackingCatalog.defaultSymptoms + model.settings.customSymptoms)
        let shown = showAllSymptoms ? all : Array(all.prefix(8))
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: big ? 2 : 4), spacing: 8) {
            ForEach(shown, id: \.self) { name in symptomTile(name) }
        }
        if !showAllSymptoms && all.count > 8 { TButton("All symptoms", kind: .text) { withAnimation(Motion.gentle(reduced)) { showAllSymptoms = true } } }
        if showAllSymptoms {
            HStack {
                Field(label: "", text: $newSymptom, placeholder: "Add your own symptom", onSubmit: addSymptom)
                TButton("Add", kind: .text, enabled: !newSymptom.isBlank, action: addSymptom)
            }
        }

        DisclosureRow(title: "Energy, sleep, water", detail: log.energyLevel > 0 ? "Energy \(log.energyLevel)" : nil, open: $moreOpen)
        if moreOpen {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    T("Energy", .bodySm, c.inkMuted); Spacer()
                    T(TrackingCatalog.energyLabels.first { $0.0 == log.energyLevel }?.1 ?? "Not set", .caption, c.inkMuted)
                }
                EnergyBars(value: log.energyLevel) { v in change { $0.energyLevel = $0.energyLevel == v ? 0 : v } }
                T("Sleep quality", .bodySm, c.inkMuted).padding(.top, 14)
                FlowLayout(spacing: 8) {
                    ForEach(0..<5, id: \.self) { i in
                        Chip(TrackingCatalog.sleepLabels[i], selected: log.sleepQuality == i + 1) {
                            change { $0.sleepQuality = $0.sleepQuality == i + 1 ? 0 : i + 1 }
                        }
                    }
                }
                .padding(.top, 6)
                HStack {
                    T("Water: \(log.waterGlasses) glasses", .bodySm, c.inkMuted)
                    Spacer()
                    IconBtn(Icons.minus, "One glass less") { change { $0.waterGlasses = max(0, $0.waterGlasses - 1) } }
                    IconBtn(Icons.plus, "One more glass") { change { $0.waterGlasses = min(30, $0.waterGlasses + 1) } }
                }
                .padding(.top, 14)
            }
            .padding(.bottom, 12)
        }
        DisclosureRow(title: "Medication, notes and voice", detail: nil, open: $notesOpen)
        if notesOpen {
            VStack(alignment: .leading, spacing: 12) {
                Field(label: "Medication or supplements", text: textBinding(\.medicationNote, 200), placeholder: "e.g. ibuprofen 400 mg")
                Field(label: "Movement", text: textBinding(\.exerciseNote, 200), placeholder: "e.g. a short walk")
                Field(label: "Private note", text: textBinding(\.journalText, 4000), placeholder: "Anything you want to remember", multiline: true)
                VoiceJournal(day: day, hasKey: log.voiceNoteKey != nil,
                             onTranscript: { text in change { $0.journalText = ($0.journalText + " " + text).trimmed } },
                             onBackedUp: { key in change { $0.voiceNoteKey = key } })
            }
        }
        if !log.isEmpty {
            TButton("Clear this day", kind: .text, icon: Icons.trash, action: clearDay).padding(.top, 16)
                .accessibilityIdentifier("log.clear")
        }
    }

    private func uniq(_ a: [String]) -> [String] { var seen = Set<String>(); return a.filter { seen.insert($0).inserted } }

    private func textBinding(_ key: WritableKeyPath<DailyLog, String>, _ limit: Int) -> Binding<String> {
        Binding(get: { log[keyPath: key] }, set: { v in change(debounce: true) { $0[keyPath: key] = v.take(limit) } })
    }

    private func addMood() {
        let m = newMood.trimmed
        guard !m.isEmpty else { return }
        model.settingsStore.addCustomMood(m)
        change { if !$0.moods.contains(m) { $0.moods.append(m) } }
        newMood = ""
    }

    private func addSymptom() {
        let s = newSymptom.trimmed
        guard !s.isEmpty else { return }
        model.settingsStore.addCustomSymptom(s)
        change { $0.symptoms[s] = .MILD }
        newSymptom = ""
    }

    private func symptomTile(_ name: String) -> some View {
        let sev = log.symptoms[name]
        let on = sev != nil
        return Button {
            change { l in
                switch l.symptoms[name] {
                case nil: l.symptoms[name] = .MILD
                case .MILD: l.symptoms[name] = .MODERATE
                case .MODERATE: l.symptoms[name] = .SEVERE
                case .SEVERE: l.symptoms[name] = nil
                }
            }
        } label: {
            VStack(spacing: 6) {
                TIcon(symptomIcons[name] ?? Icons.spark, size: 22, color: on ? c.lilacDeep : c.inkMuted)
                T(name, .caption, align: .center, lines: 2).minimumScaleFactor(0.85)
                HStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { i in Circle().fill(c.lilacDeep.opacity(on && i < (sev?.level ?? 0) ? 1 : (on ? 0.25 : 0))).frame(width: 7, height: 7) }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 92)
            .padding(.horizontal, 4)
            .background(on ? c.fertileSoft : c.sand, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(on ? c.fertile : .clear, lineWidth: 2))
        }
        .buttonStyle(PressScale())
        .sensoryFeedback(trigger: sev) { _, new in
            switch new { case .MILD: .impact(weight: .light); case .MODERATE: .impact(weight: .medium); case .SEVERE: .impact(weight: .heavy); case nil: .selection }
        }
        .accessibilityLabel("\(name), \(sev.map { $0.label.lowercased() } ?? "not logged")")
        .accessibilityHint("Tap to change severity")
    }
}

private struct FlowStep: View {
    let flow: FlowIntensity
    let on: Bool
    let action: () -> Void
    @Environment(\.palette) private var c
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle().fill(on ? (flow == .NONE ? c.tan : c.period) : (flow == .NONE ? c.sand : c.periodSoft)).frame(width: 54, height: 54)
                    if flow == .NONE { TIcon(Icons.close, size: 18) }
                    else { TIcon(Icons.drop, size: CGFloat(10 + flow.level * 4), color: on ? c.onPeriod : c.periodDeep) }
                }
                T(flow == .NONE ? "None" : flow.label, .caption, on ? c.ink : c.inkMuted, lines: 1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScale())
        .accessibilityLabel(flow == .NONE ? "No flow" : "\(flow.label) flow")
        .accessibilityAddTraits(on ? [.isSelected] : [])
    }
}

struct EnergyBars: View {
    let value: Int
    let onSet: (Int) -> Void
    @Environment(\.palette) private var c
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(1...5, id: \.self) { i in
                Button { onSet(i) } label: {
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(i <= value ? c.banana : c.sand).frame(height: CGFloat(14 + i * 8))
                        // The whole column is the target, not just the short bar.
                        .frame(maxWidth: .infinity, minHeight: 56, alignment: .bottom).contentShape(Rectangle())
                }
                .buttonStyle(PressScale(scale: 0.94))
                .accessibilityLabel("Energy \(i), \(TrackingCatalog.energyLabels[i - 1].1)")
                .accessibilityAddTraits(i == value ? [.isSelected] : [])
            }
        }
        .frame(height: 56)
        .sensoryFeedback(.selection, trigger: value)
        .padding(.top, 6)
    }
}

private struct DisclosureRow: View {
    let title: String
    let detail: String?
    @Binding var open: Bool
    @Environment(\.palette) private var c
    @Environment(\.tuulitReducedMotion) private var reduced
    var body: some View {
        Button { withAnimation(Motion.gentle(reduced)) { open.toggle() } } label: {
            VStack(spacing: 0) {
                HStack {
                    T(title, .subtitle)
                    Spacer()
                    if let detail { T(detail, .bodySm, c.inkMuted) }
                    TIcon(Icons.chevD, size: 18, color: c.inkFaint).rotationEffect(.degrees(open ? 180 : 0))
                }
                .frame(minHeight: 56)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressRow())
        .accessibilityValue(open ? "Expanded" : "Collapsed")
    }
}
