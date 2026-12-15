FILESEXTRAPATHS:prepend:hoki := "${THISDIR}/mce:"
SRC_URI:append:hoki = " file://60hoki-als.ini"

do_install:append:hoki() {
    install -m 0644 ${UNPACKDIR}/60hoki-als.ini ${D}${sysconfdir}/mce/
}
