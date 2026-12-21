FILESEXTRAPATHS:prepend:hoki := "${THISDIR}/${PN}:"
COMPATIBLE_MACHINE:hoki = "hoki"
SRC_URI:append:hoki = " file://init.machine.sh file://charger-mode.conf"

do_install:append:hoki() {
    install -m 0755 ${UNPACKDIR}/init.machine.sh ${D}/init.machine
    install -Dm 0644 ${UNPACKDIR}/charger-mode.conf ${D}${sysconfdir}/charger-mode.conf
}

RDEPENDS:${PN}:append:hoki = " msm-fb-refresher"

FILES:${PN}:append:hoki = " /init.machine"

