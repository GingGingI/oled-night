<p align="center"><img src="icon.png" alt="" width="96"></p>

# OLED Night

Mac에서 긴 작업을 돌릴 때 모니터 전원을 유지한 채 모든 화면을 검게 덮는 작은 macOS 앱입니다. OLED 모니터에 고정된 창이나 메뉴가 오래 표시되는 시간을 줄일 수 있습니다.

## 사용법

1. OLED Night를 열면 시작 창이 나타납니다. 이때는 전원 관리에 영향을 주지 않습니다.
2. **실행하기**를 클릭하거나 `Enter`를 누르면 화면이 검게 바뀌고 커서가 숨겨집니다. 실행 중에는 Mac과 디스플레이가 유휴 상태로 잠들지 않도록 macOS에 요청합니다.
3. `Esc`를 누르거나 더블 클릭하면 앱이 종료되고 잠자기 방지 요청이 해제됩니다. 다른 앱으로 전환해도 종료됩니다.

**검은 화면에는 잠금 기능이 없습니다.** 다른 사람이 키보드나 마우스로 화면을 열 수 있습니다. 클램쉘 모드에서는 외부 전원과 디스플레이 연결을 유지하세요. 전원 차단, 덮개 상태 변경, 모니터 자체 절전 기능으로 발생하는 잠자기까지 막을 수는 없습니다.

## macOS에서 빌드하기

Apple Silicon Mac에서 Xcode와 Rust stable을 사용해 확인했습니다. Xcode의 명령줄 도구와 Cargo가 필요합니다.

```sh
git clone https://github.com/GingGingI/oled-night.git
cd oled-night
./build.sh
open "dist/OLED Night.app"
```

빌드 스크립트가 앱을 로컬에서 임시 서명합니다. 계속 사용하려면 Finder에서 `dist/OLED Night.app`을 응용 프로그램 폴더로 옮기세요.

## 개발 및 테스트

- Rust와 GPUI로 시작 창을 구성하고 AppKit으로 한글을 표시합니다.
- Swift 실행 파일이 화면마다 검은 창을 만들고 IOKit으로 잠자기 방지 요청을 관리합니다.
- 앱 번들에는 두 실행 파일이 모두 필요합니다. 변경 후에는 `./build.sh`를 다시 실행하세요.

아래 명령은 화면을 가리지 않고 검은 창 생성과 Esc 종료 처리를 테스트합니다. 디스플레이가 연결된 macOS 로그인 세션에서 실행하세요.

```sh
"dist/OLED Night.app/Contents/MacOS/NightScreen" --check
```

약 3초 후 `Escape handled, released 2 assertions`가 출력되면 테스트가 완료됩니다.
