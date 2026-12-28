#!/bin/bash
# install-drag.sh 가 설치한 것을 모두 되돌린다.
# 실행: sudo bash ~/linux-3-finger-drag/local-setup/uninstall-drag.sh
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "sudo 로 실행하세요."; exit 1; }
systemctl disable --now three-finger-drag.service
rm -f /etc/systemd/system/three-finger-drag.service \
      /etc/udev/rules.d/61-magic-trackpad-3fd.rules \
      /etc/modules-load.d/uinput.conf \
      /usr/local/bin/linux-3-finger-drag
rm -rf /etc/linux-3-finger-drag
systemctl daemon-reload
udevadm control --reload
udevadm trigger --action=change --subsystem-match=input --property-match=ID_MODEL_ID=0324
echo "되돌렸습니다."
