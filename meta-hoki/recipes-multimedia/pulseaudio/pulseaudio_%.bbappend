FILESEXTRAPATHS:prepend:hoki := "${THISDIR}/pulseaudio:"
RDEPENDS:pulseaudio-server:append:hoki = " pulseaudio-module-intended-roles"
