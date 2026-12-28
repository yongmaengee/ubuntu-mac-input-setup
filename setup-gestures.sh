#!/bin/bash
# 탭 클릭, Wayland 로그인, 네 손가락 제스처를 설정한다. (이 계정에만 적용)
# 실행: bash setup-gestures.sh      <- sudo 없이
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "sudo 없이 실행하세요."; exit 1; }

EXT=touchpad-gesture-customization@coooolapps.com
SCHEMA=org.gnome.shell.extensions.touchpad-gesture-customization
sch="$HOME/.local/share/gnome-shell/extensions/$EXT/schemas"

# 1. 탭 클릭 / 탭 드래그
gsettings set org.gnome.desktop.peripherals.touchpad tap-to-click true
gsettings set org.gnome.desktop.peripherals.touchpad tap-and-drag true

# 2. 다음 로그인부터 Wayland 세션 사용 (제스처 확장은 Wayland 에서만 동작)
if [ -e /usr/share/wayland-sessions/ubuntu-wayland.desktop ]; then
    busctl call org.freedesktop.Accounts "/org/freedesktop/Accounts/User$(id -u)" \
        org.freedesktop.Accounts.User SetSession s ubuntu-wayland
fi
if [ "${XDG_SESSION_TYPE:-}" != wayland ]; then
    echo "지금은 Wayland 세션이 아닙니다. 재부팅(또는 다시 로그인)한 뒤 이 스크립트를 한 번 더 실행하세요."
    exit 0
fi

# 3. 제스처 확장 설치 (화면에 뜨는 창에서 '설치'를 눌러야 함)
if [ ! -d "$sch" ]; then
    gdbus call --session --dest org.gnome.Shell.Extensions \
        --object-path /org/gnome/Shell/Extensions \
        --method org.gnome.Shell.Extensions.InstallRemoteExtension "$EXT"
    for _ in $(seq 30); do [ -d "$sch" ] && break; sleep 1; done
    [ -d "$sch" ] || { echo "확장이 설치되지 않았습니다. 설치 창에서 '설치'를 누른 뒤 다시 실행하세요."; exit 1; }
fi
gnome-extensions enable "$EXT" || true

# 4. 네 손가락 = 미션 컨트롤 / 데스크탑 이동, 세 손가락 쓸기 = 비움(드래그 전용)
g() { gsettings --schemadir "$sch" set "$SCHEMA" "$1" "$2"; }
g vertical-swipe-4-fingers-gesture   OVERVIEW_NAVIGATION
g horizontal-swipe-4-fingers-gesture WORKSPACE_SWITCHING
g vertical-swipe-3-fingers-gesture   NONE
g horizontal-swipe-3-fingers-gesture NONE
echo "제스처 설정 완료."
