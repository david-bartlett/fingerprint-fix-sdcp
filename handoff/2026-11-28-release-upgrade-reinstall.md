# Reinstall after a release upgrade

PR #<n> · Claude · 2026-11-28

## What changed
- `update_check.py --release-check`: when the installed `.deb`s were built for another release than the one in `/etc/os-release` (after Mint 22 → 27, Ubuntu 24.04 → 26.04), a notification with **Reinstall now** / **See the release**, once per login session, so again at every login until fixed. Three texts: driver removed by the upgrade, old driver kept, Manager only.
- **Reinstall now** → `--reinstall-now` → `--reinstall VERSION`: `install()` with this system's release, the same version, the driver too when apt removed it.
- `notify-update.sh`: `NOTIFY_KIND=reinstall` (button labels, whole message, no close-on-VERSION watch).
- Run from the login check (`user-check.sh.in`) and, for the driver alone, from `notify_once()` (the hourly check's first run).

## Why
- David's Mint 22.3 → 27 upgrade (28 Nov): apt's history shows `Remove: fingerprint-fix-sdcp 2.15.1-1~ubuntu24.04` with `libgusb2` (renamed `libgusb2a` in 26.04); the Manager (`_all.deb`, no library dependencies) stayed, and nothing said why the reader stopped. He reinstalled the `~ubuntu26.04` packages by hand.

## Tested
- Stand-in test (outside the repo): the three texts, nothing on Mint 22.3 / Mint 27 with 26.04 packages / Fedora / an `install.sh` copy, Reinstall picks both `~ubuntu26.04` packages; `notify-update.sh` with a fake `notify-send`: reinstall labels and full message, the normal update notification unchanged.
- Not tested: a real notification and a real reinstall on Mint 27 (David's steps in the PR).

## For the next person
- A release upgrade's DKMS problem (same-name kernel) is fixed in galaxybook-fan and fnkeys-fix-book5, not here: this fix has no kernel module.
- `UBUNTU_BASES` in `update_check.py` needs the next Ubuntu LTS codename when it's supported, or the check stays quiet on it.
