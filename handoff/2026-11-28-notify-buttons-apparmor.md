# Notification buttons where AppArmor confines notify-send

Claude · 2026-11-28

## What changed
- `lib/notify-update.sh` and `lib/notify-open-manager.sh`: `notify-dbus.py` (straight over D-Bus) is used on every desktop but Budgie, not just GNOME. The `default` action (clicking the notification) and its line in the text stay GNOME-only (`$gnome`).
- If `notify-dbus.py` can't show it (exit 2), desktops other than GNOME try `notify-send --action` before the plain notification; GNOME goes straight to the plain one, as before.
- Comments in `lib/notify-dbus.py`, PLAN.md (the notification helpers row), CHANGELOG.

## Why
- David, Mint 27 (Cinnamon 6.8.4, libnotify 0.8.8): the 2.15.2 notification and the reinstall notice had no buttons. Cinnamon's `GetCapabilities` lists `actions`. The journal has `apparmor="DENIED" operation="dbus_method_call" … member="GetCapabilities" mask="send" label="notify-send" peer_label="unconfined"` for every notification.
- Ubuntu 26.04 ships an AppArmor profile for `notify-send`. With the capabilities call denied, it says *Actions are not supported* and drops the buttons. That is very likely the same cause as the Ubuntu 26.04 GNOME problem (October) that `notify-dbus.py` was written for.
- `python3` isn't confined, so `notify-dbus.py`'s `Notify` call works.

## Tested
- A stand-in notification server (Gio, on a private `dbus-run-session` bus) that records `Notify` calls and presses buttons, with `XDG_CURRENT_DESKTOP` set:
  - X-Cinnamon: buttons without `default`, first line only, What's new opens the page and the notification is shown again, `notify-send` never used.
  - `ubuntu:GNOME`: `default` and the click line are there, as before.
  - The reinstall notice shows all of its text and "See the release".
  - The open-manager notice opens the Manager on X-Cinnamon (button) and GNOME (click).
  - With no server (D-Bus fails): X-Cinnamon falls back to `notify-send --action`, GNOME to the plain notification with the link.
- `bash -n`, `shellcheck -S warning`.
- Not tested: a real desktop. To test: Mint 27 Cinnamon (the case), and that KDE (Fedora, CachyOS) and Xfce (MX) still show their buttons now that they also go through `notify-dbus.py`.

## For the next person
- galaxybook-fan's `notify-update.sh` got the same change (keep them in step).
- A notification is drawn by the installed version's scripts, so the fix shows from the release after the one that brings it.
