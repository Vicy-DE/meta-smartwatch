FILESEXTRAPATHS:prepend:hoki := "${THISDIR}/${PN}:"
SRC_URI:append:hoki = " file://gps_xtra.ini"

do_install:append:hoki() {
    install -d ${D}${sysconfdir}
    install -m 0644 ${UNPACKDIR}/gps_xtra.ini ${D}${sysconfdir}/gps_xtra.ini
}

FILES:${PN}:append:hoki = " ${sysconfdir}/gps_xtra.ini"
