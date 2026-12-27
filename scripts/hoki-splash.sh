#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Reuse the dark Fossil logo already in the Gen 6 (hoki) splash partition.
set -eu
umask 077

stock=f915ddf37b1124db86bf2a2ddc55dfb6fc1c2e5cb39e8f2eca838cec7abaab58
dark=1dff5a5a1ab74a6879ae675609ef293cac46ce5410a8ab79a59fb4f4381e254e
backup=/home/hoki-splash-stock.img

usage() {
    cat <<EOF
Run as root on an AsteroidOS hoki
  $0 check              Identify the installed splash (default)
  $0 apply [BACKUP]     Save the original, then use the dark Fossil logo
  $0 restore [BACKUP]   Restore the original warning and boot graphics
The default backup is $backup.

Build offline on Linux
  $0 build STOCK OUTPUT    Make a new image from a stock partition dump

This hides the unlocked-device warning. Bootloader state and delays stay unchanged.
EOF
}

fail() {
    echo "hoki-splash: $*" >&2
    exit 1
}

digest() {
    sum=$(sha256sum < "$1") || fail "Could not read $1"
    printf '%s\n' "${sum%% *}"
}

save_new() {
    [ ! -e "$2" ] && [ ! -L "$2" ] || fail "Refusing to overwrite $2"
    (set -C; cat "$1" > "$2") || fail "Could not save $2"
    [ "$(digest "$2")" = "$3" ] || fail "Verification failed for $2"
}

# Each SPLASH!! slot spans 1080 sectors (135 blocks of 4096 bytes),
# including its header and padding.
# Use a separate input so the source is never opened for writing.
copy_slot() {
    dd if="$1" of="$3" bs=4096 count=135 skip="$(($2 * 135))" \
        seek="$(($4 * 135))" conv=notrunc
}

build() {
    [ "$(digest "$1")" = "$stock" ] || fail "Unsupported stock image"
    cat "$1" > "$work/image"
    copy_slot "$1" 9 "$work/image" 0
    copy_slot "$1" 9 "$work/image" 8
    [ "$(digest "$work/image")" = "$dark" ] || fail "Generated image mismatch"
}

find_splash() {
    [ "$(id -u)" = 0 ] || fail "Run on the watch as root"
    grep -Fwq androidboot.hardware=hoki /proc/cmdline || fail "Expected a hoki"
    dev=$(readlink -f /dev/disk/by-partlabel/splash) || fail "No splash partition"
    sys=/sys/class/block/${dev##*/}
    [ -b "$dev" ] && grep -qx PARTNAME=splash "$sys/uevent" &&
        [ "$(cat "$sys/size")" = 32768 ] || fail "Unexpected splash partition"
}

# Parse the whole write sequence before starting it, including over SSH.
write_splash() {
    [ "$(digest "$dev")" = "$current" ] || fail "Splash changed during preparation"
    echo "Writing splash slots 0 and 8 on $dev"
    trap '' HUP INT TERM
    for slot in 0 8; do
        if ! copy_slot "$work/image" "$slot" "$dev" "$slot" 2>"$work/status"; then
            sync
            cat "$work/status" >&2
            fail "Write failed at slot $slot. Keep $backup for restore."
        fi
    done
    sync
    [ "$(digest "$dev")" = "$expected" ] || fail "Readback failed. Keep $backup for restore."
    echo "Verified splash ($expected). Reboot when ready."
}

action=${1:-check}
case "$action" in
    -h|--help) usage; exit 0 ;;
    build) [ "$#" -eq 3 ] && [ -f "$2" ] || fail "Expected build STOCK OUTPUT" ;;
    check) [ "$#" -le 1 ] || fail "check takes no arguments" ;;
    apply|restore)
        [ "$#" -le 2 ] || fail "Expected $action [BACKUP]"
        backup=${2:-$backup}
        ;;
    *) usage >&2; exit 1 ;;
esac

if [ "$action" != build ]; then
    find_splash
    current=$(digest "$dev")
    case "$current" in
        "$stock") echo "Stock Hoki splash" ;;
        "$dark") echo "Dark Fossil splash" ;;
        *) [ "$action" = restore ] || fail "Unknown splash image ($current)" ;;
    esac
    case "$action:$current" in
        check:*|apply:"$dark"|restore:"$stock") exit 0 ;;
    esac
fi

work=$(mktemp -d)
trap 'rm -f "$work/image" "$work/status"; rmdir "$work"' EXIT

case "$action" in
    build)
        build "$2"
        save_new "$work/image" "$3" "$dark"
        echo "Verified $3 ($dark)"
        exit 0
        ;;
    apply)
        if [ ! -e "$backup" ]; then
            save_new "$dev" "$backup" "$stock"
            sync
        fi
        [ -f "$backup" ] && [ ! -L "$backup" ] || fail "Expected a regular backup file"
        build "$backup"
        echo "Verified original backup at $backup"
        expected=$dark
        ;;
    restore)
        [ -f "$backup" ] && [ "$(digest "$backup")" = "$stock" ] ||
            fail "Missing or invalid stock backup at $backup"
        # Also allow recovery after a partial write, but only if replacing
        # these two slots produces the exact known stock partition.
        cat "$dev" > "$work/image"
        copy_slot "$backup" 0 "$work/image" 0
        copy_slot "$backup" 8 "$work/image" 8
        [ "$(digest "$work/image")" = "$stock" ] || fail "Unexpected data outside slots 0 and 8"
        expected=$stock
        ;;
esac

write_splash
