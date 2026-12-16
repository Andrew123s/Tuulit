# iOS changelog

## 1.0.0 (in preparation): App Store version

Renumbered from 2.1.0, because this is the first iPhone release.

- **Log sheet, tabs and buttons** rebuilt with interruptible springs, press feedback and pinned controls. See `IOS_DESIGN_REVIEW.md`.
- **Fixed:** typed notes could be lost when the sheet closed or the day changed.
- **Fixed:** a data file that can't be read (phone locked) is no longer replaced by an empty one.
- **Consent:** nothing syncs until the email is confirmed and the person agrees to the backup. The record is shared with Android.
- **Accounts:** two accounts' logs are never mixed on one phone. Signing out offers to keep or erase the logs.
- **Ask:** asks permission before sending anything to the AI, shows sources and lets people report an answer.
- **Safety:** emergency call with the local number where it's known, and a link to crisis lines.
- **Face ID or Touch ID** for the app lock.
- **Permissions and push** are requested only when a feature needs them. Dictation is on-device only.
- **Preflight script** (`ios/tools/preflight.py`) and automatic screenshots.

## 2.1.0 (unreleased): first native iPhone version

- **Native app.** SwiftUI app with the same features as Android 2.1.0. It shares the same Firebase project, Firestore data and Cloudflare Worker.
- **TuulitCore package.** The Android domain logic, local store and sync rules, ported line for line, with tests.
- **Design.** The same palette, fonts, icons, banana mascot and illustrations as Android. The app icon is rendered from Android's launcher artwork.
- **iOS adaptations:**
  - native sheets
  - swipe-back
  - haptics
  - Dynamic Type
  - VoiceOver labels
  - Reduce Motion
  - an app-switcher privacy cover when app lock is on
  - Data Protection for the local store
- **Shared backend changes:**
  - The Worker sends a discreet APNs alert to iPhones.
  - Android now pulls on returning to the foreground.
  - Android now syncs the shared settings.
  - Android now uses fixed starter-kit IDs.
