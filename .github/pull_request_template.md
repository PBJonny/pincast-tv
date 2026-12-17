## Summary

<!-- Briefly describe what this pull request changes and why. -->

## Type of Change

- [ ] **Installer / Kiosk Script Improvement** (`scripts/*.sh` or `scripts/*.bat`)
- [ ] **Installation & Kiosk Documentation** (`HUMAN_INSTALL_GUIDE.md`, `README.md`)
- [ ] **Automation Playbook Update** (`AI_AGENT_INSTALL_GUIDE.md`)
- [ ] **Security / Community Standard Update** (`SECURITY.md`, `CONTRIBUTING.md`, `.github/`)

## Environment Tested On

<!-- List any Android TV / Google TV / Fire TV devices or host OS environments you verified this change on. -->
- **Host OS**: (e.g., macOS 15, Windows 11, Ubuntu 24.04, N/A for docs)
- **Target TV Device**: (e.g., Walmart Onn Full HD / 4K Google TV, Fire TV Stick 4K Max 2nd Gen Fire OS 8, Fire TV Stick Fire OS 7, N/A)

## Verification Checklist

- [ ] `shellcheck scripts/*.sh` passes with zero warnings
- [ ] `jq empty manifest.json` passes
- [ ] Line endings match `.gitattributes` (`LF` for `.sh`/`.md`/`.json`/`.yml`, `CRLF` for `.bat`)
- [ ] APK SHA-256 checksum & signing certificate verification (`d7da0d56...`) remain intact
- [ ] No hardcoded IP addresses, credentials, or tokens introduced
