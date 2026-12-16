# iOS implementation status

Updated 2026-12-16. The app builds and runs in Apple's simulators through GitHub Actions (`.github/workflows/ios.yml`). It hasn't run on a real iPhone yet.

| Area | Status | Notes |
|---|---|---|
| TuulitCore (cycle maths, safety, store, sync rules) | Tested | Runs on Linux and macOS for every change |
| Design system, log sheet, tabs, buttons | Tested in the simulator | Reviewed in light, dark and large text. See `IOS_DESIGN_REVIEW.md` |
| Screens and local features | Tested in the simulator | Onboarding, logging, undo, tabs, settings and one game are covered by UI tests; the rest is checked by eye or not yet |
| Account, backup, consent, Ask, Connect | Built, not tested end to end | Needs `GoogleService-Info.plist` from a Firebase iOS app |
| Push notifications | Built, not tested | Needs an APNs key and a real iPhone |
| Face ID, dictation, recording | Built, not tested | Needs a real iPhone |
| App Store checks | Automated | `ios/tools/preflight.py`; checklist in `APP_STORE_SUBMISSION.md` |
| App Store upload | Not started | Needs the Apple Developer Program and signing |
