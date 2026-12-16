import Foundation
import FirebaseFirestore

/// Explicit consent to process health data, required before anything is backed up. The record lives
/// on the account's own document (`users/{uid}.healthConsent`), the same one Android reads and
/// writes, so agreeing on one phone counts on the other.
@MainActor
final class ConsentService {
    /// Keep in step with Android's ConsentRepository when the wording changes.
    static let version = "2026-11-28"
    static let policyVersion = "1.1"
    /// Permission to send questions to the AI provider. Bump when the provider or the data sent changes.
    static let aiVersion = "2026-12-16"

    static let healthText = "I agree that Tuulit stores and processes my health information (periods, symptoms, moods, pain and journal entries) to run the app, and backs it up to my account on servers in Europe, as described in the Privacy Policy."

    private let firebase: FirebaseService
    init(firebase: FirebaseService) { self.firebase = firebase }

    /// True or false from the account record; nil if it couldn't be read (offline).
    func hasConsented(uid: String) async -> Bool? {
        guard let db = firebase.firestore else { return nil }
        guard let snap = try? await db.collection("users").document(uid).getDocument(source: .server) else { return nil }
        return (snap.data()?["healthConsent"] as? [String: Any])?["version"] as? String == ConsentService.version
    }

    /// Writes the consent record. Returns false if it couldn't be written (it is retried later).
    func record(uid: String) async -> Bool {
        guard let db = firebase.firestore else { return false }
        let consent: [String: Any] = ["version": ConsentService.version, "policyVersion": ConsentService.policyVersion,
                                      "platform": "ios", "acceptedAt": FieldValue.serverTimestamp()]
        do { try await db.collection("users").document(uid).setData(["healthConsent": consent], merge: true); return true } catch { return false }
    }
}
