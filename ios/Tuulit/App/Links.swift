import Foundation
import TuulitCore

/// Every web page the app opens, in one place. `ios/tools/preflight.py` checks that each one loads.
enum Links {
    private static let site: String = {
        let s = Bundle.main.object(forInfoDictionaryKey: "TuulitSiteURL") as? String ?? ""
        return s.hasPrefix("https://") ? s : "https://tuulit.netlify.app"
    }()

    static var privacy: URL { page("privacy") }
    static var terms: URL { page("terms") }
    static var support: URL { page("contact") }
    static var accountDeletion: URL { page("account-deletion") }
    static let supportEmail = "ycomspacegh@gmail.com"
    static let crisisLines = URL(string: "https://findahelpline.com/")!

    private static func page(_ path: String) -> URL { URL(string: "\(site)/\(path)")! }
}

/// Published health information behind the general facts in Tuulit (cycle length, ovulation timing,
/// period pain, when to get help). Shown in Help and wherever the app gives health information.
struct MedicalSource: Identifiable {
    let topic: String
    let title: String
    let publisher: String
    let url: URL
    var id: String { url.absoluteString }

    static let all: [MedicalSource] = [
        MedicalSource(topic: "Cycle length, ovulation and the fertile window", title: "Periods", publisher: "NHS",
                      url: URL(string: "https://www.nhs.uk/conditions/periods/")!),
        MedicalSource(topic: "How the menstrual cycle works", title: "Your menstrual cycle", publisher: "US Office on Women's Health",
                      url: URL(string: "https://womenshealth.gov/menstrual-cycle/your-menstrual-cycle")!),
        MedicalSource(topic: "Cramps, heat and gentle movement", title: "Period pain", publisher: "NHS",
                      url: URL(string: "https://www.nhs.uk/symptoms/period-pain/")!),
        MedicalSource(topic: "Mood and body changes before a period", title: "PMS (premenstrual syndrome)", publisher: "NHS",
                      url: URL(string: "https://www.nhs.uk/conditions/pre-menstrual-syndrome/")!),
        MedicalSource(topic: "Very heavy bleeding", title: "Heavy periods", publisher: "NHS",
                      url: URL(string: "https://www.nhs.uk/conditions/heavy-periods/")!),
        MedicalSource(topic: "Severe or recurring pain", title: "Endometriosis fact sheet", publisher: "World Health Organization",
                      url: URL(string: "https://www.who.int/news-room/fact-sheets/detail/endometriosis")!),
        MedicalSource(topic: "Breathing exercises", title: "Breathing exercises for stress", publisher: "NHS",
                      url: URL(string: "https://www.nhs.uk/mental-health/self-help/guides-tools-and-activities/breathing-exercises-for-stress/")!),
    ]
}

/// The emergency number for the phone's region, where it is well established. When it isn't known,
/// the app shows the advice without a call button rather than guessing.
enum EmergencyNumber {
    private static let byRegion: [String: String] = {
        var m = ["US": "911", "CA": "911", "MX": "911", "GB": "999", "AU": "000", "NZ": "111", "IN": "112", "ZA": "112", "NG": "112", "GH": "112"]
        for r in ["AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR", "HU", "IE", "IT", "LV", "LT", "LU", "MT", "NL",
                  "PL", "PT", "RO", "SK", "SI", "ES", "SE", "IS", "LI", "NO", "CH"] { m[r] = "112" }
        return m
    }()

    static func number(region: String? = Locale.current.region?.identifier) -> String? { region.flatMap { byRegion[$0] } }
}
