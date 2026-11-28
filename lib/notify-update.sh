#!/bin/bash
# =============================================================================
# fingerprint-fix-sdcp — "a new release is available" notification
# =============================================================================
#   notify-update.sh TITLE MESSAGE URL [VERSION]   (as the user, in their desktop)
#
# Buttons: "Update now" (when VERSION is given and the Fingerprint Manager was
# installed from a package, or the driver on its own: update_check.py
# --update-now opens a terminal that downloads, checks and installs both
# packages, as the Manager's Update does, or just the driver's) and
# "What's new" (URL: the release's page; then the notification is
# shown again, so "Update now" is still there). With buttons the text is just
# MESSAGE's first line ("You have X.Y.Z."); without them it's all of it, and
# the URL. Critical urgency, so it stays on screen until it's clicked or
# closed (Ubuntu's otherwise shrink away after a moment). Waits for that, so
# update_check.py starts it on its own with systemd-run.
# Shown by notify-dbus.py, straight over D-Bus, on every desktop but Budgie:
# on Ubuntu 26.04 and Mint 27 AppArmor stops notify-send asking the desktop
# what it supports, so it drops the buttons ("Actions are not supported"),
# although GNOME and Cinnamon show them. notify-send is the fallback. On
# GNOME, clicking the notification itself is "What's new" (its "default"
# action; only there, as other desktops can draw it as a button of its own),
# so a stray click never starts an install.
# Shipped in both packages (the driver's copy is used when only it is
# installed).
# NOTIFY_KIND=reinstall (update_check.py --release-check, after a release
# upgrade): "Reinstall now" (--reinstall-now: the same VERSION for the release
# the system is on now) and "See the release"; the whole MESSAGE is shown, and
# it isn't closed when the installed VERSION matches (it already does).
# =============================================================================
title="${1:?Usage: $0 TITLE MESSAGE URL [VERSION]}"; msg="${2:-}"; url="${3:-}"; version="${4:-}"
HERE="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
APPNAME="Samsung Galaxy Book Fixes"; ICON=galaxybook-fingerprint-manager
# By its file, not its name: after the Manager is removed and installed again,
# a running Plasma can show a blank icon for the name until it restarts. The theme's
# copy comes with the Manager; the driver's copy of this script has one beside
# it, for when only the driver is installed.
DBUS_ICON="$ICON"
for f in "/usr/share/icons/hicolor/scalable/apps/$ICON.svg" "$HERE/$ICON.svg"; do
    [[ -f "$f" ]] || continue
    DBUS_ICON="file://$f"
    ICON="$f"
    break
done
args=(-u critical -t 0 -a "$APPNAME" -i "$ICON")

# Told once: update_check.py passes where this user's notified-release is and
# the version announced. It's written the moment a notification has appeared
# (notify-send printed its ID, notify-dbus.py's Notify call returned one, or a
# plain notify-send worked), never before: if this is stopped first (logging
# out, say), or nothing can be shown, the next check tries again. Never over
# a newer version: an older release's notification shown again ("What's
# new"), or closing after a newer one was noted, would otherwise get the newer
# one announced twice. Stopped in the moment between appearing and being
# noted (up to 0.5 s; with a notify-send without --print-id, until it's
# closed), it's announced again at the next check: a rare second notification
# rather than a missed one. The same as galaxybook-fan's.
told_file="${NOTIFY_TOLD_FILE:-}"; told_version="${NOTIFY_TOLD_VERSION:-}"
told() {
    local have
    [[ -n "$told_file" && -n "$told_version" ]] || return 0
    have="$(tr -d '[:space:]' < "$told_file" 2>/dev/null)"
    if [[ -n "$have" && "$have" != "$told_version" \
            && "$(printf '%s\n%s\n' "$have" "$told_version" | sort -V | tail -1)" == "$have" ]]; then
        return 0
    fi
    mkdir -p "$(dirname "$told_file")" 2>/dev/null && echo "$told_version" > "$told_file"
}

# The buttons, as KEY=LABEL
kind="${NOTIFY_KIND:-update}"
if [[ "$kind" == reinstall ]]; then
    update_label="Reinstall now"; page_label="See the release"; update_arg=--reinstall-now
else
    update_label="Update now"; page_label="What's new"; update_arg=--update-now
fi
acts=()
if [[ -n "$version" && -f "$HERE/update_check.py" ]] \
        && python3 -I "$HERE/update_check.py" --can-update-now 2>/dev/null; then
    acts+=("update=$update_label")
fi
[[ -n "$url" ]] && acts+=("whatsnew=$page_label")

# notify-dbus.py on every desktop but Budgie (budgie:GNOME): on Ubuntu 26.04
# and Mint 27 AppArmor confines notify-send (0.8.8) and denies its
# GetCapabilities call (apparmor="DENIED" ... member="GetCapabilities"
# label="notify-send" in the journal), so it drops the buttons, on GNOME and
# Cinnamon alike (Mint 27, 28 Nov 2026). On GNOME (Ubuntu's is ubuntu:GNOME)
# a click on the notification is "What's new" too.
desk="${XDG_CURRENT_DESKTOP,,}"
gnome=0
[[ "$desk" == *gnome* && "$desk" != *budgie* ]] && gnome=1
dbus=0
if [[ "$desk" != *budgie* && -f "$HERE/notify-dbus.py" ]] \
        && command -v python3 >/dev/null 2>&1 && python3 -c 'import gi' 2>/dev/null; then
    dbus=1
fi

# Updated another way while it's on screen (the Manager's Update, a command,
# the files installed by hand): close it. VERSION is the announced version;
# the installed one is the VERSION file next to this lib/ folder.
watch="$HERE/../VERSION"; [[ -f "$watch" && "$kind" != reinstall ]] || watch=""
updated() {
    local have
    [[ -n "$version" && -n "$watch" ]] || return 1
    have="$(tr -d '[:space:]' < "$watch" 2>/dev/null)"
    [[ -n "$have" && "$(printf '%s\n%s\n' "$version" "$have" | sort -V | tail -1)" == "$have" ]]
}

# notify-send, closed once updated: --print-id gives its ID first (then the
# button, when one is pressed); every 2 s look at the installed version, and
# once it's the announced one ask the desktop to close that ID (most allow it
# for the same user; if not it simply stays). Prints the button pressed;
# returns non-zero if it was never shown (no ID). The same as galaxybook-fan's.
wait_notify_send() {
    local out pid id="" i=0 closed=0 rc
    if ! notify-send --help 2>&1 | grep -q -- '--print-id' || ! out="$(mktemp)"; then
        # Without --print-id it can't say when it appeared: told once it
        # returns (a button pressed or closed)
        notify-send "$@" 2>/dev/null || return
        told; return 0
    fi
    notify-send --print-id "$@" > "$out" 2>/dev/null &
    pid=$!
    while kill -0 "$pid" 2>/dev/null; do
        sleep 0.5                                   # a click is noticed at once...
        if [[ -z "$id" ]]; then                     # ...and the notification appearing
            id="$(head -1 "$out")"
            [[ "$id" =~ ^[0-9]+$ ]] && told
        fi
        (( ++i % 4 )) && continue                   # ...the version every 2 s
        if (( ! closed )) && [[ "$id" =~ ^[0-9]+$ ]] && updated; then
            gdbus call --session --dest org.freedesktop.Notifications \
                --object-path /org/freedesktop/Notifications \
                --method org.freedesktop.Notifications.CloseNotification "$id" >/dev/null 2>&1
            closed=1
        fi
    done
    wait "$pid" 2>/dev/null; rc=$?
    if [[ -z "$id" ]]; then
        id="$(head -1 "$out")"
        [[ "$id" =~ ^[0-9]+$ ]] && told
    fi
    sed -n '2p' "$out"                              # the button (after the ID)
    rm -f "$out"
    [[ "$id" =~ ^[0-9]+$ ]] || return $(( rc ? rc : 1 ))
    return 0
}

full="$msg"
plain() { notify-send "${args[@]}" "$title" "$full${url:+
$url}" && told; }

way=""
if (( dbus )) && (( ${#acts[@]} )); then
    way=dbus
    pairs=()
    for a in "${acts[@]}"; do pairs+=("${a%%=*}" "${a#*=}"); done
    (( gnome )) && [[ -n "$url" ]] && pairs+=(default "$page_label")
elif notify-send --help 2>&1 | grep -q -- '--action'; then
    way=notify-send
else
    plain
    exit 0
fi
(( ${#acts[@]} )) || { plain; exit 0; }
# notify-send's buttons: its way, and the fallback if D-Bus fails
opts=()
if notify-send --help 2>&1 | grep -q -- '--action'; then
    for a in "${acts[@]}"; do opts+=("--action=$a"); done
fi
# With buttons, only the first line ("You have X.Y.Z."): they do the rest.
# A reinstall's message is one paragraph, all of it needed.
if [[ "$kind" != reinstall ]]; then
    msg="${msg%%$'\n'*}"
    [[ $way == dbus ]] && (( gnome )) && [[ -n "$url" ]] && msg+=$'\n'"Click this notification to see what's new."
fi

# "What's new" shouldn't take "Update now" away: desktops close a
# notification when one of its buttons is pressed, so after opening the page
# show it again - a new one, a moment later so it pops up after the browser
# window (as galaxybook-fan does). "Update now" or closing it ends this.
for (( n = 0; n < 20; n++ )); do
    if [[ $way == dbus ]]; then
        choice=$(NOTIFY_WATCH_FILE="$watch" NOTIFY_WATCH_VERSION="$version" \
                 NOTIFY_SHOWN_FILE="$told_file" NOTIFY_SHOWN_TEXT="$told_version" \
                 python3 -I "$HERE/notify-dbus.py" 2 "$APPNAME" "$DBUS_ICON" "$title" "$msg" "${pairs[@]}")
        rc=$?
        if (( rc == 2 )); then
            # Couldn't show it that way: notify-send's buttons where it may
            # still draw them (not GNOME: notify-send drops them there),
            # else plainly, with the URL
            if (( ! gnome && ${#opts[@]} )); then
                way=notify-send; (( n-- )); continue
            fi
            plain; break
        fi
        [[ "$choice" == default ]] && choice=whatsnew
    else
        choice=$(wait_notify_send "${args[@]}" "${opts[@]}" "$title" "$msg")
        # couldn't show the first one with buttons: plainly, with the URL
        if (( $? != 0 && n == 0 )); then plain; break; fi
    fi
    case "${choice:-}" in
        update)
            # A terminal downloading and installing it (update_check.py
            # --install); if none starts, the release page instead. exec all
            # the way (this script, then update_check.py, become the
            # terminal): this runs in a systemd-run service, which stops
            # everything in it once its main process ends, so a terminal
            # left behind by a finished script was closed at once.
            exec python3 -I "$HERE/update_check.py" "$update_arg" "$version" "$url" ;;
        whatsnew)
            xdg-open "$url" >/dev/null 2>&1 &         # (not the browser's own messages)
            sleep 2 ;;
        *) break ;;                                   # closed, or updated another way
    esac
done
exit 0
