# Docs: install.sh and uninstall.sh first, packages as the alternative

PR #195 · Claude · 2026-12-15

## What changed
- `README.md`:
  - **Install** now opens with clone, then `sudo bash install.sh`, `--driver-only` and `--manager-only`. The release packages follow under *Or with the release packages*.
  - Fingerprint login and the `FPRINT_PAM=0` table have their own heading (*Fingerprint login*), as they apply to both, with install.sh first in the table.
  - **Uninstall** opens with `uninstall.sh` and its two options; the package-manager commands follow.
  - The note at the top and **Updating** mention the options.
- `docs/driver-only.md`: new *Installing only the driver* at the top: `install.sh --driver-only`, `uninstall.sh --driver-only`, adding the Manager later, then the packages.
- `docs/install-options.md`, *Other distros: install.sh*: a line on `--driver-only` and `--manager-only` for both scripts.

## Why
- David: the docs focused on the packages, but install.sh is the main way, the packages a convenience. Prompted by Andy's repo adding an Arch-only fingerprint fix (Andycodeman PR #186), which users of a driver-only setup might compare.

## Tested
- Read the rendered Markdown sections. The options match `install.sh` and `uninstall.sh` (their header comments and option parsing). Docs only.

## For the next person
- `docs/uninstall.md` and the rest of `docs/install-options.md` still lead with the packages. Bring them in line if David wants.
