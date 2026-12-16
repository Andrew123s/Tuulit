#!/usr/bin/env python3
"""App Store preflight for Tuulit iOS.

Fails when the source contains something App Review rejects: dead links, placeholder or
developer-facing text, unused permissions, missing privacy files, private APIs or test modes
that would reach a release build.

    python3 ios/tools/preflight.py         before archiving (also needs the Firebase file and Team ID)
    python3 ios/tools/preflight.py --ci    on CI, where those two private files don't exist
"""
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

IOS = Path(__file__).resolve().parent.parent
APP = IOS / "Tuulit"
CI = "--ci" in sys.argv
problems: list[str] = []


def check(ok: bool, message: str) -> None:
    print(("  ok    " if ok else "  FAIL  ") + message)
    if not ok:
        problems.append(message)


sources = {p: p.read_text(encoding="utf-8") for p in APP.rglob("*.swift")}
code = "\n".join(sources.values())
project = (IOS / "project.yml").read_text(encoding="utf-8")
config = (IOS / "Config" / "Tuulit.xcconfig").read_text(encoding="utf-8")


def setting(name: str) -> str:
    m = re.search(rf"^{name}\s*=\s*(.*)$", config, re.M)
    return m.group(1).strip().replace("$()", "") if m else ""


print("Links")
site = setting("TUULIT_SITE_URL")
urls = [f"{site}/{p}" for p in ("privacy", "terms", "contact", "account-deletion")]
urls += sorted(set(re.findall(r'"(https://[^"\\]+)"', sources[APP / "App" / "Links.swift"])) - {"https://", "https://tuulit.netlify.app"})
urls.append(setting("TUULIT_API_BASE_URL") + "/health")
for url in urls:
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (Macintosh) AppleWebKit/605.1.15 Safari/605.1.15"})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            status = r.status
    except urllib.error.HTTPError as e:
        status = e.code
    except Exception as e:  # DNS, TLS, timeout
        status = str(e)
    own = url.startswith((site, setting("TUULIT_API_BASE_URL")))
    if status in (403, 405, 429) and not own:
        print(f"  note  {url} refuses automated checks ({status}); open it by hand")
    else:
        check(status == 200, f"{url} loads ({status})")

print("Text people see")
strings = [(p.name, s) for p, t in sources.items() for line in t.splitlines() if not line.strip().startswith("//")
           for s in re.findall(r'"((?:[^"\\]|\\.)*)"', line)]
bad = re.compile(r"lorem|\bTODO\b|\bTBD\b|coming soon|placeholder text|\bbeta\b|this build|TUULIT_|docs/|\bAndroid\b|Google Play", re.I)
hits = [f"{f}: {s}" for f, s in strings if bad.search(s)]
check(not hits, "no placeholder, beta, developer or other-platform text" + ("".join("\n          " + h for h in hits)))

print("Permissions")
uses = {"NSMicrophoneUsageDescription": "requestRecordPermission", "NSSpeechRecognitionUsageDescription": "SFSpeechRecognizer.requestAuthorization",
        "NSFaceIDUsageDescription": "evaluatePolicy"}
for key in re.findall(r"^\s+(NS\w+UsageDescription):", project, re.M):
    check(key in uses and uses[key] in code, f"{key} is declared and used")
check("ATTrackingManager" not in code and "import AdSupport" not in code, "no tracking or advertising identifiers")
check("UIBackgroundModes" not in project, "no background modes")

print("Accounts and privacy")
check("deleteAccount(password:" in code, "account deletion is in the app")
check("ConsentCheck(isOn: $agreed" in code, "health-data consent is asked before backup")
check("model.canAsk" in code, "AI permission is asked before anything is sent")
check((APP / "Resources" / "PrivacyInfo.xcprivacy").exists(), "privacy manifest is present")

print("Release safety")
demo = sources[APP / "App" / "DemoData.swift"].strip()
check(demo.startswith("#if DEBUG") and demo.endswith("#endif"), "sample data is compiled into debug builds only")
check(not re.search(r"NSSelectorFromString|performSelector|dlopen|_UI[A-Z]|value\(forKey: \"_", code), "no private API patterns")
check("StoreKit" not in code and not re.search(r"stripe|paypal|checkout", code, re.I), "no payments, so nothing bypasses In-App Purchase")
check("import WebKit" not in code, "native screens, not a bundled web page")

if not CI:
    print("Needed on the Mac that archives")
    check((APP / "Resources" / "GoogleService-Info.plist").exists(), "GoogleService-Info.plist is in ios/Tuulit/Resources")
    local = IOS / "Config" / "Local.xcconfig"
    check(local.exists() and "TUULIT_TEAM_ID" in local.read_text(encoding="utf-8"), "Config/Local.xcconfig sets TUULIT_TEAM_ID")

print(f"\n{len(problems)} problem(s)" if problems else "\nReady.")
sys.exit(1 if problems else 0)
