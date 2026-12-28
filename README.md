# Ubuntu에서 Magic Trackpad와 키보드를 맥처럼 쓰기

Ubuntu 24.04 (GNOME 46, Wayland)에서 아래를 설정하는 스크립트 모음.

| 기능 | 방법 |
|---|---|
| 세 손가락 드래그 | [lmr97/linux-3-finger-drag](https://github.com/lmr97/linux-3-finger-drag)를 시스템 서비스로 자동 실행 |
| 네 손가락 위아래 = 미션 컨트롤, 좌우 = 데스크탑 이동 | GNOME 확장 Touchpad Gesture Customization |
| 탭 클릭, 탭 드래그 | GNOME 설정 |
| Caps Lock = 한/영 | udev hwdb로 키 코드 변경 |
| Alt 자리 = Command (터미널 포함) | [Toshy](https://github.com/RedBearAK/toshy) |

## 확인한 환경

- Ubuntu 24.04.5, GNOME Shell 46, Wayland, 커널 7.0, NVIDIA 드라이버 595
- Apple Magic Trackpad (USB-C, `05ac:0324`), 유선 연결
- 키보드 AK68 DualDial 2.4G (`36b0:3002`)

다른 환경에서는 확인하지 않았다. 특히 블루투스 연결, 다른 트랙패드 모델, 다른 GNOME 버전은 값이 달라질 수 있다.

## 설치 순서

먼저 `ibus-hangul`과 Rust(`cargo`)가 있어야 한다.

```bash
sudo apt install ibus-hangul git build-essential
```

1. 제스처 (sudo 없이). Wayland 세션이 아니면 재부팅 후 한 번 더 실행한다.

   ```bash
   bash setup-gestures.sh
   ```

2. 세 손가락 드래그

   ```bash
   sudo bash install-drag.sh
   ```

3. Caps Lock 한/영 (AK68 키보드 전용, 아래 참고)

   ```bash
   sudo bash install-capslock-hangul.sh
   ```

4. Toshy. `sudo` 없이, conda 환경은 끄고 실행한다. 끝나면 재부팅.

   ```bash
   git clone https://github.com/RedBearAK/toshy ~/toshy
   cd ~/toshy && ./setup_toshy.py install
   ```

## 다른 기기에 맞추기

- **다른 키보드**: `install-capslock-hangul.sh`의 `b0003v36B0p3002`를 바꾼다. 값은
  `cat /sys/class/input/eventN/device/modalias` 앞부분에서 확인한다. 모든 USB 키보드에 적용하려면 `evdev:input:b0003*`.
- **다른 트랙패드**: `61-magic-trackpad-3fd.rules`의 `ID_VENDOR_ID`, `ID_MODEL_ID`, `ID_USB_INTERFACE_NUM`을
  `udevadm info /dev/input/eventN` 값으로 바꾼다. Magic Trackpad는 입력 장치가 두 개로 잡히는데,
  멀티터치 입력은 인터페이스 `01`에서 들어온다.

## 되돌리기

```bash
sudo bash uninstall-drag.sh
sudo bash install-capslock-hangul.sh undo
cd ~/toshy && ./setup_toshy.py uninstall
```

## 알아둘 점

- 드래그 프로그램은 `ae22def` 버전으로 고정해 빌드한다. 이 버전에서만 동작을 확인했다.
- 드래그 서비스는 root로 실행된다. 사용자 계정을 `input` 그룹에 넣지 않기 위해서다.
- 세 손가락 쓸기 제스처는 드래그와 겹치므로 비워 둔다.
- `3fd-config.json`의 `dragEndDelay`(800ms)는 손을 뗀 뒤 드래그를 유지하는 시간이다. 설치 후에는 `/etc/linux-3-finger-drag/3fd-config.json`에서 바꾼다.
- Toshy를 쓰면 터미널에서 Alt+C는 복사이고, 실행 중단은 실제 Ctrl+C다.
- `3fd-config.json`은 linux-3-finger-drag(MIT, Martin Reid)의 기본 설정 파일에서 `dragEndDelay`만 바꾼 것이다.
- 드래그가 안 될 때는 `sudo bash diagnose-drag.sh`로 입력 기록을 남길 수 있다. 아무것도 바꾸지 않는다.
