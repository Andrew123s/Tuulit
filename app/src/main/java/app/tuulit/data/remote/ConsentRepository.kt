package app.tuulit.data.remote

import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.SetOptions
import kotlinx.coroutines.tasks.await

/**
 * Explicit consent to process health data (GDPR Art. 9(2)(a)), required before anything is backed up.
 *
 * The record lives on the account's own root document, `users/{uid}.healthConsent`, so it follows the
 * person to a new phone and can be shown as proof of consent. Only the owner can read or write it
 * (firestore.rules: `users/{uid}`). Withdrawing consent means deleting the account and its backup.
 */
class ConsentRepository(private val firebase: Firebase) {

    companion object {
        /** Bump when the consent wording or the privacy policy's health-data section changes materially. */
        const val VERSION = "2026-11-28"
        /** The privacy policy version the consent text points to (website/src/data/site.ts). */
        const val POLICY_VERSION = "1.1"
    }

    /** True or false from the account record; null if it couldn't be read (offline). */
    suspend fun hasConsented(uid: String): Boolean? = runCatching {
        val db = firebase.firestore ?: return null
        val snap = db.collection("users").document(uid).get().await()
        @Suppress("UNCHECKED_CAST")
        (snap.get("healthConsent") as? Map<String, Any?>)?.get("version") == VERSION
    }.getOrNull()

    /** Writes the consent record. Returns false if it couldn't be written (it is retried later). */
    suspend fun record(uid: String): Boolean = runCatching {
        val db = firebase.firestore ?: return false
        val consent = mapOf(
            "version" to VERSION,
            "policyVersion" to POLICY_VERSION,
            "platform" to "android",
            "acceptedAt" to FieldValue.serverTimestamp(),
        )
        db.collection("users").document(uid).set(mapOf("healthConsent" to consent), SetOptions.merge()).await()
        true
    }.getOrDefault(false)
}
