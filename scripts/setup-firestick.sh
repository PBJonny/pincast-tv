#!/usr/bin/env bash
# ==============================================================================
# Pinball Buddies Pincast TV — Automated Arcade Kiosk Installer
# ==============================================================================
# Installs the native Pinball Buddies PinCast TV Kiosk app (Jetpack Compose)
# directly onto Android TV / Google TV boxes (e.g. Onn HD/4K, Google TV Streamer)
# and Fire OS 7/8 Fire TV Sticks (e.g. Fire TV Stick 4K Max 2nd Gen) via ADB.
#
# NOT compatible with Amazon Vega OS Fire TV devices (Fire TV Stick 4K Select,
# Fire TV Stick HD, 3rd Gen 4K) — Vega OS does not support Android APKs, ADB,
# power-on auto-launch, or 24/7 wake locks.
#
# Before installing, the script verifies:
#   1. The APK SHA-256 matches the value published in manifest.json.
#   2. (If `apksigner` is available) the APK is signed by the official
#      Pinball Buddies release certificate.
#
# Usage:
#   ./setup-firestick.sh [DEVICE_IP[:PORT]]
#
# Examples:
#   ./setup-firestick.sh 192.168.1.150
#   ./setup-firestick.sh 192.168.1.150:5555
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APK_PATH="$PACKAGE_DIR/pinball-buddies-pincast-tv.apk"
MANIFEST_PATH="$PACKAGE_DIR/manifest.json"
PACKAGE_NAME="com.pinballbuddies.app.tv.kiosk"
ACTIVITY_NAME="com.pinballbuddies.app.tv.MainActivity"
# SHA-256 of the official Pinball Buddies release signing certificate.
EXPECTED_CERT_SHA256="d7da0d5619c8969bc7ae92e9044e3b8a045fde44ac93e47cc81ce06d7515d79f"
AUTH_TIMEOUT_SECONDS=60

die() {
  echo "[-] ERROR: $*" >&2
  exit 1
}

echo "=========================================================="
echo "  Pinball Buddies Pincast TV — Commercial Kiosk Setup     "
echo "=========================================================="

# 1. Verify APK exists
[ -f "$APK_PATH" ] || die "pinball-buddies-pincast-tv.apk not found at: $APK_PATH"

# 2. Verify APK integrity against manifest.json
if [ -f "$MANIFEST_PATH" ]; then
  EXPECTED_SHA256="$(sed -n 's/.*"apkSha256"[[:space:]]*:[[:space:]]*"\([0-9a-fA-F]\{64\}\)".*/\1/p' "$MANIFEST_PATH" | head -n 1)"
  if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL_SHA256="$(sha256sum "$APK_PATH" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    ACTUAL_SHA256="$(shasum -a 256 "$APK_PATH" | awk '{print $1}')"
  else
    ACTUAL_SHA256=""
    echo "[!] WARNING: No sha256sum/shasum found; skipping checksum verification."
  fi

  if [ -n "$ACTUAL_SHA256" ]; then
    [ -n "$EXPECTED_SHA256" ] || die "manifest.json does not contain a valid apkSha256 value."
    if [ "$(echo "$ACTUAL_SHA256" | tr '[:upper:]' '[:lower:]')" != "$(echo "$EXPECTED_SHA256" | tr '[:upper:]' '[:lower:]')" ]; then
      die "APK checksum mismatch! Expected $EXPECTED_SHA256 but got $ACTUAL_SHA256. Re-download the release from the official GitHub repository."
    fi
    echo "[+] APK checksum verified ($ACTUAL_SHA256)."
  fi
else
  echo "[!] WARNING: manifest.json not found; skipping checksum verification."
fi

# 3. Optional: verify the signing certificate
if command -v apksigner >/dev/null 2>&1; then
  if apksigner verify --print-certs "$APK_PATH" 2>/dev/null | grep -qi "SHA-256 digest: $EXPECTED_CERT_SHA256"; then
    echo "[+] APK signature verified (official Pinball Buddies certificate)."
  else
    die "APK is not signed with the official Pinball Buddies certificate. Do not install it."
  fi
fi

# 4. Check for adb
if ! command -v adb >/dev/null 2>&1; then
  echo "[-] 'adb' command not found."
  echo "    Please install Android Platform Tools:"
  echo "      macOS:  brew install android-platform-tools"
  echo "      Ubuntu: sudo apt-get install -y adb"
  echo "      Fedora: sudo dnf install -y android-tools"
  exit 1
fi

# 5. Determine Device IP
DEVICE_IP="${1:-}"
if [ -z "$DEVICE_IP" ]; then
  echo "[?] Enter your Android TV / Google TV or Fire TV (Fire OS) IP address:"
  echo "    - Google TV / Android TV: Settings -> Network & Internet -> Your Network"
  echo "    - Fire TV (Fire OS 7/8):  Settings -> My Fire TV -> About -> Network"
  read -r -p "    Device IP: " DEVICE_IP
fi

[ -n "$DEVICE_IP" ] || die "Device IP cannot be empty."

# Accept "host" or "host:port"; reject anything that is not a plain hostname/IP.
if [[ ! "$DEVICE_IP" =~ ^[A-Za-z0-9.-]+(:[0-9]{1,5})?$ ]]; then
  die "'$DEVICE_IP' is not a valid IP address or hostname."
fi

if [[ "$DEVICE_IP" == *:* ]]; then
  DEVICE_TARGET="$DEVICE_IP"
else
  DEVICE_TARGET="$DEVICE_IP:5555"
fi

device_state() {
  adb devices | awk -v t="$DEVICE_TARGET" '$1 == t {print $2}'
}

echo ""
echo "[*] Connecting to $DEVICE_TARGET..."
CONNECT_OUT="$(adb connect "$DEVICE_TARGET" 2>&1 || true)"
[ -n "$CONNECT_OUT" ] && echo "    $CONNECT_OUT"

STATE="$(device_state)"
if [ -z "$STATE" ] || [ "$STATE" = "offline" ]; then
  echo "[*] Resetting local ADB server and retrying connection to $DEVICE_TARGET..."
  adb kill-server >/dev/null 2>&1 || true
  adb start-server >/dev/null 2>&1 || true
  CONNECT_OUT="$(adb connect "$DEVICE_TARGET" 2>&1 || true)"
  [ -n "$CONNECT_OUT" ] && echo "    $CONNECT_OUT"
  STATE="$(device_state)"
fi

if [ -z "$STATE" ]; then
  echo "[-] ERROR: Failed to connect to $DEVICE_TARGET." >&2
  echo "    Checklist:" >&2
  echo "      1. Ensure this computer and the TV device are on the same Wi-Fi/LAN." >&2
  echo "      2. Enable ADB / USB Debugging on the TV:" >&2
  echo "         - Google TV / Android TV: Settings -> System -> Developer options -> USB debugging" >&2
  echo "         - Fire TV (Fire OS 7/8):  Settings -> My Fire TV -> Developer Options -> ADB Debugging" >&2
  if echo "$CONNECT_OUT" | grep -qi "Connection refused"; then
    echo "" >&2
    echo "    [!] NOTE FOR NEWER AMAZON FIRE TV STICKS (VEGA OS):" >&2
    echo "        If your Fire TV shows a 6-digit Developer Mode code instead of an" >&2
    echo "        'ADB Debugging' toggle (e.g. Fire TV Stick 4K Select, HD, or 3rd Gen 4K)," >&2
    echo "        it runs Amazon Vega OS, which does NOT support Android APKs, ADB," >&2
    echo "        power-on auto-launch, or 24/7 wake locks." >&2
    echo "        Use a Google TV / Android TV box (e.g. Onn 4K Google TV) or a Fire OS 7/8" >&2
    echo "        device (e.g. Fire TV Stick 4K Max 2nd Gen, Fire TV Cube 3rd Gen) instead." >&2
  fi
  exit 1
fi

if [ "$STATE" = "unauthorized" ]; then
  echo "[!] ACTION REQUIRED ON TV:"
  echo "    Select 'Always allow from this computer' -> OK on the TV screen."
  echo "    Waiting up to ${AUTH_TIMEOUT_SECONDS}s for authorization..."
  for _ in $(seq 1 "$AUTH_TIMEOUT_SECONDS"); do
    sleep 1
    STATE="$(device_state)"
    [ "$STATE" = "device" ] && break
  done
fi

[ "$STATE" = "device" ] || die "Device did not authorize this computer (state: ${STATE:-disconnected}). Re-run the script and accept the prompt on the TV."

echo "[+] Connected to device successfully."

# 6. Install / Update the Native PinCast TV Kiosk APK
# Using `-i $PACKAGE_NAME` registers the kiosk app as its own update owner on
# Android 12-14 so verified Firestore OTA updates apply silently without prompts.
# On a brand-new stick, Android ignores `-i $PACKAGE_NAME` until the package exists
# in PackageManager, so we verify and run a quick 1-second ownership pass if needed.
echo "[*] Installing Pinball Buddies PinCast TV Kiosk (Native Compose)..."
adb -s "$DEVICE_TARGET" uninstall com.pinballbuddies.venuedisplay >/dev/null 2>&1 || true
adb -s "$DEVICE_TARGET" uninstall com.pinballbuddies.display >/dev/null 2>&1 || true
adb -s "$DEVICE_TARGET" install -r -d -g -i "$PACKAGE_NAME" "$APK_PATH"
if ! adb -s "$DEVICE_TARGET" shell dumpsys package "$PACKAGE_NAME" 2>/dev/null | grep -q "installerPackageName=$PACKAGE_NAME"; then
  echo "[*] Binding silent cloud update ownership ($PACKAGE_NAME)..."
  adb -s "$DEVICE_TARGET" install -r -d -g -i "$PACKAGE_NAME" "$APK_PATH" >/dev/null
fi
echo "[+] Installation successful!"

# 7. Configure 24/7 Arcade Kiosk Power, Overlay Auto-Boot & Sleep Prevention
echo "[*] Applying 24/7 arcade kiosk power & auto-boot settings..."
"$SCRIPT_DIR/kiosk-power-settings.sh" "$DEVICE_TARGET" || echo "[!] Some power settings could not be applied (non-fatal)."

# 8. Launch the Kiosk App
echo "[*] Launching Pinball Buddies Pincast TV..."
adb -s "$DEVICE_TARGET" shell am start -n "$PACKAGE_NAME/$ACTIVITY_NAME"

# 9. Disconnect this computer from the device
adb disconnect "$DEVICE_TARGET" >/dev/null 2>&1 || true

echo ""
echo "=========================================================="
echo "  [✓] Pinball Buddies PinCast TV is now running!         "
echo "=========================================================="
echo "  1. Look at your TV: the Connect Display QR code and    "
echo "     8-character Display Code are shown on screen.       "
echo "  2. Scan the QR code with your phone camera (or open    "
echo "     the Pinball Buddies app) and select your Venue.     "
echo "  3. The display will immediately load your live arcade  "
echo "     leaderboard carousel in 24/7 kiosk mode!            "
echo "  4. Automatic remote cloud updates are now active —     "
echo "     future releases install silently without ADB.       "
echo "=========================================================="
echo ""
echo "  SECURITY: Turn ADB / USB Debugging back OFF on the TV now:"
echo "  - Google TV / Android TV: Settings -> System -> Developer options -> USB debugging -> OFF"
echo "  - Fire TV (Fire OS 7/8):  Settings -> My Fire TV -> Developer Options -> ADB Debugging -> OFF"
echo "  Remote cloud updates continue working automatically with ADB turned OFF."
echo "=========================================================="
