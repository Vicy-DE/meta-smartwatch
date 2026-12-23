require recipes-kernel/linux/linux-yocto.inc
inherit gettext

SECTION = "kernel"
SUMMARY = "Android kernel for the Fossil Gen 6 platform"
HOMEPAGE = "https://github.com/fossil-engineering/"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=d7810fab7487fb0aad327b76f1be7cd7"
COMPATIBLE_MACHINE = "hoki"

# Use an older version of gcc (gcc >= 13 doesn't boot.)
inherit kernel-gcc8

SRC_URI = "git://github.com/fossil-engineering/kernel-msm-fossil-cw;branch=fossil-android-msm-hoki-lw1.2-4.14;protocol=https \
           file://defconfig \
           file://img_info \
           file://0001-dts-Add-hoki-device-trees.patch \
           file://0002-mmc-Fix-embedded_sdio_data-duplicate-definition.patch \
           file://0003-video-fbdev-msm-Provide-mdss_dsi_switch_page.patch \
           file://0004-usb-hcd-Handle-when-host-mode-isn-t-available.patch \
           file://0005-initramfs-Don-t-skip-initramfs.patch \
           file://0006-ARM-8933-1-replace-Sun-Solaris-style-flag-on-section.patch \
           file://0007-soc-qcom-bg-rsb-Re-enable-wheel-events-after-system-.patch \
           file://0008-soc-qcom-bg-rsb-Do-not-report-the-wheel-enabled-when.patch \
           file://0009-soc-qcom-bg-rsb-Bound-the-response-copy-and-publish-.patch \
           file://0010-ALSA-pcm-Only-remove-an-active-pm_qos-request-in-hw_.patch \
           file://0011-Input-evdev-Keep-the-system-awake-until-queued-event.patch \
           file://0012-Input-evdev-Hold-wakeup-events-for-up-to-five-second.patch \
           file://0013-nl80211-Accept-WPA-version-3-in-connect-requests.patch \
           "

SRCREV = "c0b4c201f2d5a641defe19958a9b4c16f40d866b"
LINUX_VERSION ?= "4.14.206"
LINUX_VERSION_EXTENSION = ""
PE = "1"
PV = "${LINUX_VERSION}+git${SRCPV}"

do_configure:prepend() {
    install -m 644 -D ${UNPACKDIR}/defconfig ${WORKDIR}/defconfig
}

do_install:append() {
    rm -rf ${D}/usr/src/usr/

    # The ..install.cmd contains references to TMPDIR
    find ${D}/usr/src/ -name ..install.cmd | xargs rm -f
}

inherit mkboot old-kernel-gcc-hdrs
