"""Render the Play feature graphic (1024x500) and 9:16 phone screenshots (1080x1920) with headless Edge."""
import re, subprocess, sys, pathlib
from PIL import Image

repo = pathlib.Path(sys.argv[1])
work = pathlib.Path(sys.argv[2])
out = repo / "docs" / "store"
out.mkdir(parents=True, exist_ok=True)
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
web = repo / "website" / "public"
u = lambda p: pathlib.Path(p).resolve().as_uri()

banana = re.search(r"<g transform.*?</g>", (out / "play-icon.svg").read_text(encoding="utf-8"), re.S).group(0)
mascot = lambda size: f'<svg width="{size}" height="{size}" viewBox="30 22 52 66">{banana}</svg>'

BASE = f"""
@font-face {{ font-family: Fraunces; src: url('{u(web/'fonts/fraunces.woff2')}'); font-weight: 300 700; }}
@font-face {{ font-family: Jakarta; src: url('{u(web/'fonts/jakarta.woff2')}'); font-weight: 300 800; }}
* {{ box-sizing: border-box; margin: 0; }}
body {{ overflow: hidden; font-family: Jakarta, sans-serif; color: #2b2320; }}
h1, h2 {{ font-family: Fraunces, serif; font-weight: 600; letter-spacing: -0.02em; }}
.phone {{ background: #2b2320; padding: 12px; border-radius: 56px; box-shadow: 0 30px 60px rgba(43,35,32,.22); }}
.phone img {{ display: block; border-radius: 44px; }}
"""


def render(name, html, w, h):
    page = work / f"{name}.html"
    page.write_text(f"<html><head><style>{BASE}</style></head><body style='width:{w}px;height:{h}px'>{html}</body></html>", encoding="utf-8")
    shot = work / f"{name}.png"
    subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
                    "--virtual-time-budget=3000", f"--window-size={w},{h}", f"--screenshot={shot}", page.as_uri()],
                   check=True, capture_output=True)
    im = Image.open(shot).convert("RGB")
    assert im.size == (w, h), im.size
    im.save(out / f"{name}.png", optimize=True)
    print(name, im.size)


# Feature graphic: 1024 x 500. Keep text away from the edges (Play may crop or overlay).
screen = lambda s: u(web / "screens" / f"{s}.webp")
render("feature-graphic", f"""
<div style="position:relative;width:1024px;height:500px;background:#fff0c2;overflow:hidden">
  <div style="position:absolute;width:560px;height:560px;border-radius:50%;background:#f7c948;right:-120px;top:-150px"></div>
  <div style="position:absolute;width:300px;height:300px;border-radius:50%;background:#fdddd3;left:-110px;bottom:-150px"></div>
  <div style="position:absolute;left:72px;top:92px;width:470px">
    <div style="display:flex;align-items:center;gap:14px">{mascot(86)}
      <h1 style="font-size:84px;line-height:1">Tuulit</h1></div>
    <h2 style="font-size:40px;line-height:1.12;margin-top:22px;font-weight:500">Period &amp; cycle care,<br>with a little warmth</h2>
    <p style="font-size:21px;color:#6b5a50;margin-top:18px;font-weight:500">Track, find comfort, and share<br>only what you choose.</p>
  </div>
  <div class="phone" style="position:absolute;left:600px;top:70px;transform:rotate(-6deg);padding:8px;border-radius:34px">
    <img src="{screen('today')}" style="width:190px;border-radius:27px"></div>
  <div class="phone" style="position:absolute;left:790px;top:40px;transform:rotate(5deg);padding:8px;border-radius:34px">
    <img src="{screen('calendar')}" style="width:190px;border-radius:27px"></div>
</div>""", 1024, 500)

# Phone screenshots: 1080 x 1920 (9:16), caption above a framed screen.
shots = [
    ("today", "#fdddd3", "Know your cycle", "Honest predictions, at a glance"),
    ("log", "#ece5f7", "Log how you really feel", "Flow, mood, symptoms, sleep and more"),
    ("calendar", "#ffe7da", "Your whole cycle, clearly", "Periods, predictions and history"),
    ("care", "#fff0c2", "Comfort for hard days", "Guided sessions for cramps, calm and sleep"),
    ("play", "#fdddd3", "Two minutes off", "Gentle games and quizzes, no streaks"),
]
for i, (s, tint, title, sub) in enumerate(shots, 1):
    render(f"screenshot-{i}-{s}", f"""
<div style="width:1080px;height:1920px;background:{tint};position:relative;overflow:hidden">
  <div style="position:absolute;width:900px;height:900px;border-radius:50%;background:rgba(255,255,255,.45);left:-260px;top:-420px"></div>
  <div style="position:relative;text-align:center;padding-top:110px">
    <h2 style="font-size:76px;line-height:1.08;padding:0 70px">{title}</h2>
    <p style="font-size:38px;color:#6b5a50;margin-top:22px;font-weight:500">{sub}</p>
  </div>
  <div class="phone" style="position:absolute;left:186px;top:440px">
    <img src="{screen(s)}" style="width:684px"></div>
</div>""", 1080, 1920)
