FILESEXTRAPATHS:prepend:hoki := "${THISDIR}/${PN}:"
SRC_URI:append:hoki = " file://30-hoki.ini"

do_install:append:hoki() {
    install -m 0644 ${UNPACKDIR}/30-hoki.ini ${D}${sysconfdir}/usb-moded/30-hoki.ini
}
