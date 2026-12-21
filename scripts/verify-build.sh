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
    mkdir -p release-info
    cp "$target"/*.manifest "$target"/{config,feeds,version}.buildinfo release-info/
    (cd "$target" && sha256sum -- *.img.gz) > release-info/sha256sums
    for dir in . feeds/* package/* feeds/packages/lang/golang; do
        [ -d "$dir/.git" ] || continue
        rev=$(git -C "$dir" rev-parse HEAD)
        printf '%s %s\n' "$rev" "$dir"
    done > release-info/source-revisions.txt
    ;;
*) exit 2 ;;
esac
