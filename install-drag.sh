#!/bin/bash
# 세 손가락 드래그를 부팅할 때 자동으로 켜지게 설치한다.
# 실행: sudo bash install-drag.sh
#
# 드래그 프로그램(lmr97/linux-3-finger-drag)이 빌드돼 있지 않으면
# 아래 고정된 버전을 내려받아 빌드한다 (Rust의 cargo 필요).
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "sudo 로 실행하세요."; exit 1; }
[ -n "${SUDO_USER:-}" ] || { echo "root 로그인이 아니라 sudo 로 실행하세요."; exit 1; }

UPSTREAM=https://github.com/lmr97/linux-3-finger-drag
PINNED=ae22defe47156e13476f08dce6cd98e5aaa49227   # 동작을 확인한 버전

here="$(cd "$(dirname "$0")" && pwd)"
user_home="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
src="${THREE_FD_SRC:-$user_home/linux-3-finger-drag}"
bin="$src/target/release/linux-3-finger-drag"

if [ ! -x "$bin" ]; then
    echo "드래그 프로그램을 내려받아 빌드합니다: $src"
    sudo -u "$SUDO_USER" -H bash -c "
        set -e
        export PATH=\"\$HOME/.cargo/bin:\$PATH\"
        command -v cargo >/dev/null || { echo 'cargo 가 없습니다. https://rustup.rs 로 Rust 를 먼저 설치하세요.'; exit 1; }
        [ -d '$src/.git' ] || git clone '$UPSTREAM' '$src'
        cd '$src' && git checkout --quiet '$PINNED' && cargo build --release
    "
fi

install -o root -g root -m 755 "$bin" /usr/local/bin/linux-3-finger-drag
install -d /etc/linux-3-finger-drag
[ -e /etc/linux-3-finger-drag/3fd-config.json ] || install -m 644 "$here/3fd-config.json" /etc/linux-3-finger-drag/3fd-config.json
install -m 644 "$here/three-finger-drag.service" /etc/systemd/system/three-finger-drag.service
install -m 644 "$here/61-magic-trackpad-3fd.rules" /etc/udev/rules.d/61-magic-trackpad-3fd.rules
echo uinput > /etc/modules-load.d/uinput.conf

udevadm control --reload
udevadm trigger --action=change --subsystem-match=input --property-match=ID_MODEL_ID=0324
udevadm settle
systemctl daemon-reload
systemctl enable three-finger-drag.service
systemctl restart three-finger-drag.service
sleep 1
ls -l /dev/input/magic-trackpad || echo "트랙패드가 꽂혀 있지 않습니다. 꽂으면 자동으로 켜집니다."
systemctl --no-pager --lines=5 status three-finger-drag.service || true
