SUMMARY = "Turn the hoki crown on and off with the display"
DESCRIPTION = "Follows mce's display state and enables the rotation events of \
the crown only while the display is on, as the stock power HAL does."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://hoki-crown-sync \
           file://hoki-crown-sync.service"

S = "${UNPACKDIR}"

inherit systemd

COMPATIBLE_MACHINE = "hoki"
PACKAGE_ARCH = "${MACHINE_ARCH}"

SYSTEMD_SERVICE:${PN} = "hoki-crown-sync.service"

do_install() {
    install -D -m 0755 ${S}/hoki-crown-sync ${D}${libexecdir}/hoki-crown-sync
    install -D -m 0644 ${S}/hoki-crown-sync.service ${D}${systemd_system_unitdir}/hoki-crown-sync.service
}

RDEPENDS:${PN} = "dbus-tools"
