# Per-output media volume, enabled in default.pa with device_volume=true.
FILESEXTRAPATHS:prepend:hoki := "${THISDIR}/pulseaudio-modules-nemo:"
SRC_URI:append:hoki = " file://0003-mainvolume-Add-device_volume-to-make-the-media-volum.patch"
