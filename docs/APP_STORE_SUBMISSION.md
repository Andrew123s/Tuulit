# App Store submission

Version 1.0.0 (build 1), bundle ID `app.tuulit`. Everything here describes the iPhone app only.

Before each upload, run `python3 ios/tools/preflight.py`. It checks every link, permission and visible text, and stops if something Apple rejects is found.

## 1. Rejection checklist

"You" marks a step only the account owner can do.

| Apple rejects for | Status | How Tuulit handles it |
|---|---|---|
| Crashes and bugs | Covered by tests; **you** still need to test on a real iPhone | Core, app and UI tests run on three iPhone sizes for every change. A locked or damaged data file is never overwritten |
| Broken links | Met | Every link is checked on each build. Links use `tuulit.netlify.app` until `tuulit.app` works |
| Placeholder content | Met | Build-time check for placeholder and developer text |
| Incomplete information | **You** | Complete sections 2 to 5 in App Store Connect |
| Inaccurate descriptions or screenshots | Met | Screenshots come from the real app; the listing below names only features that exist |
| Substandard user interface | Met | Native SwiftUI. See `IOS_DESIGN_REVIEW.md` |
| Repeated submission of similar apps | Met | One app, one bundle ID |
| Minimal functionality | Met | Tracking, predictions, insights, care sessions, games and sharing work on the phone |
| Web page bundled as an app | Met | No web views |
| Bypassing In-App Purchase | Met | Nothing is sold |
| Hidden features | Met | Test modes exist in debug builds only. AI, Connect and games are described in the review notes |
| Marketing push notifications | Met | Only reminders the person turns on, and messages from people they connected with |
| Missing privacy policy | Met, with a wording update due | Linked at sign-up, consent, Privacy and Help. See section 6 |
| Collecting data without consent | Met | Nothing leaves the phone without an account and a ticked consent box. AI needs its own permission |
| Unnecessary permissions | Met | Microphone, speech, Face ID and notifications, each asked for when its feature is used |
| Missing account deletion | Met | You → Account and backup → Delete account |
| Misleading pricing | Met | Free, no subscription |
| Copyright or trademark | **You** confirm the name | Artwork is original; fonts use the Open Font License. Search for the name "Tuulit" in Apple's store and trademark registers |
| Harmful content | Met | Warning signs are checked on the phone, emergency and crisis contacts are shown, health sources are cited, and AI answers can be reported |
| Private APIs | Met | Build-time check |
| Battery drain or heat | Met by design; **you** check on a device | No background modes or location. Games and timers pause in the background. Full sync at most every 10 minutes |
| Beta, demo or trial version | Met | Version 1.0.0, no beta wording |
| No demo account | **You** | The app works without one, but Ask, Connect and backup need it. See section 4 |

No checklist can guarantee approval. Reviewers also make judgement calls.

## 2. Listing

- **Name:** Tuulit: Period & Cycle Care
- **Subtitle:** Track, understand, feel better
- **Category:** Health & Fitness (secondary: Lifestyle)
- **Price:** Free
- **Keywords:** `period,cycle,tracker,cramps,pms,mood,symptoms,ovulation,menstrual,calendar,self care,breathing`
- **Support URL:** https://tuulit.netlify.app/contact
- **Privacy policy URL:** https://tuulit.netlify.app/privacy
- **Marketing URL:** https://tuulit.netlify.app

**Promotional text**

> Your cycle, understood. Your hard days, handled. Log in seconds, see what's coming, and find a little comfort when you need it.

**Description**

> Tuulit is a warm, private companion for your menstrual cycle.
>
> LOG IN SECONDS
> Period, mood, symptoms, energy, sleep and water in one sheet. Every tap saves.
>
> SEE WHAT'S COMING
> Your cycle ring and calendar estimate your next period and learn from what you log.
>
> FEEL BETTER
> Guided breathing, stretches, heat and sleep sessions, a comfort library, and eight gentle games for a distraction. No streaks and no guilt.
>
> NOTICE PATTERNS
> Insights show how your cycle, mood and symptoms relate. The pain journal helps you prepare for an appointment and share a PDF.
>
> ASK
> Ask general questions about your body. Answers are written by an AI service and are never a diagnosis. Needs a free account and your permission.
>
> LET SOMEONE IN
> Share only what you choose with someone you trust. Needs a free account.
>
> PRIVATE BY DESIGN
> No account is needed to track. Your logs stay on your phone unless you choose to back up. No ads and no trackers. Lock the app with a PIN or Face ID.
>
> Tuulit gives general information, not medical advice. Predictions are estimates and must not be used as contraception.

**What's new:** The first version of Tuulit for iPhone.

**Screenshots:** download `ios-screenshots` from the latest GitHub Actions run. Use the light set from the iPhone Pro Max. Don't use the Ask screenshot unless the submitted build has Firebase set up.

## 3. Age rating and compliance

- Intended age is 16 and over. Answer the medical or treatment information question truthfully (it contains some), and choose the higher age if App Store Connect offers it.
- Encryption: standard HTTPS only, already declared in the app.
- EU: complete the trader declaration under the Digital Services Act. If you declare as a trader, Apple shows your contact details.
- Regulated medical device: Tuulit isn't designed as one. Confirm this yourself when Apple asks.

## 4. Review notes

Create one account in the app, confirm its email, agree to the backup, allow AI, and add some sample logs. Put its email and password only in App Store Connect, never in this public repository.

> Tuulit tracks periods and wellbeing. All tracking works without an account: choose "Get started".
>
> The demo account is for the features that need one: backup, Ask and Connect. Sign in from You → Account and backup.
>
> Ask: questions are answered by Google's Gemini through our server. The app explains what is sent and asks permission first. Answers have "Sources" and "Report answer" links.
>
> Connect: shares a small status with a trusted person through a one-time code. Nothing is shared until the owner switches it on.
>
> Health sources: You → Help and about. Account deletion: You → Account and backup → Delete account.
>
> Notifications: optional reminders, and messages from connected people. No marketing. There are no purchases.

## 5. App Privacy answers

Tracking: **No**. Each type below is linked to the person and used only for app functionality.

| Data type | When |
|---|---|
| Health | Backup; Ask questions and the optional summary |
| Email address | Account |
| Name | Optional display name |
| User ID | Account |
| Device ID | Push token for Connect |
| Audio data | Only recordings the person chooses to back up |
| Other user content | Notes, Ask questions, Connect messages |

## 6. Privacy policy: wording to update before submission

The live policy (version 1.1) was written for Android and doesn't match the iPhone app in these places. These changes aren't published yet. Please check them before they go live:

1. **"Tuulit needs an account"**: on iPhone an account is optional, and without one nothing is backed up.
2. **Signing out**: on iPhone the person chooses whether logs stay on the phone.
3. **Permissions**: add microphone, speech recognition, Face ID (handled by iOS; Tuulit never receives face data) and notifications.
4. **Dictation**: on iPhone it uses on-device recognition only.

## 7. Steps only you can do

1. Join the Apple Developer Program.
2. Register the iPhone app in Firebase, add the APNs key and turn on App Attest (`IOS_FIREBASE_SETUP.md`).
3. Put `GoogleService-Info.plist` and the Team ID in place.
4. Test on a real iPhone: sign-up, backup with Android, push, dictation, Face ID and account deletion.
5. Archive and upload with the Xcode version Apple requires at that time, on a Mac or a signed cloud build.
6. Fix the DNS of `tuulit.app`. The domain doesn't load, so any listing that links to it has a broken link.
