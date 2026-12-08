# Phase 4~5 진행 기록 (누적)

작업이 중단되면 이 문서의 "다음 할 일"부터 이어서 진행합니다. 커밋·푸시·배포 없음.

## STEP 1 · 상태 확인 (2026-12-07)
- 기준 커밋 f4dcb87, Phase 2.4·2.5·3 변경은 미커밋 상태로 보존(79개 항목).
- 출시 퍼즐 설정(`puzzle_art.release`) = Phase 2.3 그대로, 후보 12장(`puzzle_art.candidate`) 유지.
- 신규 16개 여행지는 모두 `data/travel_catalog.json` 100곳 목록에 이미 있음:
  beijing, bangkok, agra, ha_long_bay(하롱베이), paris, rome, santorini, amsterdam, zermatt(스위스 알프스 · 마터호른),
  new_york, chichen_itza, rio_de_janeiro, machu_picchu, giza(이집트), maasai_mara(케냐), sydney.
- 설계: 확장 콘텐츠는 `data/expansion/*.json` + `assets/expansion/` 별도 경로. 디버그 빌드 + 확장 모드에서만 로드, export 제외.

## 단계별 상태
| STEP | 상태 | 메모 |
|---|---|---|
| 1 상태 확인 | 완료 | |
| 2 뒤로 가기·확인 팝업 | 완료 | main.handle_back + UiKit 팝업 등록, 게임 나가기/다시 하기 확인, 중복 입력 가드. --autoplay=back-test 28/28 통과 |
| 3 튜토리얼 | 완료 | TutorialCoach(하와이 1, 6단계, 손가락 점 연출), HelpPanel, 설정에서 다시 켜기. 실제 실행 확인 |
| 4 Android 스플래시 | 완료(실기기 미검증) | export 프리셋 screen/splash 배경 크림, 서명·버전 불변, preflight 0 실패 |
| 5 광고·결제 | 구조 완료 | SDK 없음 확인. Store(None/Debug 백엔드), data/products.json(스토어 ID 미정) |
| 6 다국어 | 완료 | Loc + data/i18n/{ko,en,content.en}.json, 97개 문구·이름 전환, 설정 언어 전환, test_localization 31/31, 영어 화면 촬영·레이아웃 2건 수정 |
| 7 확장 구조 | 완료 | StageLoader.set_expansion + data/expansion/*.json 병합(디버그 전용), export 제외, 테마 16개, 시트 퍼즐 표시 |
| 8 신규 16곳·48스테이지 | 완료(개발용) | 48/48 검증(128·64, 무작위 24/24, 막힘 0). 실제 UI 16곳 1스테이지 클리어, 전체 60스테이지 여정 drag_mismatch 0 |
| 9 임시 엽서·가이드 | 완료 | assets/expansion/placeholder 64장, check_postcards.gd(--release 실패 판정), EXPANSION_POSTCARD_GUIDE.md |
| 10 검증·보고서 | 완료 | 보고서 review/crystal_sand_phase4_report.html, review/crystal_sand_phase5_expansion_report.html |

## 다음 할 일
- review/phase5/run_build.sh 결과 확인 → `expansion_build.py assemble` → import → test_expansion / check_postcards
- 실제 UI: --expansion --debug-travel-pass 로 신규 여행지 진입·클리어 자동 플레이, 스크린샷
- 전체 테스트 스위트, 보고서 2개(phase4, phase5)

## 기록
- 2026-12-07 15:45 빌드 1차 실행 중단: 검증기 통과 판정 문자열 오류(`[sid]` → `[sid @128] OK`)로 모든 검증이 실패 처리됨. 수정 후 전체 재실행.
- 2026-12-07 16:12 여행지 단위 빌드: agra, beijing, ha_long_bay, paris 완료(각 3/3 검증, 24/24, 막힘 0). 나머지 12곳 진행 중(review/phase5/build/_done.log).
- 2026-12-07 Phase 4 촬영(final_ko/final_en/tall/wide) 완료 후 발견: 라벨 크기를 줄바꿈 설정 전에 지정해 영어 문장이 넘침(도움말·확인창 등) → 순서 수정, 토스트 위치 상단으로. 재촬영 필요.

- 2026-12-08 재개 실행: giza·maasai_mara·sydney 클리어, 확장 UI 촬영 failures=0(48 썸네일), 뒤로 가기 재검사 28/28, 전체 여정 stages=60 drags=2254 drag_mismatch=0, 스크립트 오류 0. 보고서 2개 생성.
- 남은 일(사용자 결정): 실기기 검증, 스토어 상품 ID·결제/광고 SDK, 엽서 6장+확장 48장 최종 아트, 출시 퍼즐·확장 목록 확정.
