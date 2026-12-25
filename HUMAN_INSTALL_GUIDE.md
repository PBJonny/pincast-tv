# Pinball Buddies PinCast TV: Complete Installation & Operator Guide

> **Native Jetpack Compose Android TV Kiosk (`com.pinballbuddies.app.tv.kiosk`)** — Built specifically for commercial arcade and home game room TV displays with ~4.8 MB footprint, ~115 MB RAM usage, Room SQLite offline caching, power-on auto-boot (`BootReceiver`), live Venue Connect heartbeats, and **zero-touch remote cloud OTA updates**.
> **One-Time Setup**: Install once over Wi-Fi with the 1-Click Installer, turn ADB back **OFF** for security, and receive all future PinCast TV updates silently over the cloud without ever hooking up a laptop again.

---

## Hardware Compatibility Check

- **Recommended (Best Value & Long-Term Choice):** **Google TV / Android TV** devices — specifically the **$15–$20 Walmart Onn Full HD**, **Walmart Onn 4K Google TV**, **Onn 4K Pro**, or **Google TV Streamer**.
  - *Verified on Walmart Onn Full HD (Android 14, 1.5 GB RAM): ~115 MB RAM, 0.3% frame jank, ~49s cold power-on to live carousel, and ~14s zero-touch silent cloud OTA self-update with ADB turned OFF.*
- **Supported Fire TV Models (Fire OS 7 / 8 only):** **Fire TV Stick 4K Max (2nd Gen, Fire OS 8)**, **Fire TV Stick (Fire OS 7)**, **Fire TV Cube (3rd Gen)**, and older Android-based Fire TV Sticks.
  - *Verified 24/7 across multi-screen commercial venue displays running Fire OS 7 and Fire OS 8.*
- **NOT Supported (Amazon Vega OS):** Newer **Fire TV Stick 4K Select**, **Fire TV Stick HD**, and **3rd Gen Fire TV Stick 4K** models run Amazon's Linux-based **Vega OS**, which does not support Android APKs, ADB debugging, power-on auto-launch, or 24/7 keep-awake mode. If your Fire TV's Developer Options asks for a **6-digit code** instead of showing an **ADB Debugging** toggle, it runs Vega OS and cannot run PinCast TV.

---

## 💻 Option A (Recommended): Automated 1-Click Wi-Fi Sideload (Mac, Windows, or Linux)

This is the standard installation method for all venues and home arcades. Running the 1-Click Installer over Wi-Fi automatically:
1. Verifies the APK's **SHA-256 checksum** against `manifest.json` (and verifies the official Pinball Buddies signing certificate when `apksigner` is available).
2. Removes older legacy PinCast builds (`com.pinballbuddies.venuedisplay` and `com.pinballbuddies.display`) so they never conflict on boot.
3. Installs the signed Native Jetpack Compose Kiosk APK (`pinball-buddies-pincast-tv.apk`, ~4.8 MB) and locks **self-update ownership** (`-i com.pinballbuddies.app.tv.kiosk`, including an automatic second pass on fresh Android 12–14 devices such as the Walmart Onn stick so future cloud updates install silently with zero prompts).
4. Grants **Power-On Auto-Boot** (`SYSTEM_ALERT_WINDOW`), **Silent Cloud OTA** (`REQUEST_INSTALL_PACKAGES`), and **24/7 Keep-Awake** settings (permanent screen timeout, stay awake on AC/USB power, Doze battery exemption, and disabled screensavers).
5. Launches PinCast TV directly onto your screen in 1080p/4K landscape and disconnects ADB cleanly.

### What You Need
- A supported **Google TV / Android TV** device (e.g. Walmart Onn Full HD / Onn 4K) or **Fire OS 7/8 Fire TV Stick** plugged into your TV.
- A computer (**Mac, Windows, or Linux**) on the same Wi-Fi/LAN network as your TV, with `adb` (Android Platform Tools) installed:
  - **macOS:** `brew install android-platform-tools`
  - **Ubuntu / Debian:** `sudo apt-get install -y adb`
  - **Windows:** Download [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools) and add the folder to your `PATH`.
- Your smartphone (iOS, Android, or Web) to pair the display.

---

### Step 1: Enable ADB / USB Debugging on Your TV Device (Takes 15 Seconds)

**On Walmart Onn / Google TV / Android TV:**
1. Open **Settings (⚙️)** > **System** > **About**.
2. Scroll to **Android TV OS build** and press the remote center button **7 times** until it says *"You are now a developer."*
3. Go back to **Settings** > **System** > **Developer options** and turn **USB debugging** to **ON**.
   - *(On Walmart Onn Google TV sticks/boxes, turning on USB debugging enables network ADB on port `5555`. If your Android TV device uses a separate **Wireless debugging** menu with a custom port, note `IP:PORT` and pass it to the installer in Step 3.)*

**On Amazon Fire TV (Fire OS 7 / 8 Only):**
1. Open **Settings (⚙️)** > **My Fire TV** > **Developer Options**.
   - *(If Developer Options is hidden: go to **Settings > My Fire TV > About**, highlight your device name, and press the center button **7 times** until it says *"You are now a developer."*)*
2. Set **ADB Debugging** to **ON**.
   - *(If you see **Developer Mode** with a **6-digit code** instead of **ADB Debugging**, your Fire Stick runs **Vega OS** and is not compatible.)*
3. *(Recommended for multi-profile Amazon accounts)*: Go to **Settings > Account & Profile Settings > Profiles** and enable **Automatic Profile Selection** (or keep a single profile) so Fire TV never stalls on a *"Who's Watching?"* screen after a morning power-on.

---

### Step 2: Find Your TV Device's IP Address

- **Walmart Onn / Google TV / Android TV:** **Settings** > **Network & Internet** > select your active Wi-Fi or Ethernet network.
- **Amazon Fire TV (Fire OS 7 / 8):** **Settings** > **My Fire TV** > **About** > **Network**.
- Note the **IP Address** (for example, `192.168.1.150`).

---

### Step 3: Download & Run the 1-Click Installer

Open your terminal (or Command Prompt / PowerShell), download the latest release package (`v2.0.1`, shipping Native Kiosk `v1.2.5` Build `10`), and run the installer with your TV device's IP address:

```bash
# On macOS or Linux:
curl -L -o pincast.zip https://github.com/PBJonny/pincast-tv/releases/latest/download/pinball-buddies-pincast-v2.0.1.zip
unzip pincast.zip
cd pincast
./scripts/setup-firestick.sh 192.168.1.150
```

```powershell
# On Windows (Command Prompt / PowerShell):
curl.exe -L -o pincast.zip https://github.com/PBJonny/pincast-tv/releases/latest/download/pinball-buddies-pincast-v2.0.1.zip
tar -xf pincast.zip
cd pincast
.\scripts\setup-firestick.bat 192.168.1.150
```

*(Tip: If you omit the IP address, the script prompts you to enter it. If your device uses a custom ADB port, pass `192.168.1.150:PORT`.)*

---

### Step 4: Authorize on Your TV Screen

1. Look at your TV screen. You will see a dialog: **"Allow USB debugging?"** (or **"Allow ADB debugging?"**).
2. Check **"Always allow from this computer"** and select **OK**.
3. The installer finishes automatically in ~10 seconds:
   - `[+] APK checksum verified (...)`
   - `[+] Connected to device successfully.`
   - `[*] Installing Pinball Buddies PinCast TV Kiosk (Native Compose)...`
   - `[*] Binding silent cloud update ownership (com.pinballbuddies.app.tv.kiosk)...` *(on first-time Android 12–14 installs)*
   - `[*] Applying 24/7 arcade kiosk power & auto-boot settings...`
   - `[✓] Pinball Buddies PinCast TV is now running!`

---

### Step 5: Pair Your TV with Your Smartphone (1-Tap QR Pairing)

1. **Pinball Buddies PinCast TV** launches in full 1080p/4K landscape showing the **Android TV Display Edition** pairing screen with a large **QR Code** and an **8-character Display Code** (e.g. `PB-XXXX`).
2. Scan the QR code with your smartphone camera, or open **Pinball Buddies** (iOS, Android, or Web at `pinballbuddies.com/tv-pair`) and go to **Profile → TV Display → Connect Code** (or **Venue Connect → Displays**).
3. Choose your **Venue** (or **Home Turf** private arcade), name the screen (e.g. `Main 1`, `Back Room`), and tap **Approve & Connect TV**.
4. **Your TV instantly switches to your live arcade leaderboard carousel!** 🚀
5. 🔒 **Turn ADB / USB Debugging Back OFF**: Once paired, disable debugging so nobody else on your venue Wi-Fi can reach port `5555`:
   - **Google TV / Android TV:** **Settings > System > Developer options > USB debugging > OFF**
   - **Fire TV (Fire OS 7/8):** **Settings > My Fire TV > Developer Options > ADB Debugging > OFF**
   - **Remote cloud OTA updates continue running silently with ADB turned OFF!**

---

## 📱 Option B: Direct APK Sideload (No Computer / Downloader App)

If you do not have a computer handy, you can install the signed APK directly using the **Downloader** app (URL: `https://pinballbuddies.com/pincast.apk` or from [GitHub Releases](https://github.com/PBJonny/pincast-tv/releases/latest)).

> **Important Trade-Off:** Manual APK installs without the 1-Click ADB script do **not** receive Android's silent update-ownership lock, `SYSTEM_ALERT_WINDOW` auto-boot grant, or 24/7 sleep-prevention settings automatically. When a cloud update arrives, the app will download and SHA-256 verify it automatically, then show **"Install Ready Update"** inside Venue Controls for a 1-click confirmation on your TV remote. You can upgrade any manual install to full hands-off kiosk mode at any time by running `./scripts/setup-firestick.sh <TV_IP>` once.

---

## 🔄 Remote Cloud OTA Updates (Zero-Touch Maintenance)

Once installed via the 1-Click Installer, your TV stays up to date automatically forever — no ADB, no laptop, and no Google Play required:

1. **Real-Time Release Listener:** The kiosk monitors Pinball Buddies cloud releases (`app_config/releases` → `androidTvKiosk`) in the background.
2. **Verified Download:** When a newer release publishes, the TV downloads the APK over HTTPS strictly from trusted Pinball Buddies origins and validates the exact **64-character SHA-256 checksum** plus the **official Pinball Buddies release signing certificate** before touching Android's package installer.
3. **Silent Install & Instant Relaunch:** Because the 1-Click Installer locked update ownership (`-i com.pinballbuddies.app.tv.kiosk`) and granted `REQUEST_INSTALL_PACKAGES`, Android commits the update silently (`USER_ACTION_NOT_REQUIRED`) and `BootReceiver` immediately relaunches the app straight back into your paired venue carousel via `MY_PACKAGE_REPLACED` (~14 seconds measured on Walmart Onn Full HD).
4. **Separate from Google Play:** Because the kiosk uses `com.pinballbuddies.app.tv.kiosk` (separate from Google Play's `com.pinballbuddies.app.tv`), Google Play auto-updates can never replace your commercial kiosk build with a non-kiosk store build.

### How to Check OTA & Auto-Boot Status on Your TV
1. Press **OK / Center**, **Up**, **Menu**, **Back**, or **Play/Pause** on your TV remote.
2. Enter your **6-digit Venue PIN** (configured in Venue Connect).
3. Scroll down to **KIOSK POWER-ON AUTO-BOOT** and confirm:
   - Green badge: **`BOOT PERMISSION READY`**
   - Build line: **`Kiosk Build: v1.2.5 (b10) • Silent OTA Ready`**
   - Both toggles ON: **`Auto-Launch on Boot: ON`** and **`Cloud Auto-Update: ON`**
4. You can also select **`Check for Update`** anytime to trigger an immediate manual check.

*(If you see `NEEDS ADB BOOT GRANT` or `Needs ADB Install Grant`, re-run `./scripts/setup-firestick.sh <TV_IP>` once to grant those permissions automatically.)*

---

## 🔁 Upgrading Older PinCast Fire Sticks / Legacy Builds

If your venue already runs our older `v1.0.0` Flutter Kiosk (`com.pinballbuddies.venuedisplay`) or early display APK (`com.pinballbuddies.display`):
1. Enable **ADB Debugging** on the TV and run `./scripts/setup-firestick.sh <TV_IP>` (or `setup-firestick.bat`).
2. The installer automatically uninstalls both legacy packages, installs the new ~4.8 MB native kiosk (`com.pinballbuddies.app.tv.kiosk`), locks silent cloud update ownership, and launches the QR pairing screen.
3. Pair the screen once from your phone (you can select your existing screen name in Venue Connect — custom display names like `Main 1` and `Back Room` are preserved automatically!).
4. Turn **ADB Debugging OFF**. All future updates arrive automatically via cloud OTA.

---

## ⚡ Power-On & Cold Boot Behavior (45–60 Seconds)

> **Don't touch the remote — it's not broken!**
> When your opening staff switches on the TV or arcade master power strip in the morning, the streaming stick performs a cold boot:

1. **OS Cold Boot (~25–35s):** Google TV / Android TV or Fire OS boots core system services and shows the TV home screen briefly.
2. **Wi-Fi Association (~10–15s):** The stick reconnects to your venue Wi-Fi router and obtains an IP address.
3. **Hands-Off Auto-Launch (~45–60s total):** `BootReceiver` automatically launches Pinball Buddies PinCast TV in fullscreen landscape (and re-asserts foreground focus a few seconds later so Google TV's launcher cannot steal focus). Measured cold reboot time on Walmart Onn Full HD: **~49 seconds** straight into the live carousel!
4. **Offline-Safe Startup:** Even if venue Wi-Fi takes longer than usual to reconnect after a power outage, PinCast TV immediately shows your cached Room SQLite leaderboards and automatically refreshes live scores as soon as the network returns.

💡 **Staff Opening Procedure:** Simply flip on the arcade master power strip and walk away — no remote buttons needed.

---

## 🎮 TV Remote & Venue Operator Controls

- **D-Pad Left / Right:** Step immediately to the previous or next slide.
- **OK / Center, Up, Menu, Back, or Play/Pause:** Open PIN-protected **Venue Controls** (enter your **6-digit Venue PIN**).
- Inside **Venue Controls** on the TV, you can:
  - Switch active **Display Profiles / Playlists** (`Standard Loop`, `Tournament Focused`, `Floor Kiosk`, or your custom playlists)
  - Adjust **Display Readability Zoom** (`80%` to `130%`, saved locally per TV)
  - Toggle **Sound Chimes**, **Live Score Popups**, **Score Chase Alerts**, and **Alert Duration**
  - Trigger **Refresh Displays** or **Unpair This TV**
  - Control **Auto-Launch on Boot**, **Cloud Auto-Update**, and **Check for Update**
- **Venue Connect Web & Mobile Dashboard:** Monitor live online heartbeats (sent every 15 seconds), customize slides/playlists, spotlight a tournament or single machine, rename screens, and remotely refresh all TVs from your phone or browser.

---

## 🛠️ Frequently Asked Questions (FAQ)

### Why do I see the Google TV or Fire TV home screen for 45–60 seconds after powering on?
That is normal cold-boot behavior. Android TV / Fire OS needs time to boot and connect to Wi-Fi before broadcasting `BOOT_COMPLETED` to launch PinCast TV. Just give it a minute — do not press buttons on the remote!

### Why does my Fire TV say "Connection refused" when running the installer?
Check **Settings > My Fire TV > Developer Options** on the TV. If it shows **Developer Mode** with a **6-digit code** instead of an **ADB Debugging** toggle, the stick runs **Amazon Vega OS** (e.g. Fire TV Stick 4K Select, HD, or 3rd Gen 4K), which does not support Android APKs or ADB. Switch to a **Walmart Onn Full HD / 4K Google TV** ($15–$20) or a **Fire OS 7/8** Fire TV Stick.

### Do remote cloud updates still work after I turn ADB / USB Debugging OFF?
**Yes!** ADB is only needed once during initial installation to lock update ownership and grant system permissions. Once setup finishes, turning ADB / USB Debugging OFF keeps your venue network locked down while remote cloud OTA updates continue working silently over HTTPS.

### Why use the Native Jetpack Compose Kiosk instead of a TV web browser or WebView app?
TV web browsers and WebView wrappers use 350–415 MB of RAM (causing heavy frame drops on 1.5 GB sticks), cannot stay awake 24/7, and cannot auto-launch on power-on. Our native Jetpack Compose kiosk (`com.pinballbuddies.app.tv.kiosk`) is only ~4.8 MB, uses ~115 MB RAM with 0.3% jank, caches venue snapshots offline in Room SQLite, keeps the screen awake 24/7 (`FLAG_KEEP_SCREEN_ON`), auto-boots on power-on, and updates itself silently over the cloud.

### Does this protect OLED and commercial TVs from sleep and burn-in?
Yes! The installer disables sleep timers (`screen_off_timeout 2147483647`), keeps the stick awake on AC/USB power (`stay_on_while_plugged_in 7`), disables ambient screensavers, exempts the app from Doze battery optimization, and the native app enforces `FLAG_KEEP_SCREEN_ON` plus subtle 120-second `±3px` OLED micro-pixel drift.
