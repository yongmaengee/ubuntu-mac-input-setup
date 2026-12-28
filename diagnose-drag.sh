#!/bin/bash
# 세 손가락 드래그가 안 될 때 원인을 기록한다. 아무것도 바꾸지 않는다.
# 실행: sudo bash diagnose-drag.sh   -> 안내가 나오면 12초 동안 세 손가락 드래그를 몇 번 시도
set -uo pipefail
[ "$(id -u)" -eq 0 ] || { echo "sudo 로 실행하세요."; exit 1; }
out="$(cd "$(dirname "$0")" && pwd)/diag.log"
{
  date
  echo "== service"; systemctl --no-pager --lines=0 status three-finger-drag.service
  echo "== devices"; libinput list-devices | grep -E -A3 '^Device:.*(Trackpad|trackpad)'
  echo "== events (12s)"
} > "$out" 2>&1
echo ">>> 지금부터 12초 동안 창 제목 표시줄에서 세 손가락 드래그를 몇 번 해보세요."
timeout 12 libinput debug-events 2>&1 | grep -v -E 'KEYBOARD_KEY' | cut -c1-110 >> "$out"
{ echo "== journal"; journalctl -u three-finger-drag.service --since "-2min" --no-pager | cut -c45-220; } >> "$out" 2>&1
chown "${SUDO_USER:-root}" "$out"
echo ">>> 끝. 기록: $out"
