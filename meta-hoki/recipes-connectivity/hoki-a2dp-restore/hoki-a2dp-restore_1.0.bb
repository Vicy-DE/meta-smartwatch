SUMMARY = "Bring Bluetooth headphones back to music after a failed start"
DESCRIPTION = "When starting the A2DP stream fails, PulseAudio falls back to \
the hands-free profile and stays there. Reconnect A2DP and switch back while \
nothing records."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://hoki-a2dp-restore \
           file://hoki-a2dp-restore.service"

S = "${UNPACKDIR}"

COMPATIBLE_MACHINE = "hoki"
PACKAGE_ARCH = "${MACHINE_ARCH}"

do_install() {
    install -D -m 0755 ${S}/hoki-a2dp-restore ${D}${libexecdir}/hoki-a2dp-restore
    install -D -m 0644 ${S}/hoki-a2dp-restore.service ${D}${systemd_user_unitdir}/hoki-a2dp-restore.service
    install -d ${D}${systemd_user_unitdir}/default.target.wants
    ln -s ../hoki-a2dp-restore.service ${D}${systemd_user_unitdir}/default.target.wants/hoki-a2dp-restore.service
}

FILES:${PN} += "${systemd_user_unitdir}"

RDEPENDS:${PN} = "dbus-tools pulseaudio-server"
