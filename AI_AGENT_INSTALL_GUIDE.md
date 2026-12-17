# Automated CLI Installation Playbook: Pinball Buddies PinCast TV Kiosk (Native Jetpack Compose)

> **Target Audience**: Automated deployment tools, CLI operators, and shell/ADB runners deploying the commercial Pinball Buddies PinCast TV Kiosk application (`com.pinballbuddies.app.tv.kiosk`).
> **Scope**: Automated installation of `pinball-buddies-pincast-tv.apk` (`com.pinballbuddies.app.tv.kiosk`, Native Jetpack Compose Kiosk) on **Android TV / Google TV** (e.g. Walmart Onn Full HD / Onn 4K, Google TV Streamer) and **Fire OS 7/8** Fire TV hardware (e.g. Fire TV Stick 4K Max 2nd Gen, Fire TV Stick Fire OS 7).
> **Incompatible Hardware**: Do **not** run this playbook on **Amazon Vega OS** Fire TV devices (Fire TV Stick 4K Select, Fire TV Stick HD, 3rd Gen 4K). Vega OS does not run Android APKs, refuses ADB port `5555`, blocks power-on auto-launch, and does not provide indefinite 24/7 wake locks.

---

## Deployment Intent

Deploy the native **Pinball Buddies PinCast TV Kiosk** application (`com.pinballbuddies.app.tv.kiosk`) onto the venue's Android TV / Google TV or Fire OS 7/8 device with day-1 silent cloud OTA ownership, power-on auto-boot, and 24/7 anti-sleep settings.
Do not use consumer web browsers. Install the signed production APK directly.

Follow this deterministic state machine:

```text
[INIT] ──> [VERIFY_APK] ──> [ADB_CONNECT] ──> [CHECK_AUTH] ──> [CLEANUP_LEGACY]
                                                    │                  │
                                            (If Unauthorized)          ▼
                                                    ▼           [INSTALL_APK +
                                           [PROMPT_USER_REMOTE]  OWNERSHIP_PASS]
                                                                       │
[REPORT_TO_USER] <── [VERIFY_PID] <── [LAUNCH_APP] <── [CONFIGURE_KIOSK]
```

---

## Step 1: Pre-flight Verification

Verify `adb` is present on the host:
```bash
which adb
```
If missing:
- macOS: `brew install android-platform-tools`
- Debian/Ubuntu: `sudo apt-get install -y adb`
- Windows: Ensure Android SDK `platform-tools` is in `%PATH%`.

Verify the APK exists, matches `apkSha256` in `manifest.json`, and (if `apksigner` is installed) is signed with the official Pinball Buddies certificate (`d7da0d5619c8969bc7ae92e9044e3b8a045fde44ac93e47cc81ce06d7515d79f`):
```bash
ls -lh pinball-buddies-pincast-tv.apk
shasum -a 256 pinball-buddies-pincast-tv.apk
jq -r '.apkSha256' manifest.json
```

---

## Step 2: Establish ADB Connection

Set target IP (or `IP:PORT` if using Android TV Wireless Debugging on a custom port):
```bash
export DEVICE_TARGET="<TV_DEVICE_IP>:5555"
adb connect "$DEVICE_TARGET"
```

If `adb connect` reports `No route to host` or `offline` due to a stale host ADB daemon socket, restart the local ADB server and reconnect:
```bash
adb kill-server && adb start-server
adb connect "$DEVICE_TARGET"
```

### Response Evaluation Matrix:
| Output Pattern | State | Required Action |
|---|---|---|
| `connected to <IP>:<PORT>` | Connected | Proceed to Step 3 |
| `already connected to <IP>:<PORT>` | Connected | Proceed to Step 3 |
| `device unauthorized` | Blocked | Prompt user to select *"Always allow from this computer" > OK* on TV remote, poll up to 60s |
| `Connection refused` | Network/ADB Off or Vega OS | Prompt user to verify IP & ADB/USB Debugging; if Fire TV displays a 6-digit Developer Mode code instead of an ADB Debugging toggle, abort and advise the device runs unsupported Amazon Vega OS |

---

## Step 3: Remove Legacy Packages & Install PinCast TV Kiosk APK (With Day-1 OTA Ownership)

Remove any retired legacy PinCast display packages (`com.pinballbuddies.venuedisplay` Flutter Kiosk or `com.pinballbuddies.display` v1.0.0) so they never conflict on boot, then install `com.pinballbuddies.app.tv.kiosk` with `-i com.pinballbuddies.app.tv.kiosk`:

```bash
# Clean up legacy PinCast packages if present
adb -s "$DEVICE_TARGET" uninstall com.pinballbuddies.venuedisplay >/dev/null 2>&1 || true
adb -s "$DEVICE_TARGET" uninstall com.pinballbuddies.display >/dev/null 2>&1 || true

# Install signed native kiosk APK and bind silent OTA update ownership
adb -s "$DEVICE_TARGET" install -r -d -g -i com.pinballbuddies.app.tv.kiosk pinball-buddies-pincast-tv.apk

# Android 12-14 fresh-install ownership pass:
# On a brand-new stick, PackageManager ignores `-i <self>` until the package exists.
# Verify installerPackageName and run a 1-second second pass when needed so silent
# Firestore cloud OTA self-updates succeed with USER_ACTION_NOT_REQUIRED on day 1.
if ! adb -s "$DEVICE_TARGET" shell dumpsys package com.pinballbuddies.app.tv.kiosk | grep -q "installerPackageName=com.pinballbuddies.app.tv.kiosk"; then
  adb -s "$DEVICE_TARGET" install -r -d -g -i com.pinballbuddies.app.tv.kiosk pinball-buddies-pincast-tv.apk
fi
```

**Flags**:
- `-r`: Replaces existing package while preserving Keystore-backed pairing credentials and Room SQLite cache.
- `-d`: Allows version code downgrade if reinstalling.
- `-g`: Grants all declared runtime permissions automatically.
- `-i com.pinballbuddies.app.tv.kiosk`: Registers the kiosk app as its own installer / update owner for silent zero-touch cloud OTA self-updates.

### Verification:
```bash
adb -s "$DEVICE_TARGET" shell pm list packages | grep "com.pinballbuddies.app.tv.kiosk"
adb -s "$DEVICE_TARGET" shell dumpsys package com.pinballbuddies.app.tv.kiosk | grep -E "versionCode|versionName|installerPackageName"
```
**Expected**:
- `package:com.pinballbuddies.app.tv.kiosk`
- `installerPackageName=com.pinballbuddies.app.tv.kiosk`

---

## Step 4: Configure 24/7 Arcade Kiosk Power, Auto-Boot & Silent OTA Permissions

Prevent Android TV / Google TV / Fire OS from sleeping during arcade hours, grant power-on overlay launch, and enable silent cloud OTA package commits:
```bash
# 1. Grant SYSTEM_ALERT_WINDOW overlay so BootReceiver auto-launches on Android TV / Fire OS boot
adb -s "$DEVICE_TARGET" shell appops set com.pinballbuddies.app.tv.kiosk SYSTEM_ALERT_WINDOW allow
adb -s "$DEVICE_TARGET" shell pm grant com.pinballbuddies.app.tv.kiosk android.permission.SYSTEM_ALERT_WINDOW || true

# 2. Grant REQUEST_INSTALL_PACKAGES for silent verified cloud OTA self-updates
adb -s "$DEVICE_TARGET" shell appops set com.pinballbuddies.app.tv.kiosk REQUEST_INSTALL_PACKAGES allow

# 3. Grant WAKE_LOCK and exempt from Doze battery optimization
adb -s "$DEVICE_TARGET" shell pm grant com.pinballbuddies.app.tv.kiosk android.permission.WAKE_LOCK || true
adb -s "$DEVICE_TARGET" shell dumpsys deviceidle whitelist +com.pinballbuddies.app.tv.kiosk || true

# 4. Permanent screen timeout (~24 days max int)
adb -s "$DEVICE_TARGET" shell settings put system screen_off_timeout 2147483647

# 5. Stay awake on AC/USB power
adb -s "$DEVICE_TARGET" shell settings put global stay_on_while_plugged_in 7

# 6. Disable ambient screensaver & sleep timeout (Fire OS + Google TV)
adb -s "$DEVICE_TARGET" shell settings put secure sleep_timeout 0
adb -s "$DEVICE_TARGET" shell settings put secure screensaver_enabled 0 || true

# 7. Wake display immediately
adb -s "$DEVICE_TARGET" shell input keyevent KEYCODE_WAKEUP
```

---

## Step 5: Launch Kiosk Activity & Verify Process

Launch the native TV activity:
```bash
adb -s "$DEVICE_TARGET" shell am start -n com.pinballbuddies.app.tv.kiosk/com.pinballbuddies.app.tv.MainActivity
```

Verify process is running:
```bash
adb -s "$DEVICE_TARGET" shell pidof com.pinballbuddies.app.tv.kiosk
```
*(Must return a numeric PID).*

> ⚠️ **Notice (Cold Boot Verification)**: If testing cold-boot behavior with `adb reboot`, allow **45 to 60 seconds** after power-on (`~49s` measured on Walmart Onn Full HD Android 14). Android TV / Fire OS boots system services and reconnects Wi-Fi before broadcasting `BOOT_COMPLETED`, and `BootReceiver` triggers an initial launch (+2s) plus a launcher focus re-assert (+6.5s). Do not mark the test as failed during this window.

---

## Step 6: Pairing & Operator Reporting

On a fresh unpaired device, `MainActivity` launches `TVPairingScreen` natively, calls `createTvPairing`, and displays a large **QR Code** plus an **8-character Display Code** (e.g. `PB-XXXX`) with automatic cold-boot Wi-Fi retry.

Disconnect the ADB session and report to the operator:
```bash
adb disconnect "$DEVICE_TARGET"
```
> *"Pinball Buddies PinCast TV Kiosk is now running on your TV! Scan the on-screen QR code with your phone camera (or enter the 8-character Display Code in Pinball Buddies) to link your venue or Home Turf. Once paired, turn ADB / USB Debugging OFF in Developer Options for venue network security — remote cloud OTA updates will continue working silently without ADB."*

### Optional Automated Screen Verification:
```bash
adb -s "$DEVICE_TARGET" exec-out screencap -p > /tmp/pincast_screen_check.png
```

---

## Remote Diagnostics & Control Matrix

- **Step Carousel Slides (Next / Previous)**:
  ```bash
  adb -s "$DEVICE_TARGET" shell input keyevent KEYCODE_DPAD_RIGHT
  adb -s "$DEVICE_TARGET" shell input keyevent KEYCODE_DPAD_LEFT
  ```
- **Open Venue Controls (6-Digit Venue PIN Screen)**:
  ```bash
  adb -s "$DEVICE_TARGET" shell input keyevent KEYCODE_MENU
  ```
- **Verify Kiosk Permissions & Silent OTA Readiness**:
  ```bash
  adb -s "$DEVICE_TARGET" shell appops get com.pinballbuddies.app.tv.kiosk SYSTEM_ALERT_WINDOW
  adb -s "$DEVICE_TARGET" shell appops get com.pinballbuddies.app.tv.kiosk REQUEST_INSTALL_PACKAGES
  adb -s "$DEVICE_TARGET" shell dumpsys package com.pinballbuddies.app.tv.kiosk | grep -E "versionCode|versionName|installerPackageName"
  ```
- **Inspect Boot, Cloud OTA & Live Heartbeat Logs**:
  ```bash
  adb -s "$DEVICE_TARGET" logcat -d -s PinCastBootReceiver PinCastAutoUpdater PinballTvMain TVCommandListener
  ```
- **Force Restart**:
  ```bash
  adb -s "$DEVICE_TARGET" shell am force-stop com.pinballbuddies.app.tv.kiosk
  adb -s "$DEVICE_TARGET" shell am start -n com.pinballbuddies.app.tv.kiosk/com.pinballbuddies.app.tv.MainActivity
  ```
