# Security Policy

## Supported Versions

Only the latest release of **Pinball Buddies PinCast TV Kiosk** (`pinball-buddies-pincast-tv.apk`, `com.pinballbuddies.app.tv.kiosk`) published on the `main` branch, GitHub Releases, and the Pinball Buddies cloud OTA channel receives security updates.

| Package Release | APK Build | Runtime | Supported |
| :--- | :--- | :--- | :--- |
| `v2.0.x` (Latest) | `v1.2.4`+ (`b9`+) | Native Jetpack Compose Kiosk (`com.pinballbuddies.app.tv.kiosk`) | :white_check_mark: |
| `v1.0.x` | `v1.0.0` | Legacy Flutter WebView Kiosk (`com.pinballbuddies.venuedisplay`) — Retired | :x: |

---

## Verifying APK Authenticity & Integrity

Before sideloading `pinball-buddies-pincast-tv.apk` onto any venue hardware, always verify both the **SHA-256 file checksum** and the **APK signing certificate** (performed automatically by `scripts/setup-firestick.sh` and `scripts/setup-firestick.bat`).

### 1. SHA-256 Checksum
Compare the file hash against `apkSha256` in [`manifest.json`](./manifest.json):
```bash
# macOS / Linux
shasum -a 256 pinball-buddies-pincast-tv.apk

# Windows PowerShell
Get-FileHash -Algorithm SHA256 .\pinball-buddies-pincast-tv.apk
```

### 2. Official Signing Certificate Fingerprint
All official Pinball Buddies PinCast TV Kiosk APKs are signed with APK Signature Scheme v2 using the Pinball Buddies release key:
- **Subject DN**: `CN=Pinball Buddies, OU=Mobile, O=Pinball Buddies, L=San Francisco, ST=California, C=US`
- **Certificate SHA-256 Digest**:
  ```text
  d7da0d5619c8969bc7ae92e9044e3b8a045fde44ac93e47cc81ce06d7515d79f
  ```
Verify manually using Android SDK `apksigner`:
```bash
apksigner verify --print-certs pinball-buddies-pincast-tv.apk
```

---

## Remote Cloud OTA Update Security Model

PinCast TV Kiosk supports automatic remote updates (`KioskAutoUpdater`) without leaving ADB enabled. Every cloud update enforces five independent layers of protection:

1. **Strict HTTPS Origin Allowlist**: APKs may only be downloaded over `https://` from official Pinball Buddies storage or GitHub release origins (`firebasestorage.googleapis.com/v0/b/pinpall.firebasestorage.app/`, `storage.googleapis.com/pinpall.firebasestorage.app/`, `github.com/PBJonny/pincast-tv/releases/`). HTTP and untrusted redirects are rejected immediately.
2. **Mandatory 64-Character SHA-256 Checksum Verification**: Every downloaded APK is hashed incrementally while streaming to disk and must match the exact 64-hex `apkSha256` published in `pbdb/app_config/releases` before Android's `PackageInstaller` is ever invoked.
3. **Android Platform Signature Enforcement**: Android OS refuses any in-place upgrade of `com.pinballbuddies.app.tv.kiosk` whose signing certificate does not match the official Pinball Buddies release key (`d7da0d56...`).
4. **Distinct Kiosk Package ID**: Using `com.pinballbuddies.app.tv.kiosk` (separate from Google Play's `com.pinballbuddies.app.tv`) ensures external app stores cannot silently swap out the kiosk binary.
5. **Failure Backoff & Operator Override**: Failed updates stop retrying automatically after 3 attempts per version, and venue operators can pause or manually trigger updates anytime inside PIN-protected **Venue Controls** (`6-digit Venue PIN`).

---

## Venue Hardware Hardening Best Practices

1. **Disable ADB / USB Debugging After Installation**: Once `setup-firestick.sh` / `setup-firestick.bat` completes, turn debugging back **OFF**:
   - **Google TV / Android TV (e.g. Walmart Onn):** `Settings > System > Developer options > USB debugging > OFF`
   - **Fire TV (Fire OS 7/8):** `Settings > My Fire TV > Developer Options > ADB Debugging > OFF`
   Leaving network ADB (`:5555`) enabled on shared arcade Wi-Fi lets other devices on the same LAN connect to the TV. **Remote cloud OTA updates continue working automatically with ADB turned OFF.**
2. **Use Isolated / IoT VLANs**: Connect arcade display hardware to an isolated LAN/VLAN rather than an open public guest network.
3. **Protect Your 6-Digit Venue PIN**: Keep your Venue Connect 6-digit management PIN restricted to arcade staff so guests cannot unpair displays or change kiosk toggles.

---

## Reporting a Vulnerability

Please **do not** open public GitHub issues for security vulnerabilities.

You can report a vulnerability privately using either of the following channels:
1. **GitHub Private Vulnerability Reporting**: [Submit a private security advisory](https://github.com/PBJonny/pincast-tv/security/advisories/new) directly on GitHub.
2. **Email**: Send reports directly to **[support@pinballbuddies.com](mailto:support@pinballbuddies.com)** with:
   - A description of the issue and affected component (installer scripts, APK, cloud OTA updater, or pairing handshake).
   - Steps to reproduce or proof-of-concept details.

We acknowledge security reports within **48 hours** and aim to ship validated fixes within **7 days**.
