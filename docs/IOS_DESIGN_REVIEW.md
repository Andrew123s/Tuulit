# iOS design review: log sheet, tabs and buttons

Reviewed 2026-12-16. iPhone only; the Android app is unchanged. Colours, fonts, icons and the banana stay the same on both phones. What changed is how the iPhone app responds to touch.

## Motion rules (`ios/Tuulit/Design/Motion.swift`)

| Situation | Motion |
|---|---|
| A tap started it | Spring with no bounce, response 0.35 s |
| A drag or flick started it | The same spring with a slight overshoot (damping 0.82) |
| Pulling past an edge | Resistance that grows with distance |
| Reduce Motion is on | Cross-fades and dimming, no sliding or scaling |
| Reduce Transparency or Increase Contrast is on | Solid bar with a visible border |

Springs can be interrupted, so a second tap or a change of direction continues from where things are on screen.

## Log sheet

| Before | Why it matters | Now |
|---|---|---|
| Text typed just before closing or changing day could be lost | Lost health notes | Always saved before the sheet closes, the day changes or the app goes to the background |
| "Done" sat at the end of a long scroll | Hard to reach, easy to miss | Pinned at the bottom, within thumb reach |
| The day scrolled out of sight | You could log on the wrong day | The day stays pinned at the top |
| Days changed with a jump | No sense of direction | Drag the date sideways: the page follows your finger and stretches when there's no later day |
| "Saved" appeared behind the sheet | Nobody saw it | "Saved" appears under the date |
| Clearing a day asked for confirmation | Slows everyone down, and still couldn't be undone | Clears at once, with Undo |
| "My period ended today" also showed on past days | Wrong label | Shows the actual date |
| Fixed-size buttons | Cut off at large text sizes | The grid changes shape at accessibility sizes |

## Tabs

| Before | Now |
|---|---|
| Solid bar that blocked the page | Floating bar: Liquid Glass when built with Xcode 26, blur otherwise. Content fades out beneath it |
| The highlight jumped | The highlight slides between tabs |
| Tapping the selected tab only popped the stack | First tap goes back to the tab's first screen, the next scrolls to the top |
| VoiceOver could reach hidden tabs | Hidden tabs are hidden from VoiceOver |
| All four tabs were built at launch | Each is built the first time it's opened |
| Custom back button on every screen | System navigation bar, back button and edge swipe |

## Buttons and controls

- Every button responds on touch-down. Rows tint, buttons shrink slightly, and with Reduce Motion they dim.
- Chips, small buttons and text buttons are at least 44 pt tall.
- The segmented control has a thumb you can drag.
- Haptics mark a choice, a save or a severity step. Nothing else vibrates.
- Toasts rise from the bottom and can be flicked away.
