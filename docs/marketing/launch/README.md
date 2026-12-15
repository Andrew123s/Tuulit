# Google Play launch assets

| File | Use |
|---|---|
| `tuulit-launch-flyer-4x5.png` | Feed post, 1080 × 1350, with a QR code to the Play listing |
| `tuulit-launch-flyer-story.png` | Story or status, 1080 × 1920 |
| `tuulit-launch-motion-9x16.mp4` | Reels, TikTok, Shorts, 1080 × 1920, 60 fps, 23 s, with sound |
| `tuulit-launch-motion-cover.jpg` | Cover image for the video |

Rebuild from `src/` (needs Node 22+, ffmpeg, Python with numpy/scipy, Playwright's headless Chromium):

```
node shot.mjs still flyer.html ../tuulit-launch-flyer-4x5.png 1080 1350
node shot.mjs still flyer.html ../tuulit-launch-flyer-story.png 1080 1920 "f=story"
python audio.py a.wav
node shot.mjs video motion.html v.mp4 1080 1920 60 23
ffmpeg -i v.mp4 -i a.wav -c:v copy -af loudnorm=I=-14:TP=-1.5 -ar 48000 -c:a aac -b:a 256k ../tuulit-launch-motion-9x16.mp4
```

The soundtrack is original (synthesised in `audio.py`), so it carries no music licence.
When the iPhone app is live, change "App Store: coming soon" in `flyer.html` and `motion.html`.
