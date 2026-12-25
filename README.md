# Pinball Buddies PinCast TV — Commercial Arcade Signage Kiosk

> **Native Jetpack Compose Android TV Kiosk (`com.pinballbuddies.app.tv.kiosk`)** — ~4.8 MB standalone sideload with hardware wake locks, Room SQLite offline caching, power-on auto-boot (`BootReceiver`), Android Keystore secure storage, and **zero-touch remote cloud OTA updates**.
> Turn a budget Android TV / Google TV device (such as the $15–$20 **Walmart Onn Full HD / Onn 4K Google TV**) or a **Fire OS 7/8 Fire TV Stick** into a 24/7 unattended arcade leaderboard & tournament display.

![PinCast Ambient Arcade Display Banner](./tv_banner.png)

---

## Hardware Compatibility (Read Before Buying!)

Pinball Buddies PinCast TV Kiosk is built for **hands-off power-on auto-launch**, **24/7 awake operation**, and **silent remote cloud updates** behind the bar or beside your pinball lineup:

| Hardware | OS | Status | Verified Notes |
| :--- | :--- | :--- | :--- |
| **Walmart Onn Full HD / Onn 4K / Onn 4K Pro / Google TV Streamer** | Android TV / Google TV (Android 12–14) | **Recommended (Verified)** | Best value & long-term choice. Verified on 1.5 GB RAM **Onn Full HD (Android 14)**: ~115 MB RAM, 0.3% frame jank, ~49s cold power-on to live carousel, and ~14s zero-touch silent cloud OTA updates with ADB turned OFF. |
| **Fire TV Stick 4K Max (2nd Gen), Fire TV Stick (Fire OS 7), Fire TV Cube (3rd Gen)** | Fire OS 7 / Fire OS 8 | **Supported (Verified)** | Android-based Fire OS — verified 24/7 across multi-TV commercial venues with full ADB install, power-on auto-boot, live Venue Connect status heartbeats, and remote cloud updates. |
| **Fire TV Stick 4K Select, Fire TV Stick HD, 3rd Gen Fire TV Stick 4K** | **Amazon Vega OS** | **Not Supported** | Amazon's Linux-based **Vega OS** does **not** run Android `.apk` files, refuses ADB port `5555` (shows a 6-digit Developer Mode code instead), blocks power-on auto-launch, and does not allow indefinite 24/7 wake locks. |
| **Amazon Signage Stick** | Signage OS | **Not Supported** | Locked to Amazon's pre-approved enterprise CMS partner list; does not support direct APK sideloading or custom kiosk packages. |

> **Quick Check on Fire TV:** If **Settings > My Fire TV > Developer Options** shows an **ADB Debugging (ON/OFF)** toggle, your stick runs **Fire OS** and is supported. If it shows **Developer Mode** with a **6-digit code**, it runs **Vega OS** and is not compatible with PinCast TV.

---

## Why the Native Jetpack Compose Sideload Kiosk?

Consumer TV web browsers and legacy WebView wrappers (like our retired `v1.0.0` Flutter build) consume 350–415 MB of RAM, thrash swap on 1.5 GB sticks, drop frames, and cannot keep screens awake or auto-boot reliably.

**Pinball Buddies PinCast TV Kiosk** (`com.pinballbuddies.app.tv.kiosk`) is a dedicated **~4.8 MB** native Android TV kiosk built on our shared Jetpack Compose TV engine plus commercial signage features:

- ⚡ **Ultra-Lean 1080p/4K Native Engine**: ~115 MB RAM (down from 413 MB), 0.3% jank (down from 37.3%), bundled OPDB machine artwork, smooth 1–9 tile high score leaderboards, active chases, upcoming events, live tournament brackets, and instant high-score celebration banners.
- 🔄 **Zero-Touch Remote Cloud OTA Updates**: Install once over Wi-Fi, turn ADB back **OFF** for security, and never touch the stick again. The kiosk listens in real time to cloud releases, downloads from trusted Pinball Buddies HTTPS origins, verifies the exact 64-character **SHA-256 checksum** and **APK signing certificate**, silently installs via Android `PackageInstaller`, and relaunches straight back into your live leaderboard carousel (~14 seconds end-to-end). Because it uses its own package ID (`com.pinballbuddies.app.tv.kiosk`), Google Play's non-kiosk TV app (`com.pinballbuddies.app.tv`) can never overwrite it.
- 🚀 **Hands-Off Power-On Auto-Boot**: Native `BootReceiver` + `SYSTEM_ALERT_WINDOW` overlay permission automatically takes over the screen when the arcade master power strip switches on, with automatic Wi-Fi reconnect retries and launcher focus re-assertion.
- 💾 **Offline-First Room SQLite Cache**: Boots directly into cached venue leaderboards even before venue Wi-Fi finishes associating, and keeps rotating smoothly across Wi-Fi hiccups.
- 📡 **Live Venue Connect Heartbeats & Multi-Screen Management**: Reports live online status every 15 seconds to your Venue Connect dashboard while preserving each screen's custom operator name (e.g. `Main 1`, `Back Room`), and responds instantly to remote playlist switches, screen spotlights, and refresh commands.
- 🛡️ **24/7 Sleep & OLED Burn-In Prevention**: Enforces `FLAG_KEEP_SCREEN_ON`, Doze battery exemption, permanent display timeout, disabled ambient screensavers, and subtle 120-second `±3px` OLED micro-pixel drift.
- 🎮 **PIN-Protected On-TV Venue Controls**: Press **Left / Right** on the TV remote to step slides, or press **OK**, **Up**, **Menu**, **Back**, or **Play/Pause** and enter your **6-digit Venue PIN** to switch display profiles, adjust Readability Zoom (`80%–130%`), toggle **Auto-Launch on Boot** or **Cloud Auto-Update**, check for updates manually, or unpair the TV.

---

## Quick Start (1-Click Automated Wi-Fi Sideload)

*Run once from your Mac, Windows, or Linux computer on the same Wi-Fi network. Automatically verifies the APK checksum and signing certificate, removes legacy PinCast packages (`com.pinballbuddies.venuedisplay` / `com.pinballbuddies.display`), locks Android 12–14 silent cloud update ownership, grants power-on auto-boot & 24/7 keep-awake permissions, and launches the display.*

1. **Enable ADB / USB Debugging on your TV device:**
   - **Walmart Onn / Google TV / Android TV:** **Settings (⚙️) > System > About > Android TV OS build** (press center **7 times**), then **Settings > System > Developer options > USB debugging > ON**.
   - **Amazon Fire TV (Fire OS 7/8 only):** **Settings (⚙️) > My Fire TV > About** (highlight device name & press center **7 times** if Developer Options is hidden), then **Settings > My Fire TV > Developer Options > ADB Debugging > ON**.
2. **Find your TV device's IP address:**
   - **Google TV / Android TV:** **Settings > Network & Internet > (Your Wi-Fi/Ethernet)**
   - **Fire TV (Fire OS 7/8):** **Settings > My Fire TV > About > Network** (e.g. `192.168.1.150`)
3. **Download and unzip the latest release package (`v2.0.1` — ships Native Kiosk `v1.2.5` / Build `10`):**
   ```bash
   # macOS / Linux
   curl -L -o pincast.zip https://github.com/PBJonny/pincast-tv/releases/latest/download/pinball-buddies-pincast-v2.0.1.zip
   unzip pincast.zip
   cd pincast
   ./scripts/setup-firestick.sh 192.168.1.150
   ```
   ```powershell
   # Windows (Command Prompt / PowerShell)
   curl.exe -L -o pincast.zip https://github.com/PBJonny/pincast-tv/releases/latest/download/pinball-buddies-pincast-v2.0.1.zip
   tar -xf pincast.zip
   cd pincast
   .\scripts\setup-firestick.bat 192.168.1.150
   ```
4. **Accept on your TV:** Select **"Always allow from this computer" > OK**.
5. **Pair & Lock Down:** Scan the on-screen **QR code** (or enter the **8-character Display Code** in Pinball Buddies) to link your venue or Home Turf, then turn **USB / ADB Debugging OFF** on the TV. Remote cloud updates stay active automatically with ADB turned OFF!

👉 *Read the complete walkthrough — including upgrading older sticks, manual sideload trade-offs, remote cloud OTA verification, and troubleshooting — in **[`HUMAN_INSTALL_GUIDE.md`](./HUMAN_INSTALL_GUIDE.md)**.*

*(Need just the signed APK directly? Download `https://pinballbuddies.com/pincast.apk` or from [GitHub Releases](https://github.com/PBJonny/pincast-tv/releases/latest). Note: use the 1-Click Installer above to enable silent zero-touch cloud updates, power-on auto-boot, and 24/7 sleep prevention.)*

---

## ⚡ Power-On & Cold Boot Behavior

> **Important Note for Staff & Operators:**
> When you switch on your TV or arcade master power strip in the morning, Android TV / Google TV and Fire OS take **~45 to 60 seconds** (`49s` measured on Walmart Onn Full HD) to finish booting, associate with venue Wi-Fi, and broadcast `BOOT_COMPLETED`.
>
> 👉 **Do not press buttons on the remote.** Pinball Buddies PinCast TV launches automatically straight into your live venue carousel (using cached leaderboards if Wi-Fi is still connecting, then syncing live automatically).

---

## Automated / CLI Deployment

Deploying via automated scripts or CLI tools?
👉 Refer to **[`AI_AGENT_INSTALL_GUIDE.md`](./AI_AGENT_INSTALL_GUIDE.md)** for deterministic ADB commands (including the Android 14 two-pass update-ownership bind), permission checks, and diagnostic logcat commands.

---

## Included Files in This Package

```text
pincast/
├── pinball-buddies-pincast-tv.apk  # Signed production Native Jetpack Compose Kiosk APK (~4.8 MB)
├── tv_banner.png                   # 1080p display banner artwork
├── README.md                       # Overview, hardware matrix, and quick start
├── HUMAN_INSTALL_GUIDE.md          # Complete operator guide (1-Click Wi-Fi setup, OTA, controls)
├── AI_AGENT_INSTALL_GUIDE.md       # Deterministic CLI / ADB automation playbook
├── SECURITY.md                     # APK verification, cloud OTA security model & hardening
├── CONTRIBUTING.md                 # Guidelines for reporting issues & pull requests
├── CODE_OF_CONDUCT.md              # Contributor Covenant community standards
├── ACCESSIBILITY.md                # 10-foot arcade readability, D-Pad & motion safety statement
├── manifest.json                   # Release metadata, version info & SHA-256 integrity hash
└── scripts/
    ├── setup-firestick.sh          # macOS/Linux automated APK installer (SHA-256 + OTA bind)
    ├── setup-firestick.bat         # Windows automated APK installer (SHA-256 + OTA bind)
    └── kiosk-power-settings.sh     # 24/7 ADB display sleep, auto-boot & OTA permission tuner
```

---

## Community, Standards & Support

- **Website**: [https://pinballbuddies.com](https://pinballbuddies.com)
- **Support**: [support@pinballbuddies.com](mailto:support@pinballbuddies.com)
- **Contributing**: [`CONTRIBUTING.md`](./CONTRIBUTING.md)
- **Code of Conduct**: [`CODE_OF_CONDUCT.md`](./CODE_OF_CONDUCT.md)
- **Security Policy**: [`SECURITY.md`](./SECURITY.md)
- **Accessibility Statement**: [`ACCESSIBILITY.md`](./ACCESSIBILITY.md)
- **License**: [`MIT License`](./LICENSE)
