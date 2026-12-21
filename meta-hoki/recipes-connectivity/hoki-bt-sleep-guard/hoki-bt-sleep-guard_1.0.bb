SUMMARY = "Gets the hoki WCNSS back to sleep when it stops sleeping"
DESCRIPTION = "Watches the sleep counter of the WCNSS. When the chip has \
stopped sleeping, which keeps the SoC out of its deepest sleep state, it \
sends the Bluetooth state to the WLAN firmware again and, if that does not \
help and Bluetooth is unused, restarts the Bluetooth controller."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://hoki-bt-sleep-guard \
           file://hoki-bt-sleep-guard.service"

S = "${UNPACKDIR}"

inherit systemd

COMPATIBLE_MACHINE = "hoki"
PACKAGE_ARCH = "${MACHINE_ARCH}"

SYSTEMD_SERVICE:${PN} = "hoki-bt-sleep-guard.service"

do_install() {
    install -D -m 0755 ${S}/hoki-bt-sleep-guard ${D}${libexecdir}/hoki-bt-sleep-guard
    install -D -m 0644 ${S}/hoki-bt-sleep-guard.service ${D}${systemd_system_unitdir}/hoki-bt-sleep-guard.service
}

RDEPENDS:${PN} = "bluez5"
