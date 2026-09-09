# caffeina

![caffeina — a little coffee for your Mac](docs/hero.png)

메뉴 막대의 작은 커피잔으로 Mac의 절전 방지를 제어합니다.
Swift와 AppKit으로 만든 macOS 앱으로, 별도 라이브러리 없이 실제 `/usr/bin/caffeinate`를 실행합니다.

## 사용법

커피잔을 클릭하고 원하는 모드를 선택하세요. 실행 중에는 같은 컵 위에 연기가 표시됩니다.
`끄기`를 선택하면 앱에서 실행한 절전 방지를 종료합니다.

| 메뉴 | 명령 | 동작 |
| --- | --- | --- |
| 기본 절전 방지 | `caffeinate` | 유휴 시스템 잠자기 방지, 화면은 기존 설정 유지 |
| 화면 켜두기 | `caffeinate -d` | 화면의 유휴 잠자기 방지 |
| 유휴 잠자기 방지 | `caffeinate -i` | 기본 모드와 동일한 명시적 옵션 |
| 전원 연결 중 유지 | `caffeinate -s` | AC 전원 사용 중 시스템 잠자기 방지 |
| 디스크 잠자기 방지 | `caffeinate -m` | 디스크 유휴 잠자기 방지 |
| 시스템 + 화면 유지 | `caffeinate -di` | 시스템과 화면의 유휴 잠자기 방지 |

아이콘 색상은 macOS가 보고하는 열 상태를 나타냅니다. 정상은 흰색, 따뜻함은 주황색, 높음·매우 높음은 빨간색입니다. 실제 섭씨 온도 측정값은 아닙니다.

## 빌드

macOS와 Xcode Command Line Tools가 필요합니다.

```sh
sh build.sh
open build/caffeina.app
```

현재 빌드는 로컬 ad-hoc 서명을 사용하며 Apple 공증을 받은 배포판은 아닙니다.
소개 이미지는 앱의 실제 아이콘 렌더러를 활용한 제품 소개 그래픽이며 데스크톱 스크린샷은 아닙니다.
