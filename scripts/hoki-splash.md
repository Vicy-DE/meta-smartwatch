# Dark Fossil boot logo for Hoki

[`hoki-splash.sh`](hoki-splash.sh) copies the dark Fossil logo from slot 9
over the unlocked-device warning in slot 0 and the colorful boot graphic in
slot 8. **This hides the visual warning that the bootloader is unlocked.**
The bootloader stays unlocked and the boot delay stays the same. The script
leaves the later AsteroidOS animation alone.

The script supports the 16 MiB stock splash image tested on two Fossil Gen 6
(`hoki`) watches. It uses artwork already on the watch. No firmware download
or build is needed.

## Run on a watch

Start in the repository root with the watch running AsteroidOS. Use a root
shell and keep the watch powered during writes. Run `check` first. It reads
the partition and reports the current logo. Running `apply` again on a
watch that already has the dark logo skips the write.

### USB with ADB

Choose the serial from `adb devices`. Run the following in a terminal on
the computer, replacing `SERIAL` with that serial.

```sh
adb -s SERIAL push -Z scripts/hoki-splash.sh /run/hoki-splash.sh
adb -s SERIAL shell sh /run/hoki-splash.sh check
adb -s SERIAL shell sh /run/hoki-splash.sh apply
adb -s SERIAL pull /home/hoki-splash-stock.img ./SERIAL-splash-stock.img
sha256sum ./SERIAL-splash-stock.img
```

### Wi-Fi with SSH

Replace `WATCH` with the watch's address. The backup path is on the watch.

```sh
ssh root@WATCH 'sh -s -- check' < scripts/hoki-splash.sh
ssh root@WATCH 'sh -s -- apply' < scripts/hoki-splash.sh
(set -C; ssh root@WATCH 'cat /home/hoki-splash-stock.img' > ./WATCH-splash-stock.img)
sha256sum ./WATCH-splash-stock.img
```

On the first application, the script saves the stock partition in
`/home/hoki-splash-stock.img`. It verifies the backup and the staged image
before writing only slots 0 and 8. A full partition readback must match the
expected SHA-256. Keep a verified copy of the stock backup off the watch.
Reboot manually after the script prints `Verified splash`.

## Restore the original graphics

Use the same connection and replace `apply` with `restore`. After a reboot,
upload the script again if using ADB. If the stock backup is elsewhere on
the watch, supply its path, for example `restore /home/original.img`. If the
watch was modified before you used this script, copy your original dump
back to the watch first. The dark image cannot supply the original slots.
Restore can repair an interrupted write only when substituting the original
two slots gives the exact stock image.

## Build and verify offline

On Linux, use a full stock partition dump and a new output path. This
command leaves the original file alone and requires no connected watch.

```sh
scripts/hoki-splash.sh build stock.img dark.img
sha256sum stock.img dark.img
```

Expected SHA-256 values

```text
f915ddf37b1124db86bf2a2ddc55dfb6fc1c2e5cb39e8f2eca838cec7abaab58  stock.img
1dff5a5a1ab74a6879ae675609ef293cac46ce5410a8ab79a59fb4f4381e254e  dark.img
```
