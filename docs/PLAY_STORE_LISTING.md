# Google Play listing: Tuulit 2.3.1

Copy each block into Play Console → **Grow users → Store presence → Main store listing**, and the release notes into the release. Character counts were checked against Play's limits.

## App details

| Field | Value |
|---|---|
| App name (30 max) | `Tuulit: Period & Cycle Care` |
| Default language | English (United Kingdom) – en-GB |
| App or game | App |
| Category | Health & Fitness |
| Tags (pick up to 5) | Period tracker, Women's health, Self-care, Mood tracker, Wellness |
| Email | ycomspacegh@gmail.com |
| Website | https://tuulit.app |
| Privacy policy | https://tuulit.app/privacy |
| Account deletion URL (Data safety) | https://tuulit.app/account-deletion |

## Short description (80 max)

```
Track your cycle, mood and pain, find comfort, and share only what you choose
```

## Full description (4,000 max)

```
Tuulit is a warm, private companion for your period and the days around it. Track your cycle, notice how you feel, find comfort when it's hard, and share only what you choose with the people you trust.

TRACK YOUR CYCLE
• Log your period, flow, mood, symptoms, energy, sleep, water and more in a few taps
• Honest predictions for your next period and your cycle phases, with a clear calendar and history
• Insights and a mood map that show your own patterns over time
• A pain journal: intensity, location, what helped and what it got in the way of
• Voice notes and a private journal for the days that need more than a tap

COMFORT FOR HARD DAYS
• Guided sessions for cramps, breathing and sleep
• Your own comfort library and survival kit
• Gentle games and quick quizzes when you need a distraction
• A cheerful banana mascot that changes with your mood

ASK TUULIT
• Ask questions about periods, symptoms and your cycle, and get clear, friendly answers
• Explain a term, check a myth, or prepare questions for a doctor's appointment
• Only if you switch it on, answers can take a short summary of your own logs into account
• Ask Tuulit gives general information, not medical advice. If something sounds urgent, it tells you to seek care

SHARE ONLY WHAT YOU CHOOSE
• Invite a partner, parent or friend with Tuulit Connect
• Every permission starts off. You decide what they see, such as "period started" or "rough day"
• Your symptoms, moods, notes and journal are never shared
• Send an SOS message when you need support, and stop sharing at any time

PRIVATE BY DESIGN
• Your account keeps your logs backed up, so a new phone picks up where you left off
• Data on your phone is stored in an encrypted database
• Your backup lives in Europe, readable only by your own signed-in account
• No ads, no analytics, no advertising trackers. We never sell your data
• Optional app lock with a PIN, and discreet notifications that show no cycle words on your lock screen
• Export your data at any time, and delete your account and backup from inside the app

Tuulit is for people aged 16 and over. It isn't a medical device and doesn't diagnose, treat or prevent any condition. It is not a form of contraception. Always talk to a qualified health professional about your health.

Made by Ycomspace in Germany.
```

## Release notes for 2.3.1 (500 max)

This is the first release on Google Play, so the notes introduce the app.

```
Welcome to Tuulit!
• Track your period, mood, symptoms and pain, with honest cycle predictions
• Comfort sessions, gentle games and quizzes for hard days
• Ask Tuulit: clear answers to your questions about periods and your cycle
• Tuulit Connect: share only the updates you choose with someone you trust
• Your account keeps your logs backed up and private. Signing out removes them from the phone
• Encrypted on your phone, no ads, no tracking
```

For a later update to people already on 2.2.0 or earlier (test builds), use this instead:

```
• Sign-in is now required, so your logs are always backed up and restored on a new phone
• Confirm your email with one tap; you can resend the link from the app
• Signing out now removes your data from this phone (your backup stays safe)
• Ask Tuulit works again, with full answers and clearer error messages
• Fixes and security improvements
```

## Graphics

| Asset | Requirement | Status |
|---|---|---|
| App icon | 512 × 512 PNG, 32-bit, up to 1 MB | Ready: `docs/store/play-icon-512.png` (rendered from the adaptive icon's vector drawables, cropped like the launcher; source `docs/store/play-icon.svg`). Upload it square: Play rounds the corners itself. |
| Feature graphic | 1024 × 500 PNG or JPEG | Ready: `docs/store/feature-graphic.png` |
| Phone screenshots | 2–8, 16:9 or 9:16, each side 320–3840 px | Ready: `docs/store/screenshot-1-today.png` to `screenshot-5-play.png` (1080 × 1920, 9:16), in upload order. Made from the website's screens with captions. The Ask and You screens were left out: they show an old test build ("Ask isn't connected yet", "Account and backup: Not set up"). Retake those on 2.3.1 with a signed-in account to add them. Re-render with `python docs/store/render_store_art.py . <temp-dir>`. |

## App content answers

### Data safety

- **Does your app collect or share any of the required user data types?** Yes.
- **Is all of the user data collected by your app encrypted in transit?** Yes.
- **Do you provide a way for users to request that their data is deleted?** Yes, in the app and at https://tuulit.app/account-deletion.
- **Shared with third parties:** none. Google (Firebase, Gemini), Cloudflare and Brevo process data on our behalf as service providers, which Play doesn't count as sharing.

| Data type | Collected | Required or optional | Ephemeral | Purposes |
|---|---|---|---|---|
| Personal info → Email address | Yes | Required | No | Account management, App functionality |
| Personal info → Name | Yes | Optional | No | App functionality |
| Personal info → User IDs | Yes | Required | No | Account management, App functionality |
| Health and fitness → Health info | Yes | Required (backup) | No | App functionality |
| Messages → Other in-app messages (Connect SOS and notes) | Yes | Optional | No | App functionality |
| Audio → Voice or sound recordings | Yes | Optional (voice-note backup) | No | App functionality |
| Device or other IDs (push token) | Yes | Required | No | App functionality |

Ask Tuulit questions are sent to the AI provider and not stored on the server. Play's form has no separate "processed ephemerally" health row, so they are covered by Health info above.

### Other declarations

| Section | Answer |
|---|---|
| App access | Login required. Add a reviewer account under **App access** with its email and password, already **email-confirmed**. Note that Ask, Connect and backup need a confirmed email. |
| Ads | No ads |
| Content rating | Complete the IARC questionnaire honestly: health reference app, no violence, no user-generated content visible to strangers, Connect messages only between people who invited each other |
| Target audience | 16 and over. Not designed for children. |
| News app | No |
| Health apps | Declare **Period tracking / menstrual health**. Not a medical device. |
| Financial features, government app | No |

## Before you submit

1. ~~Explicit consent screen.~~ Added in 2.3.1: a consent checkbox at sign-up and a consent screen for existing accounts (`docs/AUTH_AND_SESSION.md`). Upload **2.3.1** (versionCode 6), not 2.3.0.
2. **Impressum.** German operators need a legal notice with a postal address (audit item 1).
3. **Gemini on a paid project**, so prompts aren't used for training (audit item 3).
4. Website live on `https://tuulit.app` with the 1.1 policy (`docs/website/DEPLOYMENT.md`).
5. After upload, add the **app signing key** SHA-256 from Play Console → App signing to Firebase, together with the upload key's, so Play Integrity and App Check work for Play installs.
6. Reviewer account created and confirmed (see App access).
