# Personal desktop apps

Initial versions and SHA-256 values come from the GitHub release API, checked 2026-12-14. RustCord and RustyFiles also match their upstream Scoop manifests. Initial files were not independently downloaded, signatures were not verified, and archive layout and Windows installation were not tested. JSON syntax and manual/automatic update field policy were checked locally. Flectar is an unsigned beta. RustCord and ZapFast are unofficial clients.

| Package | Version | Policy |
|---|---|---|
| spotifast | 0.18.0 | Excavator auto manifest |
| rustyfiles | 1.2.2 | Excavator auto manifest |
| flectar | 0.1.0-beta.1 | manual |
| zapfast | 0.22.1 | manual |
| rustcord | 0.4.48 | manual |

The existing Excavator runs every four hours. The manual manifests omit checkver/autoupdate. To review releases run `./scripts/review-update.ps1` in a separate clone. To propose an update, explicitly select `-App zapfast -Version VERSION -Apply` (replace VERSION with real version). The script checks downloaded SHA-256 against API metadata, writes local files only, and never commits or pushes. Inspect diff, release notes, signatures and archive structure before committing. A new packaging layout needs manual adaptation. A hash is not an audit or proof of trust.

Disable Spotifast's Update automatically and ZapFast's Check for updates / Download updates automatically within their settings; do not use their in-app updates. RustCord follows upstream Scoop extraction, which disables self-updates according to upstream. Flectar provides notices; do not install updates from them. RustyFiles uses upstream portable packaging; avoid enabling shell replacement or admin helper just for installation. In-app settings are not enforced by these manifests. Spotifast persists spotifast-data, RustyFiles persists data. Backup account data before migration; existing installations are not adopted automatically. Test profile persistence, shortcut layout, installation and uninstall on a disposable Windows user/VM. RustCord and RustyFiles only offer x64 in this bucket following upstream manifests.

Test `scoop download desktop-apps/spotifast` (and each other name) before installing. Never bypass hash failures. Existing template CI should validate manifests after pushing. See the GitHub Actions tab for results.
