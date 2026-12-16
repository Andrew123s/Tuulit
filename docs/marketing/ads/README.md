# Google Play ads

These promote the live Android app only.

| File | Use |
|---|---|
| `tuulit-ad-60s-9x16.mp4` | Reels, TikTok, Shorts. 1080 × 1920, 60 fps, one minute, with sound |
| `tuulit-ad-60s-cover.jpg` | Cover image for the video |
| `tuulit-flyer-surprise-*.png` | "White jeans? Wear them." |
| `tuulit-flyer-search-*.png` | "You, at 2 a.m." |
| `tuulit-flyer-friends-*.png` | "Every mood. Every body. Every cycle." |

Each flyer comes as `4x5` (feed, 1080 × 1350) and `story` (1080 × 1920).

Play link: https://play.google.com/store/apps/details?id=app.tuulit

## Captions

**Video**

> White jeans. Big plans. And then… 🩸 Tag the friend who'd turn up with a hot water bottle. Tuulit is free on Google Play. Link in bio.

**White jeans**

> Wear the white jeans. Tuulit estimates when your period is likely to show up, so you can plan around it. Free on Google Play.

**You, at 2 a.m.**

> Is it my period or my personality? Asking for all of us. Which one is in your search history? 👇

**Friends**

> Every mood, every body, every cycle. Send this to the group chat. 💛

## Rebuild

Run from `src/`. It needs Node 22+, ffmpeg, Python with numpy and scipy, and Playwright's headless Chromium. It reuses the renderer, fonts and instruments in `../launch/src`.

```
sh flyers.sh
python audio.py a.wav
node ../../launch/src/shot.mjs video ad.html v.mp4 1080 1920 60 60
ffmpeg -i v.mp4 -i a.wav -c:v copy -af loudnorm=I=-14:TP=-1.5 -ar 48000 -c:a aac -b:a 256k ../tuulit-ad-60s-9x16.mp4
```

The characters, film and music are original, so there's no stock or music licence to clear.
