# Space Shooter — Galactic Defense

**My personal arcade shooter.** A single-file HTML5 game — no build step, no dependencies, no accounts.

![Version](https://img.shields.io/badge/version-2.1.0-brightgreen) ![Single file](https://img.shields.io/badge/single%20file-index.html-orange) ![Platform](https://img.shields.io/badge/platform-browser%20%7C%20mobile-blue)

▶️ **Play it:** https://sp3yt.github.io/space-shooter/

---

## What this is

A vertical space shooter I built and maintain. You pilot one ship against endless waves of enemy craft, collect power-ups, and try to beat your own high score. The entire game — markup, styling, and logic — lives in `index.html`.

- **Waves:** every 15 kills starts the next wave. Spawn rate and enemy speed ramp up with each wave.
- **Lives:** you start with 3. A hit costs one life and gives you ~1.6 seconds of invulnerability. The run ends at zero — your best score is saved in the browser.
- **Power-ups:** destroyed enemies can drop spread shot, rapid fire, or an extra life.

## Controls

### Desktop
| Action | Keys |
| --- | --- |
| Move | Arrow keys or `W` `A` `S` `D` |
| Fire | Hold `Space`, or hold the mouse button |
| Pause / resume | `P` or `Esc` |
| Start / restart | `Enter`, `Space`, or the on-screen button |

### Phone / tablet
| Action | Gesture |
| --- | --- |
| Move | Drag anywhere on the screen — the ship follows your finger, hovering slightly above it so it stays visible |
| Fire | Automatic — you fire continuously while playing |
| Pause | Switch away from the app; it freezes and resumes when you come back |

Both control schemes are always active: the game detects touch and shows the matching hints on the start screen.

## Enemies

| Enemy | HP | Points | Behavior |
| --- | --- | --- | --- |
| Scout | 1 | 10 | Common, no return fire |
| Fighter | 2 | 25 | Shoots back |
| Raider | 3 | 45 | Bigger, shoots more often |
| Brute | 8 | 80 | Slow, tanky, hits hard |
| Hunter | 2 | 50 | Fast and aggressive |
| Support | 1 | 30 | Regenerates HP over time |

## Power-ups

| Drop | Effect | Duration |
| --- | --- | --- |
| **S** — spread | Adds a shot direction (up to 3-way) | 15 s |
| **R** — rapid | Roughly doubles fire rate | 10 s |
| **+** — life | Adds one life (max 5) | — |

## Android

The Android build is the same game in a fullscreen WebView shell: one Java activity, no third-party libraries, and `index.html` bundled inside the APK — so it plays **offline**.

**No APK is published yet** — the Releases page is still empty. A signed build can be produced locally in under a minute:

### Build the APK (no Android Studio, no SDK)

```bash
pkg install aapt2 d8 apksigner zipalign openjdk-17   # Termux
bash android/build.sh
```

Output: `android/build/SpaceShooter-2.1.0.apk`, signed with `~/keys/space-shooter.jks`. **Keep that keystore** — Android will only install updates signed with the same key.

## Running it locally

```bash
git clone https://github.com/sp3yt/space-shooter.git
cd space-shooter
python3 -m http.server 8000
# open http://localhost:8000
```

Or just open `index.html` directly — everything is inline except the Google Fonts stylesheet, which falls back to system fonts offline.

## Project layout

```text
space-shooter/
├── index.html     # the entire game (markup, CSS, JS)
├── android/       # WebView shell, icon set and APK build script
└── README.md
```

Tuning lives in the `CONFIG` object at the top of the script: player speed, bullet speed, fire cooldowns, spawn interval, power-up chance and durations, wave kill target, max lives.

## Tech

- Vanilla HTML5 Canvas 2D — no frameworks, no bundler
- Pointer Events for unified mouse/touch input
- `localStorage` for the personal best score
- GitHub Pages serving the web build

## Ownership

© 2026 sp3. All rights reserved.

This is a personal project, not an open-source template. The code is public so the game can be played and reviewed — it is not offered for reuse, redistribution, or contributions.
