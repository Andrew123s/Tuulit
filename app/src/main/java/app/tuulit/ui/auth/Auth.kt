package app.tuulit.ui.auth

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.selection.toggleable
import androidx.compose.ui.platform.LocalContext
import android.content.Intent
import android.net.Uri
import app.tuulit.BuildConfig
import app.tuulit.ui.designsystem.Radius
import androidx.compose.ui.Alignment
import androidx.compose.ui.draw.clip
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import app.tuulit.data.remote.AuthResult
import app.tuulit.data.remote.AuthState
import app.tuulit.domain.Validation
import app.tuulit.ui.FixedScreen
import app.tuulit.ui.VSpace
import app.tuulit.ui.container
import app.tuulit.ui.designsystem.AppBar
import app.tuulit.ui.designsystem.ButtonKind
import app.tuulit.ui.designsystem.Field
import app.tuulit.ui.designsystem.IconBtn
import app.tuulit.ui.designsystem.Mascot
import app.tuulit.ui.designsystem.MascotMood
import app.tuulit.ui.designsystem.Notice
import app.tuulit.ui.designsystem.NoticeKind
import app.tuulit.ui.designsystem.T
import app.tuulit.ui.designsystem.TButton
import app.tuulit.ui.designsystem.Tuulit
import app.tuulit.ui.designsystem.TuulitIcons
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

enum class AuthMode { SIGN_IN, REGISTER, FORGOT }

/** Sign in, create account and password reset. Firebase Authentication (email and password). */
@Composable
fun AuthScreen(startMode: AuthMode, onDone: () -> Unit, onClose: () -> Unit) {
    val c = container()
    val scope = rememberCoroutineScope()
    var mode by remember { mutableStateOf(startMode) }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var name by remember { mutableStateOf("") }
    var showPw by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf<String?>(null) }
    var info by remember { mutableStateOf<String?>(null) }
    var emailErr by remember { mutableStateOf<String?>(null) }
    var pwErr by remember { mutableStateOf<String?>(null) }
    var agreed by remember { mutableStateOf(false) }
    var agreeErr by remember { mutableStateOf(false) }

    fun submit() {
        error = null; info = null
        emailErr = Validation.email(email)
        pwErr = when (mode) { AuthMode.REGISTER -> Validation.password(password); AuthMode.SIGN_IN -> if (password.isEmpty()) "Enter your password." else null; else -> null }
        agreeErr = mode == AuthMode.REGISTER && !agreed
        if (emailErr != null || pwErr != null || agreeErr) return
        busy = true
        scope.launch {
            val r = when (mode) {
                AuthMode.SIGN_IN -> c.auth.signIn(email, password)
                AuthMode.REGISTER -> c.auth.register(email, password, name).also {
                    if (it is AuthResult.Ok) {
                        if (name.isNotBlank()) c.prefs.setDisplayName(name)
                        c.auth.currentUid?.let { uid -> c.rememberSignupConsent(uid) }
                    }
                }
                AuthMode.FORGOT -> c.auth.sendPasswordReset(email)
            }
            busy = false
            when {
                r is AuthResult.Failed -> error = r.message
                mode == AuthMode.FORGOT -> { info = "If an account exists for $email, a reset link is on its way."; mode = AuthMode.SIGN_IN }
                else -> onDone()
            }
        }
    }

    FixedScreen {
        AppBar(onBack = onClose, closeIcon = true)
        Column(Modifier.weight(1f).verticalScroll(rememberScrollState())) {
            Mascot(if (mode == AuthMode.REGISTER) MascotMood.HAPPY else MascotMood.WARM, 72.dp, Modifier.padding(top = 4.dp))
            T(when (mode) { AuthMode.SIGN_IN -> "Welcome back"; AuthMode.REGISTER -> "Create your account"; AuthMode.FORGOT -> "Reset your password" },
                Tuulit.type.headline, modifier = Modifier.padding(top = 12.dp))
            T(when (mode) {
                AuthMode.SIGN_IN -> "Sign in to pick up where you left off."
                AuthMode.REGISTER -> "Your account keeps your logs backed up, lets you restore Tuulit on a new phone and unlocks Ask and Connect."
                AuthMode.FORGOT -> "Enter your email and we'll send a link to choose a new password."
            }, Tuulit.type.bodySm, Tuulit.colors.inkMuted, Modifier.padding(top = 8.dp, bottom = 20.dp))
            if (!c.firebase.isConfigured) Notice("Accounts aren't available yet", app.tuulit.data.remote.Firebase.notConfiguredMessage, Modifier.padding(bottom = 16.dp))
            if (mode == AuthMode.REGISTER) {
                Field("Name (optional)", name, { name = it.take(40) }, placeholder = "First name or nickname", helper = "Only shown to you and people you connect with.",
                    keyboard = KeyboardOptions(imeAction = ImeAction.Next))
                VSpace(14.dp)
            }
            Field("Email", email, { email = it.trim(); emailErr = null }, placeholder = "you@example.com", error = emailErr,
                keyboard = KeyboardOptions(keyboardType = KeyboardType.Email, imeAction = if (mode == AuthMode.FORGOT) ImeAction.Done else ImeAction.Next))
            if (mode != AuthMode.FORGOT) {
                VSpace(14.dp)
                Field("Password", password, { password = it; pwErr = null }, placeholder = if (mode == AuthMode.REGISTER) "At least 10 characters, with a number" else "",
                    error = pwErr, keyboard = KeyboardOptions(keyboardType = KeyboardType.Password, imeAction = ImeAction.Done),
                    visual = if (showPw) VisualTransformation.None else PasswordVisualTransformation(),
                    trailing = { IconBtn(TuulitIcons.Eye, if (showPw) "Hide password" else "Show password", { showPw = !showPw }) })
            }
            if (mode == AuthMode.REGISTER) {
                VSpace(18.dp)
                ConsentCheck(agreed, { agreed = it; agreeErr = false }, HealthConsent.CHECKBOX, agreeErr)
                if (agreeErr) T("Tick the box to create your account. Tuulit can't work without storing your logs.", Tuulit.type.caption, Tuulit.colors.alert, Modifier.padding(top = 6.dp))
                PolicyLinks(Modifier.padding(top = 6.dp))
                T("By creating an account you accept the Terms of Use and confirm you're 16 or older.", Tuulit.type.caption, Tuulit.colors.inkMuted, Modifier.padding(top = 2.dp))
            }
            error?.let { Notice("That didn't work", it, Modifier.padding(top = 12.dp), kind = NoticeKind.MEDICAL) }
            info?.let { Notice("Check your inbox", it, Modifier.padding(top = 12.dp)) }
        }
        TButton(when (mode) { AuthMode.SIGN_IN -> "Sign in"; AuthMode.REGISTER -> "Create account"; AuthMode.FORGOT -> "Send reset link" },
            ::submit, Modifier.fillMaxWidth(), loading = busy, enabled = c.firebase.isConfigured)
        when (mode) {
            AuthMode.SIGN_IN -> {
                TButton("Forgot password?", { mode = AuthMode.FORGOT; error = null }, Modifier.fillMaxWidth().padding(top = 4.dp), kind = ButtonKind.TEXT)
                TButton("Create an account instead", { mode = AuthMode.REGISTER; error = null }, Modifier.fillMaxWidth(), kind = ButtonKind.TEXT)
            }
            AuthMode.REGISTER -> TButton("Sign in instead", { mode = AuthMode.SIGN_IN; error = null }, Modifier.fillMaxWidth().padding(top = 4.dp), kind = ButtonKind.TEXT)
            AuthMode.FORGOT -> TButton("Back to sign in", { mode = AuthMode.SIGN_IN; error = null }, Modifier.fillMaxWidth().padding(top = 4.dp), kind = ButtonKind.TEXT)
        }
    }
}

/**
 * Full-screen gate for a signed-in account whose email isn't confirmed. It never loops: the person can
 * resend (with a cooldown), re-check, or sign out and use another account. It re-checks every 10 seconds
 * while visible and whenever the app returns to the foreground (for example after tapping the link).
 */
@Composable
fun VerifyEmailScreen(email: String) {
    val c = container()
    val scope = rememberCoroutineScope()
    var checking by remember { mutableStateOf(false) }
    var sending by remember { mutableStateOf(false) }
    var cooldown by remember { mutableStateOf(0) }
    var message by remember { mutableStateOf<String?>(null) }
    var error by remember { mutableStateOf<String?>(null) }
    val owner = androidx.lifecycle.compose.LocalLifecycleOwner.current

    suspend fun check(manual: Boolean) {
        val st = runCatching { c.auth.refresh() }.getOrNull()
        if (manual && (st as? AuthState.SignedIn)?.emailVerified != true) {
            error = if (st == null) "We couldn't check right now. Check your connection and try again."
                    else "Not confirmed yet. Open the link in the email, then tap this again."
            message = null
        }
    }
    LaunchedEffect(email) { while (true) { delay(10_000); check(false) } }
    LaunchedEffect(cooldown) { if (cooldown > 0) { delay(1_000); cooldown-- } }
    androidx.compose.runtime.DisposableEffect(owner) {
        val obs = androidx.lifecycle.LifecycleEventObserver { _, e -> if (e == androidx.lifecycle.Lifecycle.Event.ON_RESUME) scope.launch { check(false) } }
        owner.lifecycle.addObserver(obs)
        onDispose { owner.lifecycle.removeObserver(obs) }
    }

    FixedScreen {
        Column(Modifier.weight(1f).verticalScroll(rememberScrollState())) {
            Mascot(MascotMood.WARM, 72.dp, Modifier.padding(top = 24.dp))
            T("Confirm your email", Tuulit.type.headline, modifier = Modifier.padding(top = 12.dp))
            T("We sent a confirmation link to", Tuulit.type.bodySm, Tuulit.colors.inkMuted, Modifier.padding(top = 8.dp))
            T(email, Tuulit.type.subtitle, modifier = Modifier.padding(top = 2.dp, bottom = 16.dp))
            Notice("Can't find it?", "Open the email on any device and tap the link, then come back here. " +
                "Check your spam and promotions folders, and search for \"Tuulit\". It can take a few minutes to arrive.")
            message?.let { Notice("Email sent", it, Modifier.padding(top = 12.dp)) }
            error?.let { Notice("Not yet", it, Modifier.padding(top = 12.dp), kind = NoticeKind.MEDICAL) }
        }
        TButton("I've confirmed my email", {
            checking = true
            scope.launch { check(true); checking = false }
        }, Modifier.fillMaxWidth(), loading = checking)
        TButton(if (cooldown > 0) "Send the email again (${cooldown}s)" else "Send the email again", {
            sending = true; error = null; message = null
            scope.launch {
                when (val r = c.auth.sendVerification()) {
                    AuthResult.Ok -> { message = "A new link is on its way to $email. Only the newest link works."; cooldown = 60 }
                    is AuthResult.Failed -> error = r.message
                }
                sending = false
            }
        }, Modifier.fillMaxWidth().padding(top = 4.dp), kind = ButtonKind.TEXT, enabled = cooldown == 0 && !sending)
        // Nothing is stored for an unconfirmed account, so signing out here needs no backup or wipe.
        TButton("Use a different account", { c.auth.signOut() }, Modifier.fillMaxWidth(), kind = ButtonKind.TEXT)
    }
}

/** Shown while a freshly signed-in account's backup is restored, and if that restore fails. */
@Composable
fun RestoreScreen(failedMessage: String?) {
    val c = container()
    FixedScreen {
        Column(Modifier.weight(1f).fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
            Mascot(if (failedMessage == null) MascotMood.HAPPY else MascotMood.WARM, 96.dp)
            T(if (failedMessage == null) "Getting your Tuulit ready…" else "We couldn't restore your backup",
                Tuulit.type.headline, modifier = Modifier.padding(top = 16.dp))
            T(failedMessage?.let { "Check your connection and try again. ($it)" } ?: "Restoring your backup. This only takes a moment.",
                Tuulit.type.bodySm, Tuulit.colors.inkMuted, Modifier.padding(top = 8.dp))
        }
        if (failedMessage != null) {
            TButton("Try again", { c.retryRestore() }, Modifier.fillMaxWidth())
            TButton("Continue without restoring", { c.continueWithoutRestore() }, Modifier.fillMaxWidth().padding(top = 4.dp), kind = ButtonKind.TEXT)
        }
    }
}

/** This build has no Firebase configuration, so nobody can sign in. There is deliberately no way past it. */
@Composable
fun AccountsUnavailableScreen() = FixedScreen {
    Column(Modifier.weight(1f).fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
        Mascot(MascotMood.WARM, 96.dp)
        T("Tuulit can't sign you in", Tuulit.type.headline, modifier = Modifier.padding(top = 16.dp))
        T(app.tuulit.data.remote.Firebase.notConfiguredMessage, Tuulit.type.bodySm, Tuulit.colors.inkMuted, Modifier.padding(top = 8.dp))
    }
}

/** Shown in You → Account while the email address is unverified. Polls until verified. */
@Composable
fun VerifyEmailNotice(modifier: Modifier = Modifier) {
    val c = container()
    val scope = rememberCoroutineScope()
    val state by c.auth.state.collectAsState(initial = c.auth.current)
    val s = state as? AuthState.SignedIn ?: return
    if (s.emailVerified) return
    var sent by remember { mutableStateOf(false) }
    var msg by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(s.uid) { while (true) { delay(15_000); runCatching { c.auth.refresh() } } }
    Notice("Confirm your email", msg ?: "We sent a link to ${s.email}. Confirming keeps your account recoverable.", modifier, action = {
        TButton(if (sent) "Sent" else "Send again", {
            scope.launch {
                val r = c.auth.sendVerification()
                sent = r is AuthResult.Ok
                msg = (r as? AuthResult.Failed)?.message
            }
        }, kind = ButtonKind.TEXT, enabled = !sent)
    })
}

/** App lock (PIN). The PIN is checked against a PBKDF2 hash; it is never stored. */
@Composable
fun LockScreen(onUnlocked: () -> Unit) {
    val c = container()
    val scope = rememberCoroutineScope()
    var pin by remember { mutableStateOf("") }
    var wrong by remember { mutableStateOf(0) }
    var lockedUntil by remember { mutableStateOf(0L) }
    fun check(p: String) {
        scope.launch {
            if (c.prefs.verifyPin(p)) onUnlocked()
            else {
                wrong++; pin = ""
                if (wrong % 5 == 0) lockedUntil = System.currentTimeMillis() + 30_000
            }
        }
    }
    FixedScreen {
        Column(Modifier.weight(1f).fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
            Mascot(MascotMood.WARM, 56.dp, Modifier.padding(top = 56.dp))
            T("Enter your PIN", Tuulit.type.headline, modifier = Modifier.padding(top = 16.dp))
            PinDots(pin.length, 4.coerceAtLeast(pin.length), Modifier.padding(top = 20.dp))
            if (wrong > 0) T(if (System.currentTimeMillis() < lockedUntil) "Too many tries. Wait 30 seconds." else "That PIN didn't match.",
                Tuulit.type.bodySm, Tuulit.colors.alert, Modifier.padding(top = 12.dp))
        }
        Keypad(
            onDigit = { d ->
                if (System.currentTimeMillis() < lockedUntil) return@Keypad
                if (pin.length < 6) pin += d
                if (pin.length >= 4) scope.launch { if (c.prefs.verifyPin(pin)) onUnlocked() else if (pin.length == 6) check(pin) }
            },
            onDelete = { pin = pin.dropLast(1) },
            onSubmit = { if (pin.length >= 4) check(pin) },
        )
    }
}

@Composable
fun PinDots(filled: Int, total: Int, modifier: Modifier = Modifier) {
    val col = Tuulit.colors
    Row(modifier.semantics { contentDescription = "$filled digits entered" }, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
        repeat(total) { i ->
            Box(
                Modifier.size(14.dp).clip(CircleShape)
                    .then(if (i < filled) Modifier.background(col.period) else Modifier.border(1.5.dp, col.tan, CircleShape))
            )
        }
    }
}

@Composable
fun Keypad(onDigit: (String) -> Unit, onDelete: () -> Unit, onSubmit: () -> Unit) {
    val keys = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "OK", "0", "DEL")
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        keys.chunked(3).forEach { row ->
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                row.forEach { k ->
                    when (k) {
                        "OK" -> Box(Modifier.size(72.dp), contentAlignment = Alignment.Center) { TButton("Enter", onSubmit, kind = ButtonKind.TEXT) }
                        "DEL" -> Box(Modifier.size(72.dp), contentAlignment = Alignment.Center) { TButton("Delete", onDelete, kind = ButtonKind.TEXT) }
                        else -> KeyButton(k) { onDigit(k) }
                    }
                }
            }
        }
    }
}

@Composable
private fun KeyButton(label: String, onClick: () -> Unit) {
    Box(
        Modifier.size(72.dp).clip(CircleShape).background(Tuulit.colors.sand).clickable(role = Role.Button, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) { T(label, Tuulit.type.headline) }
}


/** Wording of the explicit health-data consent (GDPR Art. 9(2)(a)). Version: ConsentRepository.VERSION. */
object HealthConsent {
    const val CHECKBOX = "I agree that Tuulit stores and processes my health information (periods, symptoms, moods, pain and journal entries) " +
        "to run the app, and backs it up to my account on servers in Europe, as described in the Privacy Policy."
    const val WITHDRAW = "You can withdraw your consent at any time by deleting your account, which also deletes your backup."
    const val TERMS_URL = "https://tuulit.app/terms"
}

/** A checkbox row for consent. The whole row is the touch target and is announced as a checkbox. */
@Composable
fun ConsentCheck(checked: Boolean, onChange: (Boolean) -> Unit, text: String, error: Boolean = false) {
    val col = Tuulit.colors
    val shape = RoundedCornerShape(Radius.md)
    Row(
        Modifier.fillMaxWidth().clip(shape)
            .background(if (checked) col.bananaSoft else col.oat)
            .border(1.5.dp, if (error) col.alert else if (checked) col.banana else col.hairline, shape)
            .toggleable(value = checked, role = Role.Checkbox, onValueChange = onChange)
            .padding(14.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        val box = RoundedCornerShape(7.dp)
        Box(
            Modifier.size(24.dp).clip(box).background(if (checked) col.ink else col.cream)
                .border(1.5.dp, if (checked) col.ink else col.inkFaint, box),
            contentAlignment = Alignment.Center,
        ) { if (checked) Icon(TuulitIcons.Check, null, Modifier.size(16.dp), tint = col.onInk) }
        T(text, Tuulit.type.bodySm, modifier = Modifier.weight(1f))
    }
}

/** Links to the Privacy Policy and Terms on tuulit.app. */
@Composable
fun PolicyLinks(modifier: Modifier = Modifier) {
    val ctx = LocalContext.current
    fun open(url: String) { runCatching { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) } }
    Row(modifier, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
        TButton("Privacy Policy", { open(BuildConfig.TUULIT_PRIVACY_URL) }, kind = ButtonKind.TEXT)
        TButton("Terms of Use", { open(HealthConsent.TERMS_URL) }, kind = ButtonKind.TEXT)
    }
}

/**
 * Shown to a confirmed account that hasn't agreed to health-data processing yet (accounts from before
 * 2.3.0, or after the consent wording changes). Nothing is backed up or restored until they agree.
 * Declining leads to signing out (nothing uploaded, this phone's copy erased) or deleting the account.
 */
@Composable
fun ConsentScreen() {
    val c = container()
    val scope = rememberCoroutineScope()
    var agreed by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var declining by remember { mutableStateOf(false) }
    var password by remember { mutableStateOf("") }
    var error by remember { mutableStateOf<String?>(null) }

    FixedScreen {
        Column(Modifier.weight(1f).verticalScroll(rememberScrollState())) {
            Mascot(MascotMood.WARM, 72.dp, Modifier.padding(top = 24.dp))
            T("Your health data", Tuulit.type.headline, modifier = Modifier.padding(top = 12.dp))
            T("Tuulit keeps your logs in an encrypted database on your phone and backs them up to your account, " +
                "so they're safe if you lose or change your phone. Because this is health information, we need your clear agreement first.",
                Tuulit.type.bodySm, Tuulit.colors.inkMuted, Modifier.padding(top = 8.dp, bottom = 16.dp))
            if (!declining) {
                ConsentCheck(agreed, { agreed = it }, HealthConsent.CHECKBOX)
                T(HealthConsent.WITHDRAW, Tuulit.type.caption, Tuulit.colors.inkMuted, Modifier.padding(top = 8.dp))
                PolicyLinks(Modifier.padding(top = 4.dp))
            } else {
                Notice("Tuulit needs this to work", "Without your agreement we can't store or back up your logs, so you can't use Tuulit with this account. " +
                    "You can sign out (nothing more is uploaded and this phone's copy is erased), or delete your account and everything in its backup.")
                VSpace(14.dp)
                Field("Password, to delete your account", password, { password = it; error = null },
                    keyboard = KeyboardOptions(keyboardType = KeyboardType.Password, imeAction = ImeAction.Done), visual = PasswordVisualTransformation())
            }
            error?.let { Notice("That didn't work", it, Modifier.padding(top = 12.dp), kind = NoticeKind.MEDICAL) }
        }
        if (!declining) {
            TButton("Agree and continue", { busy = true; c.acceptConsent() }, Modifier.fillMaxWidth(), loading = busy, enabled = agreed)
            TButton("I don't agree", { declining = true }, Modifier.fillMaxWidth().padding(top = 4.dp), kind = ButtonKind.TEXT)
        } else {
            TButton("Delete my account", {
                busy = true
                scope.launch {
                    val r = c.account.deleteAccount(password)
                    if (r is AuthResult.Failed) error = r.message
                    busy = false
                }
            }, Modifier.fillMaxWidth(), kind = ButtonKind.DANGER, loading = busy, enabled = password.isNotEmpty() && !busy)
            TButton("Sign out", { scope.launch { c.signOut(force = true) } }, Modifier.fillMaxWidth().padding(top = 4.dp), kind = ButtonKind.TEXT)
            TButton("Go back", { declining = false; error = null }, Modifier.fillMaxWidth(), kind = ButtonKind.TEXT)
        }
    }
}
