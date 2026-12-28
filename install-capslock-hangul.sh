#!/bin/bash
# AK68 키보드의 Caps Lock 을 한/영 키로 바꾼다.
# 실행:     sudo bash ~/linux-3-finger-drag/local-setup/install-capslock-hangul.sh
# 되돌리기: sudo bash ~/linux-3-finger-drag/local-setup/install-capslock-hangul.sh undo
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "sudo 로 실행하세요."; exit 1; }
f=/etc/udev/hwdb.d/90-capslock-hangeul.hwdb

if [ "${1:-}" = undo ]; then
    rm -f "$f"
    echo "되돌렸습니다."
else
    install -d /etc/udev/hwdb.d
    # 36B0:3002 = AK68 DualDial 2.4G, 70039 = USB 키보드의 Caps Lock
    cat > "$f" <<'EOF'
evdev:input:b0003v36B0p3002*
 KEYBOARD_KEY_70039=hangeul
EOF
    echo "설치했습니다: $f"
fi
systemd-hwdb update
udevadm trigger --action=change --subsystem-match=input --property-match=ID_VENDOR_ID=36b0
udevadm settle
