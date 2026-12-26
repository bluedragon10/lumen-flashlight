# Lumen Flashlight — Native iOS App (SwiftUI + AVFoundation)

Controls your iPhone's **actual rear camera LED flash** with real variable analog brightness (`setTorchModeOn(level:)`), 10 signal patterns, full-screen color Screen Lamp (with automatic 100% display brightness boost), Morse code transmitter, custom 16-step beat sequencer, haptics, wake lock, sleep timer, and optional audio tone sync.

## Requirements
- A Mac with **Xcode 14 or newer** (free from the Mac App Store)
- An **iPhone running iOS 16+** (a free Apple ID works — no paid Apple Developer account needed to install on your own phone)
- A USB cable (or wireless Xcode pairing)

## Install on Your iPhone (3 Steps)
1. Clone this repo on your Mac and open `ios/LumenFlashlight.xcodeproj` in Xcode:
   ```bash
   git clone https://github.com/bluedragon10/lumen-flashlight.git
   open lumen-flashlight/ios/LumenFlashlight.xcodeproj
   ```
2. Select **LumenFlashlight** in the left Project Navigator → **Signing & Capabilities** tab:
   - Choose your **Personal Team** (Apple ID) under **Team**.
   - If Xcode says the Bundle Identifier is already taken, change `com.bluedragon10.lumenflashlight` to something unique (for example `com.yourname.lumenflashlight`).
3. Plug in your iPhone, pick it in Xcode's device selector at the top, and press **Run (`⌘R`)**.
   - First time installing with a free Apple ID: on your iPhone open **Settings → General → VPN & Device Management**, tap your Apple ID under **Developer App**, and tap **Trust**.

> Note: Xcode's iOS Simulator does not have a camera LED torch, so it automatically falls back to the optical emitter preview and Screen Lamp. On a physical iPhone, `Auto` and `LED` drive the real rear LED flash with smooth variable brightness (`5%–100%`).

## Project Structure
- `LumenFlashlightApp.swift` — `@main` entry point and background torch safety shutdown
- `TorchHardware.swift` — `AVFoundation` rear LED controller (`setTorchModeOn(level:)`) + display brightness boost
- `SignalAudioEngine.swift` — click-free `AVAudioEngine` sine wave tone synthesizer
- `FlashlightEngine.swift` — monotonic signal clock (`RunLoop.common`), patterns, timer, haptics, persistence
- `Models.swift` — patterns, light modes, Kelvin/RGB math, ITU Morse compiler, saved presets
- `ContentView.swift` — SwiftUI optical emitter UI, waveform `Canvas`, 5-tab deck, Screen Lamp overlay
- `Assets.xcassets/` — `1024×1024` `AppIcon.png` and amber `AccentColor`
