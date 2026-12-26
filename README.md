# Lumen Flashlight

An installable, offline-ready pattern flashlight and full-screen color light modes app built with vanilla HTML, CSS, and JavaScript.

**Live site:** https://bluedragon10.github.io/lumen-flashlight/

## Features
- **Dual Output Modes:** `Auto`, `LED` (rear camera flash via the `MediaStreamTrack` torch constraint), `Screen` (edge-to-edge phone diffuser lamp), and `Both`.
- **10 Signal Patterns:** `Steady`, `Strobe` (0.5–12 Hz with photosensitivity confirmation guard), `SOS` (ITU Morse timing), `Beacon`, `Breathe`, `Candle`, `Emergency` (alternating red/blue burst with safety confirmation), `Heartbeat`, `Morse` (custom text transmitter with live active-character ribbon), and `Custom` (16-step beat sequencer with saved presets).
- **8 Light Modes + Color Controls:** `Pure White`, `Warm Lamp`, `Amber Glow`, `Night Red`, `Hazard`, `Ocean Blue`, `Trail Green`, `Custom`, plus a `2000K–6500K` white temperature slider and brightness control.
- **Utilities:** Momentary `Hold Flash`, quick `SOS`, auto-off sleep timer (`1–30 min`), optional Web Audio tone sync, Screen Wake Lock, live waveform timeline, and keyboard shortcuts (`Space`, `M`, `F`, `0–9`, `Esc`).
- **Offline PWA:** Zero external dependencies with a cache-first service worker (`sw.js`) and web app manifest (`manifest.webmanifest`).

## Device Notes
- **Android Chrome (HTTPS):** Supports real rear camera LED torch control in `Auto`, `LED`, or `Both` mode.
- **iOS Safari & Desktop:** Automatically falls back to the full-screen diffuser lamp and optical emitter preview for all patterns and color modes.

## Native iOS App (Real Rear LED Torch on iPhone)
If you want to control your iPhone's physical rear camera LED flash with smooth variable brightness (`5%–100%`), open [`ios/LumenFlashlight.xcodeproj`](ios/LumenFlashlight.xcodeproj) in Xcode and follow [`ios/README.md`](ios/README.md).

