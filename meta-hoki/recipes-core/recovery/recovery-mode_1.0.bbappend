FILESEXTRAPATHS:prepend:hoki := "${THISDIR}/${PN}:"
COMPATIBLE_MACHINE:hoki = "hoki"
SRC_URI:append:hoki = " file://recovery.conf"

do_install:append:hoki() {
    install -Dm 0644 ${UNPACKDIR}/recovery.conf ${D}${sysconfdir}/recovery.conf
}

RDEPENDS:${PN}:append:hoki = " kernel-module-wlan"
