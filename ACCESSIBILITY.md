# Accessibility Statement

**Pinball Buddies PinCast TV Kiosk** (`com.pinballbuddies.app.tv.kiosk`) is committed to making live pinball leaderboards, high score chases, upcoming venue events, tournament brackets, and venue announcements accessible and legible for players, spectators, and venue operators in real-world arcade and bar environments.

---

## Accessibility Features & Design Standards

### 1. 10-Foot Arcade & Low-Light Readability
- **High-Contrast Palette**: Designed specifically for dimly lit arcades, neon environments, and bright bar televisions using high-contrast foreground typography (`#FFFFFF` and `#E2E8F0`) against deep slate backgrounds.
- **Distance-Calibrated Typography & Per-TV Readability Zoom**: Machine titles, Grand Champion callouts, player rankings, and scores are sized for **10 to 15 feet (3–4.5 meters)** viewing distances, and operators can fine-tune **Hardware Readability Zoom (`80%` to `130%`)** directly per TV inside Venue Controls.
- **Clear Rank Differentiation**: Podium positions (`1st`, `2nd`, `3rd`) pair color coding with distinct numeric badges and crown iconography so rankings never rely on color perception alone.

### 2. Full 5-Way D-Pad Remote Navigation (Android TV, Google TV & Fire TV)
- **Zero Pointer / Mouse Requirement**: Every operator control in the Native Jetpack Compose TV Kiosk application is 100% operable using a standard 5-way directional TV remote:
  - **D-Pad Left / Right**: Steps directly to the previous or next carousel slide.
  - **OK / Center, Up, Menu, Back, or Play/Pause**: Opens PIN-protected **Venue Controls** (`6-digit Venue PIN`).
  - **High-Contrast Focus Rings**: Every focusable button, profile card, and PIN-pad key renders clear illuminated focus borders and visual state cues.
- **Flexible Pairing**: Initial venue pairing supports both scanning the on-screen QR code with a smartphone camera and manually entering the **8-character Display Code** (e.g. `PB-XXXX`) in the Pinball Buddies iOS, Android, or Web app.

### 3. Photosensitivity & Motion Safety
- **No Strobe or Rapid Flashing**: Transitions between machine leaderboard slides, recent score feeds, upcoming events, and tournament brackets use smooth, hardware-accelerated crossfades. The application strictly avoids rapid flashing or high-frequency strobing effects.
- **Subtle OLED Burn-In Protection**: Micro-pixel drift (`±3px` every 120 seconds) is visually imperceptible and introduces zero distracting screen movement.

### 4. Offline Resilience & Automatic Recovery
- **Offline-First Room SQLite Cache**: Temporary venue Wi-Fi outages never blank the display — cached leaderboards remain legible while the app automatically reconnects and refreshes live scores when connectivity returns.

---

## Known Limitations

- **Ambient Display Audio**: PinCast TV is designed as a visual ambient signage display for noisy arcade venues and does not provide continuous spoken audio narration of cycling leaderboard scores, as TV speakers in arcades are typically muted (optional brief high-score chimes can be toggled ON/OFF in Venue Controls). Players seeking full screen-reader support (VoiceOver on iOS or TalkBack on Android) can browse live venue leaderboards directly in the Pinball Buddies mobile app or web app at [pinballbuddies.com](https://pinballbuddies.com).

---

## Reporting Accessibility Barriers

If you encounter an accessibility barrier on PinCast TV or have suggestions for improving readability, contrast, or remote navigation in your venue:

- **Email**: **[support@pinballbuddies.com](mailto:support@pinballbuddies.com)**
- **GitHub Issues**: [Open an issue on GitHub](https://github.com/PBJonny/pincast-tv/issues/new/choose)

We review all accessibility feedback promptly and prioritize improvements in upcoming releases.
