#!/bin/bash
set -euo pipefail
packages=(kmod-i40e kmod-mt7925e kmod-mt7925-firmware ppp-mod-pppoe
          luci-theme-footstrap luci-mod-dashboard luci-app-temp-status
          kmod-video-uvc kmod-usb-audio kmod-usb-hid go2rtc v4l-utils ustreamer luci-app-ustreamer)
case "$1" in
config)
    missing=0
    for pkg in "${packages[@]}"; do
        grep -Fxq "CONFIG_PACKAGE_$pkg=y" .config || { echo "::error::Missing $pkg after defconfig"; missing=1; }
    done
    exit "$missing"
    ;;
release)
    target=bin/targets/x86/64
    image=openwrt-x86-64-generic-squashfs-combined-efi.img.gz
    test -s "$target/$image"
    ;;
*) exit 2 ;;
esac
