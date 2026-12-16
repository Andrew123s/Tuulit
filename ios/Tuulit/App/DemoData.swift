#if DEBUG
import Foundation
import TuulitCore

/// Sample logs for the automated App Store screenshots. Compiled into debug builds only, so a
/// release build contains no test modes.
enum DemoData {
    static var isOn: Bool { ProcessInfo.processInfo.arguments.contains("-demo") }

    @MainActor static func seed(_ m: AppModel) {
        let today = Dates.today()
        m.settingsStore.completeOnboarding(cycleLength: 28, periodLength: 5, regularity: .REGULAR, reminders: false, discreet: true, aiContext: false)
        m.settingsStore.setDisplayName("Maya")
        if ProcessInfo.processInfo.arguments.contains("-demo-dark") { m.settingsStore.setTheme(.DARK) } else { m.settingsStore.setTheme(.LIGHT) }
        for (i, ago) in [124, 96, 67, 39, 11].enumerated() {
            let start = today - ago
            let flows: [FlowIntensity] = [.MEDIUM, .HEAVY, .MEDIUM, .LIGHT, .LIGHT]
            for d in 0..<5 {
                m.tracking.saveDailyLog(DailyLog(epochDay: start + d, flow: flows[d],
                                                 symptoms: d < 2 ? ["Cramps": d == 0 ? .MODERATE : .MILD, "Fatigue": .MILD] : [:],
                                                 moods: d < 2 ? ["Low"] : ["Calm"], moodScore: 2 + min(d, 2), energyLevel: 2 + d / 2))
            }
            for d in stride(from: 6, to: 26, by: 3) where start + d < today {
                m.tracking.saveDailyLog(DailyLog(epochDay: start + d, symptoms: d > 20 ? ["Bloating": .MILD] : [:],
                                                 moods: d > 20 ? ["Irritated"] : ["Happy", "Energetic"], moodScore: d > 20 ? 3 : 5, energyLevel: d > 20 ? 2 : 4))
            }
            if i > 1 { m.tracking.savePainLog(PainLog(epochDay: start, intensity: 5 + i % 2, location: "Lower abdomen", painType: "Cramping", durationHours: 3,
                                                      medicationTaken: "Heat pad", impactedWorkOrStudy: false, impactedExercise: true, impactedSleep: false, notes: "")) }
        }
        m.tracking.saveDailyLog(DailyLog(epochDay: today, symptoms: ["Cramps": .MODERATE, "Fatigue": .MILD], moods: ["Calm"], moodScore: 4, energyLevel: 4, sleepQuality: 4, waterGlasses: 5))
        m.unlocked = true
    }
}
#endif
