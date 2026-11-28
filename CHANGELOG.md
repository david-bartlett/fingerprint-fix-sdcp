# Changelog

<!-- Release pages (.github/release-notes.sh): lines that start with a bold
     headline, "- **Two packages:** …", are listed under What's new; the whole
     section is under "Full changelog" (collapsed).
     Bold lines: short, so What's new stays brief.
     Plain lines: the full detail, shown only in Full changelog.
     Every release, even a small one: at least one bold line. -->

## Unreleased

## 2.15.4 — 2026-11-28

- **Switching desktops:** the login checks and update notifications start for each login, even when the session before hasn't finished closing
- On desktops that don't start systemd's graphical session themselves (Cinnamon, MATE, Xfce), a small helper starts it at login. If the previous session was still closing (a MATE session stayed "closing" on Mint 27), the helper found it already started and did nothing, so this fix's user services kept running for the old session or didn't start. The helper now starts the graphical session again when it was started before this login, and passes the new session's details to it every time. GNOME and KDE Plasma manage their own and are left alone. The same helper is shared with fnkeys-fix-book5, galaxybook-fan and galaxybook-intel-camera, which get the same change

## 2.15.3 — 2026-11-28

- **Notification buttons on Mint 27 and Cinnamon:** the update and reinstall notifications have their buttons again
- On Ubuntu 26.04 and Mint 27, AppArmor stops `notify-send` asking the desktop whether it shows buttons, so `notify-send` left them out: no **Update now**, **What's new**, **Reinstall now** or **Open Fingerprint Manager**. GNOME already got its buttons another way (`notify-dbus.py`, straight over D-Bus); now every desktop but Budgie does, with `notify-send` as the fallback. Clicking the notification itself stays GNOME-only
- A notification is drawn by the installed version, so this shows from the release after the one that brings it

## 2.15.2 — 2026-11-28

- **After upgrading Mint 22 → 27 or Ubuntu 24.04 → 26.04:** a notification says the fingerprint driver needs reinstalling for the new release, with Reinstall now
- The packages are built per release, and the upgrade can't keep the old release's library dependencies, so apt removes the driver (the reader stops working) or keeps the old build. At each login until it's fixed, the Manager's login check (or, with only the driver, its update check) notices the installed packages were built for another release and shows the notification. Reinstall now downloads and installs the same version's packages for the release the system is on now, the driver included, as Update does. Nothing changes on Fedora or Arch, or for an `install.sh` copy.

- **The suspend fix is now in the driver itself:** the driver is libfprint-egismoc-sdcp `f0234b3`, which includes the fix for the reader stopping after a suspend during a scan. That fix was applied here as a build-time patch until it went into the driver, so nothing changes in how it works
- `lib/patches/0001-close-while-suspended.patch` removed: the driver commit has the same change, plus its tests

## 2.15.1 — 2026-11-25

- **Nothing runs on the login screen:** the login check and the new-version checks now skip the login screen's own session
- The packages turn these checks on for every user, and the login screen runs as a user of its own (`gdm` or `sddm`). So they also ran there, before anyone had logged in, and a new-version notification could appear on the login screen. They now skip system accounts like these

## 2.15.0 — 2026-11-22

- **Finger names in plain words after importing:** the message said *Imported left-index-finger, right-thumb…*; it now says *Imported left index finger, right thumb…*, as the rest of the Manager does. **Details…** still shows the import's own output

- **Updates open your chosen terminal on GNOME:** with a terminal the Manager doesn't know set as the default (Ghostty, say), **Update now** and **Update** opened Ptyxis instead when it was installed
- An unknown answer from `xdg-terminal-exec --print-id` was treated like no answer (an older `xdg-terminal-exec`), which on GNOME means Ptyxis. Now only no answer does; any other terminal is left to `xdg-terminal-exec`

- **Distros with their own EFI partition share fingerprints too:** the shared fingerprint file now goes on the same EFI partition for every distro on the drive, even one that boots from an EFI partition of its own
- The file is on whichever of the drive's EFI partitions already has `EFI/samsung-galaxybook/fingerprint-slots.json`, or else the first by partition number. Before, each distro used the EFI partition it mounts, so a distro with its own (as some installers make) couldn't see the others, and its **Reset** could clear fingerprints they still use
- A distro that doesn't mount that partition opens it only for each read or save, in a short-lived process of its own that the rest of the system doesn't see, read-only unless it's saving. It saves only if no other OS left the partition in use (hibernated, or not shut down properly), and only if the file hasn't changed since it was read
- Other copies of the file on the drive are renamed to `fingerprint-slots.ignored.json`, so every distro uses the same one. What they noted is added to the one in use first; a copy that can't be read is left alone, and Reset then won't clear slots. The Manager says what was renamed once
- Changes to the file are made one at a time, even with two users logged in, and always from a fresh read
- ☰ → **Back up & restore…** shows which partition holds the file. Distros running from a USB drive don't share fingerprints

- **Release files are attested:** each file on a release now has a build attestation from GitHub. The release page gives the `gh attestation verify` command that shows a file was built by this repository's release workflow from that release's tag (`--signer-workflow` and `--source-ref`, as `-R` alone checks only the repository)
- The attestation step comes after the release is published and can't fail the run, so it never holds a release back
- **Privacy and how it's made, in the README:** where your fingerprints are kept (on the sensor; the laptop only knows which slot is whose), the only network use, and how the fix is built, reviewed and tested
- New `SECURITY.md` (report security problems privately, through GitHub's **Report a vulnerability**) and `CONTRIBUTING.md` (testing reports, bug reports and pull requests, including AI-assisted ones)

## 2.14.2 — 2026-11-10

- **Update on GNOME: one terminal window:** **Update now** in the notification, and the Manager's **Update**, could open Ptyxis twice, once with your saved windows and once with the update. Ptyxis now opens as a window of its own, as the dev tools' buttons already do

## 2.14.1 — 2026-11-10

- **Arch: updating and installing work again:** 2.14.0's PKGBUILD took every Arch system for an immutable one and stopped, as `makepkg` runs as you and can't write to `/usr`. It now checks how `/usr` is mounted instead

- **The Galaxy Book2 Pro 360's reader (`1c7a:0582`) is now accepted:** the packages and `install.sh` install on it, and the driver is loaded for it
- @xtrails101 confirmed this fix's driver keeps fingerprints on that reader, where the distro's driver lost them.  Thanks @xtrails101

- **Immutable distros are refused:** the packages and `install.sh` no longer install on systems like Fedora Silverblue, Kinoite, Bazzite or SteamOS, where they can't work properly

- **Shorter README:** updating, uninstalling and supported hardware now have their own guides in `docs/`, with a short summary in the README
- **README: the two packages up top:** the Important note now explains the driver and the Manager, and mentions `install.sh`
- `docs/install-options.md` now explains installing on Fedora, Ubuntu and Debian too, not only Arch and `install.sh`
- The multi-distro warning moved out of the README into the top of `docs/multi-distro.md`

## 2.13.6 — 2026-11-03

- **Arch install guide: command before files:** in *Only one package on Arch*, the table now shows the command before the files it needs
- **Release page: command before files:** the Install table now shows the command first
- **Release page: download links:** the files in the Install table now link straight to that release's files
- Each file has a bullet in front, so a row's files are easy to tell apart

## 2.13.5 — 2026-11-03

- **New-version notification: no second copy:** two rare cases that announced a release twice are fixed
- An older release's notification still on screen, shown again by **What's new** or closed after a newer one had appeared, put the record back to its version, so the newer release was announced again. And two checks starting together could show both the notification and a plain copy

## 2.13.4 — 2026-11-03

- **New-version notification: never lost:** a release is only counted as announced once its notification is on screen
- It was counted as soon as the notification was started, so if it then couldn't be shown, or was stopped before it appeared (by logging out, say), you were never told about that release. It's now counted the moment it appears, and otherwise the next hourly check tries again. A second notification for the same version isn't started while the first is still up. This takes effect once this version is installed, as the installed version draws the notification

## 2.13.3 — 2026-11-03

- **Arch: a failed write can't break `sudo`:** the PAM file is now replaced in one step, so a full disk leaves it as it was, rather than empty
- This covers turning fingerprint login on or off, and updating its line, for `sudo` and polkit

- **Working fingerprints aren't called dead when the sensor can't be listed:** with a driver that can't list the sensor, they now show *Can't check sensor*
- Before, every fingerprint showed *Gone from sensor*, with an offer to remove it

- **Closing the Manager during a test leaves fingerprint login working:** the running test is now cancelled and tidied up, so fprintd is started again and a distro test turns the fix back on

- **An update can't leave the Manager behind:** with both installed, a release missing the Manager's file is no longer offered as a driver-only update

- **A failed import leaves fingerprint login working:** `import-fingerprint.sh` now starts fprintd again if anything goes wrong after its sensor check

## 2.13.2 — 2026-11-03

- **Removed fingerprints survive moving to a package:** replacing an `install.sh` copy, or `uninstall.sh --manager-only`, no longer deletes records you can still restore
- This helps `install.sh` copies set up from this release on, as older copies keep the cleanup they were installed with

- **`install.sh` writes your timers as you, not as root:** a link left in `~/.config/systemd/user` can no longer send a root write to another file

- **The shared fingerprint file is never overwritten when it can't be read:** this stops other distros' records being lost, and Reset clearing fingerprints they still use
- If `fingerprint-slots.json` is damaged or from a newer version, the Manager now leaves it as it is, says so, and keeps sharing and Reset off until it's fixed. Before, the next refresh replaced it
- A driver that can't list the sensor no longer empties the shared file's list of fingerprints

## 2.13.1 — 2026-11-03

- **Update messages say what they'll install:** Fingerprint Driver, Galaxy Book Fingerprint Manager, or Fingerprint Driver & Manager
- That's in the notification, the Update button and its dialogs, the terminal's title and the `update` and `updates check` commands. The driver alone and both used to say the same thing

## 2.13.0 — 2026-11-03

- **Update messages name what you have:** with only the Manager, they now say Galaxy Book Fingerprint Manager rather than `fingerprint-fix-sdcp`
- That covers the notification, the Update button and its dialogs, the terminal's title and the `update` and `updates check` commands. With the driver, alone or with the Manager, they're unchanged

## 2.12.2 — 2026-11-03

- **Picture in the driver guide:** the Updating section of `docs/driver-only.md` now shows the update notification

- **Updates on a minimal install:** the driver's package now brings in what its update check and notification need
- `python3` and `libnotify` are required, and `xdg-utils` and Python's GObject bindings too on Arch (recommended on Fedora and Debian-based distros). Before, a driver-only install relied on them being there already. `install.sh` adds `xdg-utils`

- **Separate Arch files for each package:** releases now have `PKGBUILD-driver` and `PKGBUILD-manager`, for `makepkg -si -p PKGBUILD-driver`, as well as the `PKGBUILD` that builds both
- Installing only the Manager no longer compiles the driver. With one package installed, **Update now** uses that package's file, and older releases work as before

## 2.12.1 — 2026-11-03

- **Notification icon:** the update notification no longer shows a blank icon after the Manager is removed and installed again
- It now uses the icon's file rather than its name, as a running Plasma could show the name as blank until it restarted. The login check's plain notification does the same

## 2.12.0 — 2026-11-03

- **Update notification explained:** the README now says it closes by itself once the new version is installed some other way

- **Update notification picture:** the README's Updating section now shows what it looks like

- **Update now with only the driver:** the notification can now update a driver installed without the Manager
- Its notification also shows the fingerprint icon now, which came only with the Manager
- It downloads just the driver's file, checks it against `SHA256SUMS` and installs it in a terminal window. On Arch-based distros it builds the driver first. This starts with the next update: 2.11.4 and older update by hand once

- **New `fingerprint-fix-sdcp` command:** `update` and `updates on|off|status|check`, for when the Manager isn't installed
- With the Manager installed it changes nothing and names the Manager's command, which updates both packages. It comes with the package, not `install.sh`

## 2.11.4 — 2026-11-02

- **Manual split into guides:** the README is now a short summary, with the detail in `docs/`
- Seven guides: the Manager, fingerprint login, Multi-Distro Mode, install options, the monitor and boot check, how it works and troubleshooting

- **Clearer update instructions:** the README now separates the driver alone from the driver with the Manager
- With the driver alone you still get a notification for each new release, but you download and install the new file yourself

- **Guide for the driver on its own:** what you get without the Manager, and how to enrol, update and remove it
- New `docs/driver-only.md`, first in the README's Documentation table. It also says how to turn fingerprint login on or off without the Manager

- **Corrected a safety note:** the README said the fingerprint login scripts back up what they change, but only the Arch script does
- The scripts use your distro's own tools and check the result. On Arch-based distros, `arch-pam.sh` also keeps a backup

## 2.11.3 — 2026-11-02

- **Every removed distro is reported:** the Manager names all the distros it finds gone at a start, not just one
- With two or more removed at once, each replaced the last message, so only one was shown. All of them were always taken out of the shared file correctly

## 2.11.2 — 2026-11-02

- **Safer export, import, Reset and restore:** fixes from a review of the code (one more found while checking it)
- Reset this install no longer clears any fingerprint slots if the EFI partition can't be found or its shared file can't be read: without it, it can't tell which fingerprints other installs still use, so it changes nothing and says why. Before, it took that to mean no other install used them, and could break another distro's fingerprint login
- Exporting saves `fingerprint-export.tgz` as you, not as root, so a link left at that path can't make it overwrite another file
- Importing copies the export file once and checks and unpacks that copy, so the file can't be swapped in between for one that was never checked. A link instead of the file is refused
- Restoring a fingerprint records backup says so when it can't be saved (a full or read-only EFI partition), instead of reporting records added
- If libfprint fails while listing the reader, the Manager starts fprintd again rather than leaving it stopped

## 2.11.1 — 2026-11-01

- **Reader keeps working after suspend:** suspending during a scan, usually at the lock screen just after a wake, no longer leaves the reader not responding
- The driver can't suspend, so the scan stopped and the lock screen released the reader, which libfprint refused while suspended (*The device is still busy with another operation*). fprintd dropped its claim, but the reader stayed open and every later use failed with *The device has already been opened!* until fprintd exited. The release now waits for the wake, through a new fix in `lib/patches/` (`0001-close-while-suspended`)

## 2.11.0 — 2026-11-01

- **Update now after updating another way:** if you've already installed the new version (with the Manager's **Update**, say) and then press the notification's **Update now**, it just says so, instead of downloading the packages again for nothing to install

- **The notification goes once you've updated:** if you update another way while the new-version notification is on screen (the Manager's **Update**, `galaxybook-fingerprint-manager update`, or the downloaded files), it closes by itself a couple of seconds after the new version is installed
- While it's on screen it looks at the installed version every 2 seconds. On GNOME it closes its own notification; elsewhere it asks the desktop to close it, which most allow (if one doesn't, the notification stays as before). The same as galaxybook-fan's

## 2.10.6 — 2026-11-01

- **No crash report on Restart:** pressing **Restart** in the Manager after an update no longer brings up Ubuntu's *closed unexpectedly* window
- The window closing could still get the reply to a sensor read it had just started, and filling in the closed window failed (*TypeError in show_status(): Argument 1 does not allow None*). The new Manager started fine anyway, but Ubuntu's crash reporter caught the error. Replies that arrive once the window is closing are now ignored

- **Release pages like galaxybook-fan's:** *What's new* comes straight after the box at the top, then **1. Install** and a new **2. Update**: `galaxybook-fingerprint-manager update`, the Manager's **Update**, the notification's **Update now**, and the command table

## 2.10.5 — 2026-11-01

- **Update now opens the terminal at login too:** clicking **Update now** on the notification shown at login now opens the terminal and installs; before, the terminal closed as soon as it opened
- The notification runs as a background service, which stops everything it started when it ends; the terminal now takes the notification's place, so it stays open until it's done (as galaxybook-fan's does)

## 2.10.4 — 2026-11-01

- **Clearer notification status:** `galaxybook-fingerprint-manager updates status` puts the command to turn notifications off (or on) on its own line, so it no longer reads as if they're off

## 2.10.3 — 2026-11-01

- **Update from a terminal:** `galaxybook-fingerprint-manager update` installs the newest release, and `galaxybook-fingerprint-manager updates on|off|status|check` handles the new-version notifications, with the same words as galaxybook-fan
- `update` downloads, checks and installs both packages in your terminal (no `sudo`: it asks for your password when it installs), or says you're up to date. `updates check` looks now and shows the notification if there's a new version; `updates on` / `off` is the Manager's *Check for new versions* switch. `galaxybook-fingerprint-manager --help` lists the commands in a table

- **Really hourly:** the new-version check now asks GitHub every hour; it had been asking only every other hour (and at login)
- It reused GitHub's answer for an hour, but the check runs on the hour and the answer is saved a moment later, so the next run always found it just under an hour old

- **Update now from the notification:** the new-version notification has **Update now**, which opens a terminal that downloads, checks and installs the new release straight away, without opening the Fingerprint Manager first, and **What's new**
- **Update now** does what the Manager's **Update** does: it picks this system's two packages from the release, checks them against `SHA256SUMS` and installs them together (`dnf`, `apt`, or `makepkg` on Arch, which ask first, as usual). It's offered when the Manager was installed from a package. **What's new** opens the release page and the notification comes back; on GNOME, clicking the notification does the same
- With buttons the notification just says which version you have. **Open Fingerprint Manager** is no longer on it (the Manager is in the app menu); the login check's notification still has it

## 2.10.2 — 2026-10-31

- **Buttons on GNOME:** the new-version notification's **Open Fingerprint Manager** and **Open GitHub**, and the login check's **Open Fingerprint Manager**, now work on GNOME, and clicking the notification does the same
- On Ubuntu 26.04 `notify-send` dropped the buttons (*Actions are not supported*), although GNOME shows them, so the notification had no buttons and no link. On GNOME they're now sent straight to GNOME (`notify-dbus.py`, the same helper as galaxybook-fan's; it uses PyGObject, which the Manager already needs). With the driver alone and no PyGObject, the notification shows the release's link instead

- **Open GitHub keeps Open Fingerprint Manager:** after **Open GitHub** the new-version notification comes back a moment later, on every desktop, so the Manager's button is still there

## 2.10.1 — 2026-10-31

- **Only complete releases are announced:** a new release is only announced once its packages and `SHA256SUMS` are attached, so the Manager's **Update** always has something to install
- The release workflow now creates each release as a draft, attaches the files and only then publishes it, so a release never appears on GitHub without them
- The hourly check and the Manager's **Update** button also wait for the release's `SHA256SUMS`; until it's there they say nothing, and the next check looks again

## 2.10.0 — 2026-10-29

- **Removed fingers can always be restored:** removing several one at a time lost the first ones' copies
- Removed and replaced records were kept in dated folders, only the newest 5. Removing six fingers one at a time made six, so the first finger's copy was deleted and **Restore <distro> fingerprints** couldn't bring it back. Now a copy is kept while it can be restored, and deleted only when its slot is gone from the sensor or the finger is back in it (the Manager, the boot check and `import-fingerprint.sh`)

- **One distro? The Manager keeps it simple:** the Sensor slots tab and the multi-distro options only appear when other distros use the sensor
- With just this distro, the ☰ menu has **Restore <distro> fingerprints…**, **Show sensor slots**, the switches and About. When the shared file on the EFI partition lists another distro, the **Sensor slots** tab and **Import from other distros…**, **Back up & restore…** and **Reset <distro>…** appear, with a message the first time naming the other distros. The offer of the other distros' fingers when the Manager opens is always on (it's what makes a reinstall painless)

- **Distros that are gone are noticed:** each start checks the other distros are still installed
- Each install now notes where it lives in the shared file (its root filesystem's partition, what's on it, and the disk: through LUKS and LVM too). Each start checks the others with `lsblk`: one whose partition was deleted, or now holds a different filesystem (reinstalled, formatted), is forgotten, with a message. One on a disk that isn't connected is left alone

- **Remove all from <distro>:** one button on the Fingerprints tab takes all your fingers off this distro; Restore brings them back, with **Select all**
- **Remove all from <distro>…** (bottom left of the Fingerprints tab) is **Remove from <distro>** for all your fingers at once: the slots stay on the sensor and other distros sharing them keep working. **Restore <distro> fingerprints** has **Select all** (the ones that can be restored). ☰ → **Reset <distro>…** (with other distros) now names the fingers erased for good (only this distro uses their slots; nothing can bring them back) and the ones kept for the other distros; when none are kept it asks *Delete all of <distro>'s fingerprints?*. Reinstalling a distro doesn't need it: the new install is offered your fingerprints. `galaxybook-fingerprint-manager --single-distro` shows the window as if this were the only distro, for trying the single-distro layout
- ☰ → **Import from other distros…** no longer has **Choose a file…**: the other distros' fingerprints come from the EFI partition. An export file made with `export-fingerprint.sh` is imported with `import-fingerprint.sh` (or by `install.sh` from `~/fingerprint-export.tgz`)
- README: everything for one distro first; the multi-distro parts (sharing, the Sensor slots tab with other distros, reinstalling, Reset, Back up & restore, without the Manager) together in **Several Linux Distros on One Laptop** at the end. Driver-only installs: the export and import tools come with the Manager

## 2.9.0 — 2026-10-29

- **Arch / CachyOS: builds on a fresh install:** `makepkg -si` failed with *Dependency "gusb" not found* when fprintd wasn't installed yet
- The PKGBUILD's build dependencies now include `libgusb` and `openssl` (the driver links them; before, they only came with fprintd). The release workflow's Arch check installs only the PKGBUILD's build dependencies, as a fresh system has, so a missing one fails there

- **The import offer shows on a fresh install:** it could be skipped when the Manager opened
- The Manager looks for fingers to offer as it reads the sensor at start, but on a new install it straight away also checks the distro's own driver, and the offer, finding the Manager busy, was dropped. It now waits until that check is done

- **After Reset <distro>…, import again or start empty:** if your fingers' slots are still on the sensor, you're asked straight away
- Reset forgets which fingers were turned down on this distro, then asks **Import your fingerprints again?** with **Import** or **Start empty** (they can still be imported later from ☰). With nothing to offer, it just says what was reset. The Reset dialog says which fingers can be imported again (those in slots kept for other distros) and which can't (cleared slots)

- **Your fingerprints follow you between distros:** a new or reset distro offers the fingers the others already use, from the EFI partition, with nothing to copy
- Each install keeps its fingers' fprintd records in `fingerprint-slots.json` on the EFI partition (only an ID and the sensor's signature; a record goes when its slot is cleared). When the Manager opens, it offers the fingers this install could use straight away, in one list with a tick box each and the distros it's from (another user name is shown and, with more than one, left unticked). One turned down isn't asked about again until **Reset**; ☰ → **Import from other distros…** lists them all again, with **Choose a file…** for an export file; with nothing to offer it says so, and points to **Restore <distro> fingerprints…** for fingers removed here. ☰ → **Back up & restore…** explains the file and how many records it has: **Back up…** saves a copy as `.json`, **Restore…** merges one back (adds what's missing, changes nothing there) should the EFI partition be formatted. ☰ → **Export fingerprints…** is gone (`tools/export-fingerprint.sh` still makes an export file, e.g. for an install with only the driver)
- Importing a file with the right little finger in it failed ("Unexpected entry in archive"): fprintd's name for it is `a`, which the check read as a number

- **Click a slot or a finger to see its details:** who it is, which distro enrolled it, which distros use it and its template, in the information panel
- On the Fingerprints tab, clicking a finger shows when and on which distro it was enrolled, which distros use it (or, for a red one, why it can't match) and its template. On the Sensor slots tab, clicking a slot shows its details in the information panel, in a quieter grey and without blinking (the slots have no tooltips now); they go after 5 seconds (`PLAIN_MSG_S`), when it's clicked again, or when you leave the tab, and an alert they covered comes back. Alerts (warnings, errors, what an action did) blink and stay; plain information like this doesn't blink and goes by itself

- **The Sensor slots tab is off by default:** turn it on with ☰ → Show sensor slots; most people only have one distro
- ☰ → **Show sensor slots** (off unless you turn it on; an old `sensor_tab=1` setting keeps it on). While it's off the header shows just *Fingerprints*; **Show on sensor**, or **Open Sensor slots** when the sensor is full, brings the tab up for that visit (it blinks), and going back to Fingerprints hides it again

- **New messages blink and stay:** the information panel at the bottom blinks for a few seconds when a message appears, and keeps it until you close it
- A message stays until × is pressed or a newer one replaces it (information used to go after 10 seconds). The panel blinks like the tabs, for about 2.5 seconds (`MSG_BLINK_S`). Both blink more slowly than the tabs did in 2.8.1: plain for 0.4 s each time, 0.8 s per blink (`BLINK_MS`)

- ☰ → **Restore removed records…** is now **Restore <distro> fingerprints…** (e.g. *Restore CachyOS fingerprints…*), so it's clear it only brings back fingers removed on this distro; **Import from other distros…** is for the others' fingers. A grey finger's right-click menu has **Restore removed fingerprint…** only when a removed copy of that finger can come back. A removed finger's kept copy is deleted once that finger is back in the same slot (imported from another distro, restored or undone), so the list only shows ones that can still be useful; it uses finger names (*Left index finger*) and says plainly why one can't come back (*Finger enrolled again since*, *Slot cleared*)

## 2.8.1 — 2026-10-29

- **The open tab stands out:** Fingerprints / Sensor slots, and it blinks twice when a menu switches tabs
- The tab you're on is filled with the theme's accent colour. **Show on sensor**, **Show finger** and the sensor-full dialog's **Open Sensor slots** switch tabs and the new tab blinks twice, so the switch is noticed

## 2.8.0 — 2026-10-29

- **Updating with install.sh no longer turns fingerprint login back on:** if you turned it off, it stays off
- `install.sh` on Fedora, Ubuntu, Mint, Debian and MX turned fingerprint login on every time it ran, so updating with `git pull` and `sudo bash install.sh` undid turning it off in the Manager. Now, like the packages, it only turns it on at the first install on the computer, and `sudo FPRINT_PAM=0 bash install.sh` leaves it off there too. README: how to pass `FPRINT_PAM=0` with each install method (with Arch's `makepkg -si` it can't be: `makepkg -s`, then `sudo FPRINT_PAM=0 pacman -U`)

- **Removing a distro tidies up its sensor slots:** the other distros stop listing it, and a wiped one can be forgotten
- Removing the Galaxy Book Fingerprint Manager (dnf / apt / pacman remove, or `uninstall.sh`; not an update) takes this install out of `fingerprint-slots.json` on the EFI partition, so the other distros no longer show its slots as used by it. A distro that was wiped or reinstalled without that can be forgotten from another one: **Other distros…** at the bottom of the Sensor slots tab (also in the ⓘ dialog) lists every distro in the file with the date it last opened the Manager and how many slots it uses; select one → **Forget…**. A distro listed twice (a reinstall) is pointed out. Slot tooltips say when another distro hasn't been seen for a month or more ("CachyOS last seen 1 Jul 2026"). The shared-file code moved to `lib/shared_slots.py`

- **Forgetting a wiped distro can clear its slots too**, and the ☰ menu has icons like the right-click menus
- **Reset this distro:** ☰ → Reset <distro>… deletes its fingerprints, frees the slots only it uses and takes it out of the shared file, before a reinstall or to start again
- Distros sharing the sensor… → Forget… now lists the slots only that distro used (not this install's, and no other distro still using them) and offers **Forget and clear N slots**, which erases them from the sensor as well, or **Forget only**. ☰ → **Reset <distro>…** (e.g. Reset CachyOS…) starts this distro again: every user's fingerprint records here are deleted for good, with those moved aside earlier; the slots only it uses are cleared from the sensor; ones other distros also use are kept; and it's taken out of `fingerprint-slots.json`. The ☰ menu's options have icons and the same style as the right-click menus; its two on/off options have a switch on the right instead of a tick box, so nothing is indented

## 2.7.0 — 2026-10-28

- **Tidier window:** no empty space under the slots, and short, readable hover text
- The window shrinks to fit its contents once the sensor has been read and when the Windows reminder is shown or hidden (a GTK window grows but never shrinks by itself, so it could keep empty space under the slots); not when maximised or tiled
- Card names (*Right middle*, *Left thumb*…) stay on one line. GTK measures the card grid at its narrowest, where a name would wrap, so it kept a second line's height in every row: the empty space under the Sensor slots cards, larger with bigger fonts or scaling
- Sensor slots tab: the hover text over a slot is in short lines — who it is, where it is used, its template ID — instead of one long line

- **What is a slot?** The *Sensor* tab is now *Sensor slots*, with an ⓘ button that explains what a slot holds, and the difference between removing a finger (only from this Linux) and clearing a slot (erased from the sensor for every install)

- Sensor tab: slots are listed in the same hand order as the Fingerprints tab (right index, middle, ring, little, thumb, then the left hand) within each group (used here, removed here, used by other distros, unknown), instead of by template ID
- Sensor slots tab, cards: a slot used here and by other distros says so in its green label: *Used here / + 4 distros*

- **Simpler README:** what matters first (which laptops, the Windows and multi-install warnings, install, enrol, update, uninstall), with the details and big tables in collapsible sections. The driver is presented as what you need and the Manager as optional; the maintainer's release steps moved to packaging/README.md; outdated bits (Arch updating, messages, installed files) brought up to date

## 2.6.1 — 2026-10-28

- **Shorter notification titles:** e.g. *fingerprint-fix-sdcp 2.6.0 is available*, which fits on one line
- Notification titles no longer start with "Samsung Galaxy Book — ": the desktop already shows the app name, *Samsung Galaxy Book Fixes*, above each one, and on GNOME the update notification's title was cut off
- Sensor tab: a slot's tooltip reads *Right ring finger (dave) — also used by Fedora*, not *used by dave right-ring-finger*
- **Restart after an update works every time:** the new Fingerprint Manager waits until the old one has fully closed. It used to start after a fixed second and, if closing took longer (it stops its helper first), found the old one still running and quit, so on Cinnamon and CachyOS's KDE, for two, nothing came back. The new one is also started by the user's systemd (`systemd-run --user`), outside the old app, so a desktop that cleans up after an app that quits can't stop it

## 2.6.0 — 2026-10-28

- **Slots shared between installs say whose finger they are:** the Sensor tab shows which finger a slot holds and which other distro uses it
- With SDCP the sensor only knows a template's ID, so each install now notes its templates (finger, user, enrolment date, distro, and whether it still uses each one or removed it) in a small shared file on the EFI system partition, which every OS on the laptop shares: `EFI/samsung-galaxybook/fingerprint-slots.json`. A slot this install doesn't use then shows e.g. *Right little · Fedora* (list: *dave · used by Fedora · enrolled 28 Oct*, or *removed on Fedora*), and one it uses says *also used by Ubuntu*. Slots no install has noted (Windows Hello's, or a distro that hasn't run this Manager yet) stay *Unknown*. The file updates whenever the Manager reads the sensor, and forgets slots that are no longer on it (cleared, or wiped by Windows)
- With several distros sharing a slot it stays short: *also used by Fedora and Ubuntu*, or *also used by 4 other distros* (cards: *Fedora +3*); the tooltip names them all

## 2.5.4 — 2026-10-28

- **Update check at login always asks GitHub:** a release made while you were logged out is noticed straight after login
- The update check reuses GitHub's answer for an hour, but no longer one saved before the current login: the first check after logging in always asks GitHub. Before, an answer from up to an hour earlier could hide a release made since (2.5.3, released 2 minutes before logging in, went unnoticed)

- **Clear all slots:** the Sensor tab's *Wipe sensor…* is now *Clear all slots…*, matching *Clear…* for selected slots
- *Wipe sensor…* is renamed *Clear all slots…*; its confirmation asks *Clear all slots on the sensor?* and you type CLEAR (was WIPE)

- **Sharing fingers after Enrol again:** a fresh export from one install now replaces that finger on the others
- *Enrol again* says up front (not under Details) that other Linux installs sharing the finger lose it, and to export and import afterwards
- A record whose template is gone from the sensor (the finger was re-enrolled on another install) now counts as missing: the automatic offer from `~/fingerprint-export.tgz` includes it, and *Import fingerprints… → Add the missing ones* replaces it (the dead record is moved to /var/lib/samsung-galaxybook/replaced-fingerprints/). Before, it was kept and the new fingerprint skipped, so only *Replace all* worked. `import-fingerprint.sh` gains `--dead` for this
- Sensor tab: *Delete…* and *Delete from sensor…* are now **Clear…** and **Clear slot…**, and their confirmation says *Clear this slot?* / *Clear 2 slots?*: it's the sensor's slot that is freed

## 2.5.2 — 2026-10-28

- **Update notification right after login:** the first check for a new release is 30 seconds after login, not 10 minutes
- The hourly update check (both packages' user timers) first runs 30 seconds after login instead of 10 minutes, without the random delay. If the network isn't up yet, it tries again every 30 seconds for up to 3 minutes. GitHub is still asked at most once an hour

## 2.5.1 — 2026-10-28

- **Window opens centred:** the Fingerprint Manager opens in the middle of the screen on Xfce, Cinnamon and MATE
- The Manager asks to open in the middle of the screen. Window managers on X11 (Xfce, Cinnamon, MATE) follow that; Xfce placed it off to the bottom right before. GNOME and KDE on Wayland place windows themselves, as before

## 2.5.0 — 2026-10-28

- **Tidier right-click menus:** a heading with the finger, an icon for each option, and removing set apart in red
- The right-click menus on both tabs start with what was clicked (e.g. *Right index finger · On the sensor*, or *Unknown template*), give each option an icon from your theme instead of a › mark, keep Remove / Delete apart at the bottom in red, and have rounded corners with a softer highlight. *Remove from …* now ends in "…", as it asks first

- **Information panel:** the Manager's messages now appear in a panel at the bottom of the window
- Messages (what was done, warnings, errors, Restart after an update) are in a rounded panel at the very bottom of the window, tinted blue, amber or red by kind, with their buttons and a × to close them. With nothing to say it shows *Information panel*. The space they used to keep free between the page and its buttons is gone, so the Sensor tab's buttons sit right under the slots
- Fingerprints tab: the finger cards sit in the middle of the space the taller Sensor tab leaves, instead of at the top with a gap below, and *Test any fingerprint* is on the right, like the Sensor tab's *Wipe sensor…*
- A finger you remove in the Manager is no longer offered back straight away from `~/fingerprint-export.tgz` (*Import … from another install?*): fingers removed here are left out of that file's offer. Other fingers in it are still offered once, and a new export file is offered afresh. ☰ → *Restore removed records* still brings a removed finger back

## 2.4.2 — 2026-10-28

- **No password prompt on the login screen:** the login check no longer runs for the login screen itself
- The login check and the hourly update check are enabled for every user, and on Ubuntu 26.04 the login screen runs a desktop session of its own (GDM's `gdm-greeter` user). There, the login check tried to start the fingerprint monitor and, as that user isn't an admin, an *Authentication Required* prompt for samsung-galaxybook-fprint-sdcp-monitor.service appeared before anyone had logged in. Both checks now only run for people's accounts (UID_MIN to UID_MAX in /etc/login.defs). The login check also starts the fingerprint monitor with `systemctl start --no-ask-password` now, so it never asks for a password: for a user outside the wheel / sudo groups (whom the polkit rule doesn't cover) the check is skipped instead

- **Release builds updated:** no more Node.js 20 warnings, and a stuck build stops after 45 minutes
- Release builds: GitHub Actions updated to their Node.js 24 versions (checkout v6, upload-artifact v6, download-artifact v7), and each job stops after 45 minutes instead of hanging for hours on a stuck package mirror

- The *Update* dialog names the terminal it opens when that is the system's default (`xdg-terminal-exec`, as on Ubuntu 26.04, or `x-terminal-emulator`), e.g. "in a Ptyxis window"; when it can't tell, "in your terminal" (it said "in a a terminal window")

## 2.4.0 — 2026-10-28

- **Update installs in a terminal:** the Manager's **Update** opens your terminal and installs the new version there
- The Manager's **Update** now downloads the new files to a folder of their own in `/tmp` (removed once installed, and emptied at restart, so `~/Downloads` stays tidy) and opens your terminal to install them: it shows the command, `sudo` asks for your fingerprint or password, dnf / apt / pacman ask you to confirm, and the window closes itself 10 seconds after it's done (it stays open if something went wrong). Once it's installed and the terminal window has closed, the Manager asks in a window of its own whether to restart into the new version (before, only a bar at the bottom said so). The terminal is the one your desktop is set to use (KDE, Xfce, Cinnamon, MATE), else `xdg-terminal-exec`, the desktop's own (Ptyxis, GNOME Terminal, Console, Konsole…), `x-terminal-emulator`, or any other known one. With none found, or if it can't be started, it works as before: the files go to `~/Downloads` with the command to paste

## 2.3.2 — 2026-10-28

- **Removing the Manager with update checks off:** a notification offers to turn them back on for the driver
- If you turned *Check for new versions* off in the Manager, the driver's check stays off after the Manager is removed, and there's no switch left to turn it back on. Removing the Manager now says so: a notification with a **Turn on** button for each logged-in user it applies to, and a line in the terminal (dnf / apt / pacman, `uninstall.sh --manager-only`) with the command to run
- Release pages: the note at the top now says what each package does, that either works alone, and how to turn update notifications on or off; its *Already have the fix?* part says the Manager's **Update** downloads the files for what you have installed (not always both), and how to update the driver when it's installed without the Manager

## 2.3.1 — 2026-10-28

- **Update notification stays on screen:** until you click a button or close it
- The new-release notification is sent as critical, so desktops such as Ubuntu keep it on screen instead of shrinking it away after a moment, and its buttons keep working however long it waits (they stopped after an hour)

## 2.3.0 — 2026-10-28

- **Hourly update check:** a notification for each new release, with *Open GitHub* and, with the Manager, *Open Fingerprint Manager*
- New releases are checked for about every hour while you're logged in (10 minutes after login, then hourly), not only at login, and with either package installed: each package has its own user timer, and the driver's is skipped while the Manager is installed, so only one runs. The notification comes once per version, with **Open GitHub** (that release's page) and, when the Manager is installed, **Open Fingerprint Manager**. The Manager's *Check for new versions* still turns it off
- The on / off switch for update checks is the timers themselves, per user, instead of a line in the Manager's settings: *Check for new versions* masks or unmasks both timers (or disables / enables them for an `install.sh` copy), and with only the driver `systemctl --user mask` / `unmask fingerprint-fix-sdcp-update-check.timer` does it. A choice made with the old setting is carried over once

## 2.2.0 — 2026-10-28

- **Install either part on its own:** the driver no longer needs the Fingerprint Manager, and the Manager never needed the driver
- The driver package *recommends* the Fingerprint Manager instead of requiring it (deb and rpm `Recommends`, Arch `optdepends`): installed from the release files, name both to get both (the release page's command does), or just one. The driver alone works with your desktop's fingerprint settings; it has no Manager window, monitor or boot check. Both packages turn fingerprint login on at the first install on a computer, whichever comes first, and only once (`/var/lib/samsung-galaxybook/fingerprint-login-set-up`), so the driver alone gets it too. `install.sh --driver-only` / `--manager-only` and `uninstall.sh --manager-only` (next to `--driver-only`) do the same for `install.sh` copies. The Manager's **Update** updates what is installed: both packages, or only the Manager
## 2.1.0 — 2026-10-27

- **Sensor tab always shown:** see how full the sensor's 10 slots are, next to your fingerprints
- Fingerprint Manager: the Sensor tab (every template on the sensor, its 10 slots, delete and wipe) is always shown next to Fingerprints; the menu option to show it is gone, and messages that pointed to that option now point to the tab
- **Full sensor warning:** enrolling when all 10 slots are taken says so, with an *Open Sensor tab* button
- Fingerprint Manager: enrolling a finger when all of the sensor's 10 slots are in use now warns before starting — *The sensor is full*, with **Open Sensor tab** to delete fingerprints you no longer need — instead of failing after the first touch. Re-enrolling a finger whose own template is still on the sensor isn't blocked (the sensor replaces it). If the sensor still reports full during enrolment, the same warning appears
- **New fingerprint icon:** a more detailed print, which fills blue as you enrol and when you test a finger
- Fingerprint Manager: a new, more detailed fingerprint drawing on the finger cards and list (a simpler one at small sizes). Enrolling shows it filling blue from the centre outwards with each accepted touch, flashing amber when a touch can't be used, and green when done; testing shows it grey while waiting, filling blue when the finger is read, then green for a match or red for no match. It replaces the pointing-hand symbol
- **Intel/AMD only:** nothing installs on ARM laptops such as the Galaxy Book4 Edge
- `install.sh`, the `.rpm`, the `.deb` and the Arch release `PKGBUILD` refuse to install on a computer whose processor isn't 64-bit Intel/AMD (`x86_64`), saying so — e.g. the Snapdragon (ARM) Galaxy Book4 Edge, which this fix has never been tested on. The Fingerprint Manager package is architecture-independent, so it could install there before; the driver package never could. `FPRINT_SDCP_FORCE=1` installs anyway

## 2.0.1 — 2026-10-27

- The "Fingerprint Login Is Off" notification named a switch the Fingerprint Manager doesn't have ("Use fingerprint for login and sudo"); it now points to the switch at the top of the Manager, whatever your distro calls it
- Turning fingerprint login on during a package install no longer prints colour codes like `[0;32m[INFO][0m` in the install output

## 2.0.0 — 2026-10-27

- **Two packages:** the driver (`fingerprint-fix-sdcp`) and the Galaxy Book Fingerprint Manager (`galaxybook-fingerprint-manager`, with the monitor and the boot and login checks), built from one source with the same version. The driver needs the Manager of its own version; the Manager works without the driver, so once your distro's libfprint handles the reader with SDCP you can remove just the driver (`sudo dnf remove fingerprint-fix-sdcp`, `apt remove`, `pacman -R`, or `sudo bash uninstall.sh --driver-only`) and keep the Manager, its checks and fingerprint login. Each release has both packages for each distro (the Manager as `noarch` / `all`), and the Arch `PKGBUILD` builds both. To upgrade from 1.x, install both packages together, or use the Manager's **Update** (from 1.5.0): the units stay enabled and fingerprints are kept
- The Manager lives in `/usr/lib/galaxybook-fingerprint-manager/` (packages) or `/usr/local/lib/galaxybook-fingerprint-manager/` (`install.sh`), with its own install marker and cleanup script; the driver keeps its folder
- Packages turn fingerprint login on (lock screen, sudo, admin prompts) on the first install on a system, as `install.sh` does — on Arch too, where `install.sh` asks. `FPRINT_PAM=0` skips it. Upgrades and reinstalls keep what you set in the Manager
- Removing the fix never turns fingerprint login off, on any distro: the Arch package and `uninstall.sh` no longer take out the sudo / polkit-1 lines. Once your distro's libfprint has SDCP and you switch to it, fingerprint login keeps working

- Boot-time sensor check: rewritten in Python (`lib/sensor-check.py`, replacing the C program), using whichever libfprint drives the reader, so it keeps working with your distro's driver
- Fingerprint Manager: without the driver, the info line says *Driver: your distro's libfprint* and *Test your distro's driver* is hidden; **Remove the driver** keeps the Manager open
- Fingerprint Manager: with Ubuntu's libfprint (libfprint-tod), e.g. after removing the driver, its helper no longer crashes when reading the sensor (libfprint-tod aborts if a program sets it up twice); and if the helper ever does crash, the Manager says so, with what it printed under **Details…**, instead of "Expecting value: line 1 column 1"

- Fingerprint Manager: testing fingerprints repeats by itself — after a match or no match, the result stays up for 2 seconds ("Testing again in 2…"), then it waits for the next touch, until you press **Close**. The **Test again** button is gone. After no touch for 60 seconds it stops. **Test all fingerprints** is now called **Test any fingerprint**, and a match names the finger as *Right ring finger*
- Fingerprint Manager: the test window keeps one size (440 × 320) while it waits for a touch, shows the result and counts down, so its button doesn't move

- `install.sh` stopped without a word at Step 3 (checking the distro's libfprint) on most systems — whenever the check's answer wasn't `sdcp` — since 1.4.1. It now carries on with the install

## 1.5.1 — 2026-10-27

- Fingerprint Manager: the text in its dialogs is aligned left instead of centred, so lists of fingers and paragraphs line up

- Fingerprint Manager: shorter dialogs — each says what matters in a line or two, with paths, how it works and caveats under **More details**; *Details…* on a message is titled with that message

## 1.5.0 — 2026-10-27

- Fingerprint Manager: **Update** is ready for releases with two packages — the driver (`fingerprint-fix-sdcp`) and the Manager (`galaxybook-fingerprint-manager`), planned for 2.0.0 — and downloads both into `~/Downloads/fingerprint-fix-sdcp-<version>/` to install together (`sudo dnf install ./*.rpm`, `sudo apt install ./*.deb`, or `makepkg -si`), or only the Manager once the driver has been removed. Releases with one package work as before. Update to this version before 2.0.0 comes out: older Managers can't install a two-package release by themselves

- Notifications whose next step is in the Fingerprint Manager — **Your Distro Now Supports the Fingerprint Reader**, **Fingerprints From Another Driver** and **Fingerprint Removed From Sensor** — have an **Open Fingerprint Manager** button, on desktops whose notifications support buttons
- Fingerprint Manager: when *Test your distro's driver* matches, **Remove fingerprint-fix-sdcp** removes the fix the way it was installed (`dnf` / `apt-get` / `pacman`, or an `install.sh` copy's own cleanup), keeping your fingerprints, and closes the Manager; **Copy command** gives the command instead. When it doesn't match, it explains how to delete your fingers first so they don't stay on the sensor after switching

- The Galaxy Book3 isn't supported: it can have the same `1c7a:05a1` reader as the Book4, but hasn't been tested. `install.sh`, the `.rpm`, the `.deb` and the Arch release `PKGBUILD` refuse to install on a Book3 (pacman's install script warns), recognised by its model name or model code (`…XF…` / `…QF…`); `FPRINT_SDCP_FORCE=1` installs anyway. README, package descriptions and the Fingerprint Manager say Book4 and Book5

- Distro-driver check: when libfprint's Python bindings are missing (e.g. Ubuntu without `gir1.2-fprint-2.0`), the `error` answer says what to install; its description no longer suggests it's purely read-only (libfprint opens the reader while listing it, and may set its USB power "persist" setting). Confirmed on a Galaxy Book4 (`1c7a:05a1`, Ubuntu 26.04, libfprint 1.95.1+tod1): Ubuntu's own driver answers `plain` — it handles the reader without SDCP — thanks to Andy

- Another fingerprint fix's fprintd setup is moved aside when installing — most often a manual install of Abdallah's libfprint-egismoc-sdcp from its README, which uses the same `/usr/local/lib/libfprint-egismoc-sdcp/` folder as `install.sh` (so `install.sh` overwrote its library and `uninstall.sh` deleted it, leaving its drop-in pointing at nothing), or any admin fprintd drop-in that sets `LD_LIBRARY_PATH` / `LD_PRELOAD` or replaces `ExecStart`. It goes to `/var/lib/samsung-galaxybook/other-fingerprint-fix/<date>/` with `RESTORE.txt`; fingerprints are kept. `install.sh`, the `.rpm`, `.deb` and Arch package all do this; another package's drop-in is only reported
- Monitor: notifies when fprintd isn't running this fix's driver, naming any other fix's setting that overrides it

- Distro-driver check: finds which package manager owns libfprint by asking each one, instead of guessing from which are installed — on Fedora with `dpkg` also installed (e.g. for building `.deb`s) it asked `dpkg`, and called Fedora's own libfprint "not part of any package"
- Distro-driver check: when the reader is on USB but libfprint doesn't list it, it says `unknown` instead of `none` — some libfprint builds open the reader while listing it, which needs root. The Fingerprint Manager now asks its root helper for the check instead of running it as you

- README: the Fingerprint Manager section covers the **Other driver** fingers, the Windows reminder, *Test your distro's driver* and the no-reader message; *Files Installed* lists the new status files and says what the cleanup script is for now

## 1.4.1 — 2026-10-26

- Fingerprint Manager: no lines between the options of the right-click menus
- The distro-driver check now also asks the package manager where the library came from (`rpm`, `dpkg` / `apt-cache`, `pacman`). Only the distro's own, unmodified libfprint package counts as "your distro now supports the reader". An SDCP build from another fix — copied over the distro's file, not owned by any package, or from a COPR, PPA, the AUR or a local package — gets "Another fingerprint fix is installed — keep this fix" from the monitor, the Fingerprint Manager and `install.sh`, and the Manager doesn't offer to remove the fix

## 1.4.0 — 2026-10-26

- When a distro libfprint update brings an SDCP driver for the reader, the monitor says so once and points to the Fingerprint Manager's new **Test your distro's driver** (menu), which checks one of your enrolled fingers with the distro's driver through fprintd — the way login would work without the fix — and gives the remove command if it matches. The Manager also shows this when it opens. The fix no longer removes itself (an `install.sh` copy did, without checking your fingerprints still worked)
- The check for that is new (`lib/distro-driver-check.py`): it asks the distro's libfprint whether its driver for the reader is an SDCP driver, without stopping fprintd or touching the sensor. The monitor used to stop fprintd for up to 10 seconds and test only whether the sensor was listed — which the distro's older, non-SDCP egismoc driver passes on `1c7a:05a1`
- `install.sh` Step 3 uses the same check, so it no longer stops with "probably not needed" on `1c7a:05a1` laptops, where the distro's egismoc driver lists the reader but can't keep prints
- Fingerprint Manager: when Windows is installed on the laptop, a reminder at the bottom of the window to disable the fingerprint reader in Windows (Windows Hello deletes Linux fingerprints when it starts with the reader enabled), with the steps in its tooltip. Found from the UEFI boot entries and Windows' partitions, without a password; **Got it** hides it, *Menu → Remind me about Windows* brings it back
- Fingerprints enrolled with another driver (e.g. the distro's own egismoc driver before this fix, which saves non-SDCP prints) are recognised: the Fingerprint Manager marks them **Other driver** with a warning and a *Delete them* button, and right-click → *Delete and enrol again* deletes the old template from the sensor (freeing its slot) and starts enrolling. They used to show as *Gone from sensor*
- Boot check: no longer moves those fingerprints aside as "removed from the sensor" with a message blaming Windows; the login check says once which fingers were enrolled with another driver

## 1.3.5 — 2026-10-26

- Packages are only for a Samsung with the Galaxy Book's Egis reader (`1c7a:05a5` / `1c7a:05a1`): on other hardware the `.rpm` and `.deb` stop before installing anything, saying why (`FPRINT_SDCP_FORCE=1` installs anyway, e.g. for a system image), and pacman warns
- fprintd uses the fix's driver only while that reader is present: the drop-in checks each time fprintd starts, so on any other hardware (a moved disk, a forced install) fprintd keeps the distro libfprint and its drivers, and other fingerprint readers keep working
- Fingerprint Manager: without that reader, explains that the app is for the Galaxy Book's reader and how to remove the fix, instead of asking for a password and failing
- `install.sh`: the Samsung check also accepts `board_vendor`, like the packages
- Arch-based distros: releases have a `PKGBUILD` (with `fingerprint-fix-sdcp.install`) to build with `makepkg -si`, and no longer a ready-made `.pkg.tar.zst` — built on your laptop against Arch's current libraries, so an Arch library update can't break it between releases. It stops before building on hardware without the Galaxy Book's reader (`FPRINT_SDCP_FORCE=1` builds anyway)
- Fingerprint Manager on Arch-based distros: **Download** fetches the new release's `PKGBUILD` into `~/Downloads/fingerprint-fix-sdcp-<version>/` and gives the `makepkg -si` command. Managers from 1.3.4 and earlier don't find a package in the new release and point to the release page instead

## 1.3.4 — 2026-10-26

- Fingerprint Manager: the hints on both tabs sit in a rounded card like the one above, so their text lines up; on the Sensor tab the slot count, bar and key share it

## 1.3.3 — 2026-10-26

- Fingerprint Manager: the sensor line is labelled — *Sensor · Serial · Driver commit*, with the version at the end
- Fingerprint Manager: clearer hints under the tabs — *Test: double-click · Enrol: click a grey finger · More: right-click*, and on the Sensor tab what green, grey, *Removed here* and dashed mean
- Fingerprint Manager: the fingerprint switch says what it covers on this system — *login, the lock screen and sudo* (GNOME, Mint), *the lock screen and sudo* (KDE, whose login screen can't take fingerprints), or *sudo and admin prompts* (Arch-based); the tooltip has the details
- Fingerprint Manager: shorter Update and Downloaded dialogs — the file to download, then what *Open folder* does and the install command (shown in a fixed-width font); *Open folder* is the default

## 1.3.2 — 2026-10-26

- Fingerprint Manager on Arch: when the fix was installed with `install.sh`, the install command after **Download** removes that copy first (pacman refused to install over its files), keeping fingerprints and fingerprint login
- `install.sh`: the Fingerprint Manager's icon goes in `/usr/share/icons` like its menu entry, so Cinnamon's menu shows it straight away (it didn't notice an icon added under `/usr/local/share/icons` until Cinnamon restarted); the old `/usr/local` copy is removed

## 1.3.1 — 2026-10-26

- Moving from an `install.sh` copy to the `.rpm` or `.deb`: the Manager's icon is no longer shown as a broken image (the old copy's icon cache in `/usr/local` is refreshed — by the package for copies installed before 1.3.1, and by their own cleanup from 1.3.1 on)
## 1.3.0 — 2026-10-26

- `install.sh` no longer looks for or migrates the old `fingerprint-fix` (nobody has it installed); its steps are renumbered
- Fingerprint Manager: notices when a new version is installed while it is open — from a software centre, `dnf` / `apt` / `pacman` or `install.sh` — and offers **Restart**; the download dialog says the file can also be installed by opening it
- Fingerprint Manager: after a download, **Open folder** and **Quit Manager** copy the install command and close the Manager, ready for the new version to be installed; Open folder brings an already open (or minimised) file manager to the front
- Fingerprint Manager: the *Update* button stands out more, with a red ring and a soft glow

## 1.2.1 — 2026-10-26

- README: Credits link to Abdallah Alkanani's libfprint-egismoc-sdcp; "Version built" describes the pinned `DRIVER` commit (it still described building the fork's newest commit)
- Fingerprint Manager and the login notification no longer use GitHub's API, which allows only 60 requests an hour per internet connection without a login (a used-up limit hid new releases). The newest version comes from the releases page, and Download finds and checks the package with the `SHA256SUMS` file now attached to each release

## 1.2.0 — 2026-10-26

- `uninstall.sh` always keeps enrolled fingerprints; it no longer offers to delete them (an accidental *y* also wiped the templates on the sensor). Delete fingers in the Fingerprint Manager instead
- `.deb`: removing the package and installing it again turns the boot check and login check back on
- README: installing and removing the packages comes first; `install.sh` for other distros and testing
- Fingerprint Manager: checks for a new version each time it starts (instead of at most once a day). *Update* offers **Download**, which saves the package for this distro and release in Downloads, checks it against GitHub's checksum and shows the command to install it, and **View on GitHub**

## 1.1.2 — 2026-10-26

**Driver:** unchanged, libfprint-egismoc-sdcp `3b0ee1f`.

### Releases

- Packages are built and the GitHub release is made automatically when a version tag is pushed
- Fedora packages build again (they needed `gcc-c++`)
- Arch: no separate debug package in the downloads
- Galaxy Book 4 with the `1c7a:05a1` sensor confirmed working (firmware 9050.1.2.33) on Zorin OS 18.1 (Ubuntu 24.04 base)

### Packages

- `.rpm` (Fedora 44 / 45), `.deb` (Ubuntu 24.04 / 26.04 and Mint, Debian 13 and MX) and Arch, installed under `/usr` — one per distro release, built and attached to each GitHub release automatically, with a PKGBUILD for building from source (`packaging/README.md`)
- Scripts and units that `install.sh` used to write inline are now real files in `packaging/files/`, shared by `install.sh` and the packages; their paths are in `lib/fixpaths.sh`. `install.sh` writes the same files as before
- The Manager, its helper and the export / import tools find the fix whether it was installed by `install.sh` or as a package

### Notifications

- New releases: at login, one notification per newer release on GitHub; in the Fingerprint Manager, an *Update* button with how to update for the way the fix was installed. One check a day shared by both (`lib/update_check.py`); menu → *Check for new versions* turns both off
- Hints at login, once each, with an *Open Fingerprint Manager* button: enrol a finger (none enrolled yet), or turn on fingerprint login (fingers enrolled but login still asks for the password). The packages show them right after installing too

### Fingerprint Manager and tools

- Larger, clearer text in the top card and tips; a › before right-click menu options; more right-click options, and a right-click menu on the Sensor tab
- The Sensor tab recognises templates of fingers removed on this install (shown as that finger, *Removed here*, with *Restore*), and the Sensor list uses the same wording for unknown templates as the cards
- When administrator access is refused, it says so and offers to try again or close
- Import adds what's missing: fingers you already have are kept and only the missing ones are imported (`--replace` still replaces all); fingers no longer on the sensor are left out instead of refusing the whole file; `--fingers` imports only some. The Manager asks *add the missing ones* or *replace all*, and offers on start-up to import fingers from `~/fingerprint-export.tgz` that this install lacks (once per export file)

### Fingerprint login

- Arch: admin dialogs (pkexec, graphical password prompts) take a typed password after at most 10 seconds instead of 30 (`arch-pam.sh`: polkit-1 gets `timeout=10`; package upgrades update existing lines)
- Fingerprint login check: commented-out `pam_fprintd` lines no longer count as enabled (Arch status and enable, Debian status)

## 1.0.0 — 2026-10-25

First release as its own repository (previously `extras/fingerprint-fix-sdcp` in Samsung Galaxy Book Fixes).

**Driver:** libfprint-egismoc-sdcp `3b0ee1f` (25 October 2026), which includes the SDCP key-derivation fix for OpenSSL 3.0/3.1 (Ubuntu 24.04 and its derivatives, e.g. Linux Mint 22).

- Builds only the egismoc SDCP driver and points fprintd at it; the distro's libfprint is not replaced
- Each release builds one tested driver commit (`DRIVER`); `VERSION` and the driver commit are recorded at install and shown in the Fingerprint Manager
- Galaxy Book Fingerprint Manager: ten-finger view, test / enrol / remove with right-click menu and Undo, sensor view (optional), export / import, fingerprint login on/off
- Monitor and boot-time check that notice when the sensor loses a fingerprint (e.g. after booting Windows)
- Sharing one enrolment between several Linux installs (export / import)
- Tested on a Galaxy Book 5 Pro 14" (940XHA, `1c7a:05a5`): Fedora 45, Ubuntu 26.04, Linux Mint 22.3 and 27 (beta), MX Linux, CachyOS
