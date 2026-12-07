# 확장 여행지 엽서 제작 가이드 (Phase 5)

**외부 에셋 작업 목록입니다.** 아래 파일을 `assets/destinations/Sandy_Voyage_Assets_v2/`에 넣으면 코드 수정 없이 해당 스테이지의 엽서로 자동 적용됩니다
(데이터 `reward.album`). 파일이 없는 동안은 `assets/expansion/placeholder/`의 **개발용 임시 엽서**가 표시되며, 정식 출시용이 아닙니다.
규격·스타일은 `POSTCARD_GUIDE.md`와 동일: **1024×1024 PNG(RGB)**, 주요 대상은 중앙 60% 안, 텍스트·로고·워터마크·실제 브랜드·인물 얼굴 클로즈업 금지,
기존 `hawaii_album_1024.png`, `fuji_album_1024.png`, `london_album_1024.png`와 같은 시리즈로 보이는 픽셀 아트풍 일러스트.

## 확인 방법

- 현황: `godot --headless --path . -s res://tests/check_postcards.gd -- --expansion` (final / shared / placeholder)
- 출시 검증: `... check_postcards.gd -- --release` → 출시 데이터에 최종 엽서가 없으면 실패
- 퍼즐 오브젝트가 엽서 안에 보이게 (퍼즐을 풀고 "그 장소"를 받는 연결)

## 대표 이미지

신규 여행지의 대표(커버) 이미지는 **1번 스테이지 엽서 파일을 함께 사용**합니다(하와이와 같은 방식, 별도 제작 불필요).
따로 만들고 싶다면 `data/expansion/destinations.json`의 `album`을 새 파일명으로 바꾸면 됩니다.

## 기존 미제작 엽서 6장 (POSTCARD_GUIDE.md)

| 파일명 | 스테이지 | 상태 |
|---|---|---|
| `hawaii_02_album_1024.png` | 하와이 2 · 야자수 그늘 | 미제작 (구도는 POSTCARD_GUIDE.md 2장) · 지금은 여행지 공통 엽서 표시 |
| `hawaii_03_album_1024.png` | 하와이 3 · 파도 소리 | 미제작 (구도는 POSTCARD_GUIDE.md 2장) · 지금은 여행지 공통 엽서 표시 |
| `fuji_01_album_1024.png` | 후지산 1 · 벚꽃길 | 미제작 (구도는 POSTCARD_GUIDE.md 2장) · 지금은 여행지 공통 엽서 표시 |
| `fuji_03_album_1024.png` | 후지산 3 · 눈 덮인 봉우리 | 미제작 (구도는 POSTCARD_GUIDE.md 2장) · 지금은 여행지 공통 엽서 표시 |
| `london_02_album_1024.png` | 런던 2 · 빨간 버스 | 미제작 (구도는 POSTCARD_GUIDE.md 2장) · 지금은 여행지 공통 엽서 표시 |
| `london_03_album_1024.png` | 런던 3 · 시계탑의 밤 | 미제작 (구도는 POSTCARD_GUIDE.md 2장) · 지금은 여행지 공통 엽서 표시 |

## 신규 48장

### 베이징 (Beijing, 중국) · `beijing`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `beijing_01` | 만리장성 | 만리장성의 아침 | 능선을 따라 굽이치는 성벽 원경, 전경에 망루 하나 | 만리장성, 망루, 겹친 산 | 이른 아침 · 연분홍 하늘과 옅은 안개 | 베이징 2·3과 달리 자연 속 원경 | `assets/destinations/Sandy_Voyage_Assets_v2/beijing_01_album_1024.png` |
| `beijing_02` | 판다 | 대나무 숲의 판다 | 대나무 숲 속 판다가 앉아 대나무를 먹는 근경 | 자이언트 판다, 대나무 | 한낮 · 초록 숲과 햇살 줄기 | 유일한 동물 근경 엽서 | `assets/destinations/Sandy_Voyage_Assets_v2/beijing_02_album_1024.png` |
| `beijing_03` | 천단 | 천단 기년전 | 흰 대리석 3단 기단 위 원형 기년전 정면, 하늘 넓게 | 천단 기년전, 청기와, 대리석 난간 | 맑은 오후 · 푸른 하늘과 붉은 기둥 | 건축 정면 · 대칭 구도 | `assets/destinations/Sandy_Voyage_Assets_v2/beijing_03_album_1024.png` |

### 방콕 (Bangkok, 태국) · `bangkok`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `bangkok_01` | 툭툭 | 방콕 거리의 툭툭 | 노점과 간판이 있는 저녁 거리, 툭툭 3/4 측면 | 툭툭, 야시장 등불 | 해질녘 · 주황 등불과 보라 하늘 | 도시 거리 활기 | `assets/destinations/Sandy_Voyage_Assets_v2/bangkok_01_album_1024.png` |
| `bangkok_02` | 코끼리 | 코끼리와 사원 | 장식 천을 두른 코끼리, 뒤로 사원 지붕 | 코끼리, 사원 지붕 | 오후 · 금빛 햇살 | 동물 + 사원 원경 | `assets/destinations/Sandy_Voyage_Assets_v2/bangkok_02_album_1024.png` |
| `bangkok_03` | 황금 사원 | 왓 아룬 강변 | 짜오프라야 강 건너 보이는 왓 아룬, 강에 반영 | 왓 아룬(새벽 사원), 강, 배 | 새벽 · 분홍·주황 하늘 | 방콕 1(거리)과 다른 강변 원경 | `assets/destinations/Sandy_Voyage_Assets_v2/bangkok_03_album_1024.png` |

### 아그라 (Agra, 인도) · `agra`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `agra_01` | 타지마할 | 타지마할 정원 | 수로와 정원 끝 정면의 타지마할, 완전 대칭 | 타지마할, 수로, 사이프러스 | 해 뜰 무렵 · 분홍빛 대리석 | 대칭 정면 · 반영 | `assets/destinations/Sandy_Voyage_Assets_v2/agra_01_album_1024.png` |
| `agra_02` | 공작새 | 공작새의 정원 | 꽁지깃을 펼친 공작새 근경, 뒤로 정원 아치 | 공작새, 무굴 정원 아치 | 오후 · 청록과 금색 | 동물 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/agra_02_album_1024.png` |
| `agra_03` | 연꽃 | 연꽃 연못 | 연꽃이 핀 연못과 멀리 흐린 타지마할 실루엣 | 연꽃, 연잎, 타지마할 원경 | 아침 · 분홍과 청록 | 꽃 근경 + 원경 랜드마크 | `assets/destinations/Sandy_Voyage_Assets_v2/agra_03_album_1024.png` |

### 하롱베이 (Ha Long Bay, 베트남) · `ha_long_bay`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `ha_long_bay_01` | 전통 돛단배 | 정크선의 항해 | 주황 돛의 정크선이 석회암 섬 사이를 지나는 장면 | 정크선, 석회암 섬 | 맑은 낮 · 에메랄드 바다 | 배 중심 | `assets/destinations/Sandy_Voyage_Assets_v2/ha_long_bay_01_album_1024.png` |
| `ha_long_bay_02` | 석회암 섬 | 노을의 석회암 섬 | 겹겹이 솟은 섬 실루엣과 노을, 잔잔한 반영 | 석회암 섬, 노을 | 노을 · 주황·보라 | 1번과 시간대 다름 · 섬만 | `assets/destinations/Sandy_Voyage_Assets_v2/ha_long_bay_02_album_1024.png` |
| `ha_long_bay_03` | 논라 | 논라와 논길 | 논 사이 길을 걷는 논라 쓴 사람 뒷모습(얼굴 없음) | 논라, 계단식 논 | 아침 · 연두와 하늘 | 인물 실루엣(뒷모습) · 농촌 | `assets/destinations/Sandy_Voyage_Assets_v2/ha_long_bay_03_album_1024.png` |

### 파리 (Paris, 프랑스) · `paris`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `paris_01` | 에펠탑 | 에펠탑의 봄 | 샹드마르스 잔디 끝 에펠탑, 꽃 핀 전경 | 에펠탑, 잔디, 벚꽃 또는 마로니에 | 봄 낮 · 하늘색과 분홍 | 대표 랜드마크 정면 | `assets/destinations/Sandy_Voyage_Assets_v2/paris_01_album_1024.png` |
| `paris_02` | 크루아상 | 카페의 크루아상 | 센강이 보이는 카페 테이블 위 크루아상과 커피 | 크루아상, 카페 테이블, 센강 원경 | 아침 · 크림과 하늘색 | 음식 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/paris_02_album_1024.png` |
| `paris_03` | 개선문 | 개선문의 저녁 | 샹젤리제 끝 개선문과 가로수, 저녁 불빛 | 개선문, 가로수, 거리 불빛 | 해질녘 · 주황과 보라 | 1번(낮·탑)과 다른 저녁 거리 | `assets/destinations/Sandy_Voyage_Assets_v2/paris_03_album_1024.png` |

### 로마 (Rome, 이탈리아) · `rome`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `rome_01` | 콜로세움 | 콜로세움 | 아치가 반복되는 콜로세움 외벽 3/4 측면 | 콜로세움, 우산소나무 | 오후 · 따뜻한 황토색 | 고대 유적 | `assets/destinations/Sandy_Voyage_Assets_v2/rome_01_album_1024.png` |
| `rome_02` | 젤라토 | 젤라토 가게 | 골목 젤라토 가게 앞 콘 젤라토 근경 | 젤라토, 골목, 화분 | 낮 · 파스텔 민트·분홍 | 음식 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/rome_02_album_1024.png` |
| `rome_03` | 스쿠터 | 스쿠터 골목 | 담쟁이 골목에 세워진 민트색 스쿠터 | 스쿠터, 골목, 빨래줄 | 오후 · 노란 벽과 민트 | 탈것 + 골목 | `assets/destinations/Sandy_Voyage_Assets_v2/rome_03_album_1024.png` |

### 산토리니 (Santorini, 그리스) · `santorini`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `santorini_01` | 파란 지붕 교회 | 파란 돔 교회 | 흰 교회와 파란 돔 뒤로 에게해, 부겐빌레아 | 파란 돔 교회, 바다, 부겐빌레아 | 해질녘 · 분홍 하늘 | 대표 풍경 | `assets/destinations/Sandy_Voyage_Assets_v2/santorini_01_album_1024.png` |
| `santorini_02` | 풍차 | 절벽 위 풍차 | 절벽 위 흰 풍차들과 칼데라 바다 | 풍차, 절벽, 칼데라 | 맑은 낮 · 파랑과 흰색 | 1번과 다른 소재(풍차) | `assets/destinations/Sandy_Voyage_Assets_v2/santorini_02_album_1024.png` |
| `santorini_03` | 올리브 | 올리브 정원 | 올리브 나무 정원과 토기, 멀리 바다 | 올리브 나무·열매, 토기 | 오후 · 올리브 그린과 크림 | 자연·식물 | `assets/destinations/Sandy_Voyage_Assets_v2/santorini_03_album_1024.png` |

### 암스테르담 (Amsterdam, 네덜란드) · `amsterdam`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `amsterdam_01` | 풍차 | 튤립 밭의 풍차 | 튤립 줄무늬 밭 끝의 풍차 | 풍차, 튤립 밭 | 봄 낮 · 빨강·노랑 줄 | 산토리니 풍차와 다른 네덜란드식 목조 풍차 | `assets/destinations/Sandy_Voyage_Assets_v2/amsterdam_01_album_1024.png` |
| `amsterdam_02` | 튤립 | 튤립 꽃다발 | 자전거 바구니 속 튤립 근경, 운하 배경 흐림 | 튤립, 자전거 | 아침 · 선명한 원색 | 꽃 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/amsterdam_02_album_1024.png` |
| `amsterdam_03` | 운하 주택 | 운하 주택 | 운하를 따라 늘어선 박공 주택과 반영, 다리 | 운하 주택, 운하, 자전거 | 저녁 · 따뜻한 창 불빛 | 도시 거리 · 반영 | `assets/destinations/Sandy_Voyage_Assets_v2/amsterdam_03_album_1024.png` |

### 체르마트 (Zermatt, 스위스) · `zermatt`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `zermatt_01` | 마터호른 | 마터호른 | 호수에 비친 마터호른 정면 | 마터호른, 호수, 전나무 | 새벽 · 분홍 봉우리(알펜글로) | 산 단독 원경 | `assets/destinations/Sandy_Voyage_Assets_v2/zermatt_01_album_1024.png` |
| `zermatt_02` | 산악열차 | 산악열차 | 설산 배경 초원을 오르는 빨간 산악열차 | 산악열차, 선로, 설산 | 맑은 낮 | 탈것 중심 | `assets/destinations/Sandy_Voyage_Assets_v2/zermatt_02_album_1024.png` |
| `zermatt_03` | 샬레 | 꽃 핀 샬레 | 발코니에 꽃이 가득한 나무 샬레와 산 | 샬레, 발코니 꽃 | 오후 · 나무색과 빨강 | 건물 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/zermatt_03_album_1024.png` |

### 뉴욕 (New York, 미국) · `new_york`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `new_york_01` | 자유의 여신상 | 자유의 여신상 | 바다 위 섬의 여신상, 멀리 맨해튼 스카이라인 | 자유의 여신상, 스카이라인 | 노을 · 주황과 청록 | 랜드마크 원경 | `assets/destinations/Sandy_Voyage_Assets_v2/new_york_01_album_1024.png` |
| `new_york_02` | 노란 택시 | 노란 택시 | 빌딩 사이 거리의 노란 택시 3/4 측면 | 노란 택시, 타임스스퀘어풍 간판(브랜드 없음) | 저녁 · 네온 | 탈것 + 거리 (실제 브랜드·로고 금지) | `assets/destinations/Sandy_Voyage_Assets_v2/new_york_02_album_1024.png` |
| `new_york_03` | 고층빌딩 | 맨해튼의 밤 | 강 건너 고층빌딩 야경과 반영 | 고층빌딩, 강, 다리 | 밤 · 남색과 노란 불빛 | 야경 | `assets/destinations/Sandy_Voyage_Assets_v2/new_york_03_album_1024.png` |

### 치첸이트사 (Chichén Itzá, 멕시코) · `chichen_itza`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `chichen_itza_01` | 마야 피라미드 | 엘 카스티요 | 정면 계단이 보이는 마야 피라미드와 밀림 | 엘 카스티요, 밀림 | 맑은 낮 | 고대 유적 정면 | `assets/destinations/Sandy_Voyage_Assets_v2/chichen_itza_01_album_1024.png` |
| `chichen_itza_02` | 선인장 | 사막의 선인장 | 꽃 핀 선인장과 붉은 메사 | 사와로 선인장, 메사 | 노을 | 자연 | `assets/destinations/Sandy_Voyage_Assets_v2/chichen_itza_02_album_1024.png` |
| `chichen_itza_03` | 솜브레로 | 솜브레로와 축제 | 축제 장식 아래 솜브레로, 파펠 피카도 | 솜브레로, 파펠 피카도 | 낮 · 원색 축제 | 문화 소품 | `assets/destinations/Sandy_Voyage_Assets_v2/chichen_itza_03_album_1024.png` |

### 리우데자네이루 (Rio de Janeiro, 브라질) · `rio_de_janeiro`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `rio_de_janeiro_01` | 예수상 | 코르코바도의 예수상 | 산 위 예수상과 아래 해변 도시 | 예수상, 코르코바도, 해변 | 노을 · 분홍과 금색 | 대표 랜드마크 | `assets/destinations/Sandy_Voyage_Assets_v2/rio_de_janeiro_01_album_1024.png` |
| `rio_de_janeiro_02` | 앵무새 | 열대 앵무새 | 열대 숲 가지 위 마코앵무 근경 | 마코앵무, 열대 잎 | 낮 · 원색 | 동물 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/rio_de_janeiro_02_album_1024.png` |
| `rio_de_janeiro_03` | 케이블카 | 빵산 케이블카 | 빵산으로 가는 케이블카와 만의 풍경 | 케이블카, 빵산, 만 | 맑은 낮 | 1번과 다른 산(빵산) | `assets/destinations/Sandy_Voyage_Assets_v2/rio_de_janeiro_03_album_1024.png` |

### 마추픽추 (Machu Picchu, 페루) · `machu_picchu`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `machu_picchu_01` | 라마 | 안데스의 라마 | 계단식 유적 앞 라마 근경 | 라마, 유적, 산 | 아침 · 초록과 흰 구름 | 동물 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/machu_picchu_01_album_1024.png` |
| `machu_picchu_02` | 산악 유적 | 공중 도시 | 와이나픽추를 배경으로 한 유적 전경 | 마추픽추 유적, 와이나픽추, 구름 | 이른 아침 · 안개 | 대표 전경 | `assets/destinations/Sandy_Voyage_Assets_v2/machu_picchu_02_album_1024.png` |
| `machu_picchu_03` | 전통 직물 | 안데스 직물 시장 | 직물이 걸린 시장 진열대와 산 | 전통 직물, 시장 | 낮 · 원색 직물 | 문화·패턴 | `assets/destinations/Sandy_Voyage_Assets_v2/machu_picchu_03_album_1024.png` |

### 기자 (Giza, 이집트) · `giza`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `giza_01` | 피라미드 | 기자의 피라미드 | 사막 위 피라미드 세 개 원경 | 피라미드 3기, 사막 | 한낮 · 하늘과 황금 모래 | 대표 원경 | `assets/destinations/Sandy_Voyage_Assets_v2/giza_01_album_1024.png` |
| `giza_02` | 스핑크스 | 스핑크스 | 스핑크스 정면~3/4, 뒤로 피라미드 | 스핑크스, 피라미드 | 오후 | 석상 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/giza_02_album_1024.png` |
| `giza_03` | 낙타 | 사막의 낙타 | 모래 언덕을 걷는 낙타 행렬 실루엣과 큰 해 | 낙타, 모래 언덕 | 노을 · 분홍과 주황 | 실루엣 노을 | `assets/destinations/Sandy_Voyage_Assets_v2/giza_03_album_1024.png` |

### 마사이마라 (Maasai Mara, 케냐) · `maasai_mara`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `maasai_mara_01` | 기린 | 기린과 아카시아 | 초원의 기린과 아카시아 나무 | 기린, 아카시아 | 낮 | 동물 + 나무 | `assets/destinations/Sandy_Voyage_Assets_v2/maasai_mara_01_album_1024.png` |
| `maasai_mara_02` | 사자 | 초원의 사자 | 바위 위 사자와 넓은 초원 | 사자, 바위, 초원 | 오후 · 황금빛 | 동물 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/maasai_mara_02_album_1024.png` |
| `maasai_mara_03` | 아카시아 나무 | 사바나의 노을 | 아카시아 실루엣과 큰 해, 멀리 동물 실루엣 | 아카시아, 노을 해 | 노을 · 주황과 보라 | 실루엣 풍경 | `assets/destinations/Sandy_Voyage_Assets_v2/maasai_mara_03_album_1024.png` |

### 시드니 (Sydney, 호주) · `sydney`

| 스테이지 | 퍼즐 소재 | 엽서 이름 | 권장 풍경·구도 | 주요 소재 | 시간대·색 | 차별화 | 파일 |
|---|---|---|---|---|---|---|---|
| `sydney_01` | 오페라하우스 | 오페라하우스 | 항구 건너 오페라하우스와 하버 브리지 | 오페라하우스, 하버 브리지, 항구 | 맑은 낮 | 대표 랜드마크 | `assets/destinations/Sandy_Voyage_Assets_v2/sydney_01_album_1024.png` |
| `sydney_02` | 코알라 | 유칼립투스의 코알라 | 유칼립투스 나무를 안은 코알라 근경 | 코알라, 유칼립투스 | 낮 · 초록과 회색 | 동물 근경 | `assets/destinations/Sandy_Voyage_Assets_v2/sydney_02_album_1024.png` |
| `sydney_03` | 캥거루 | 아웃백의 캥거루 | 붉은 대지의 캥거루와 울루루 원경 | 캥거루, 울루루 | 노을 | 시드니 시내와 다른 아웃백 (울루루는 별도 여행지라 원경으로만) | `assets/destinations/Sandy_Voyage_Assets_v2/sydney_03_album_1024.png` |

## 소재 메모

- 스위스 알프스는 기존 100곳 목록의 `zermatt`(체르마트 · 마터호른), 이집트는 `giza`, 케냐는 `maasai_mara`, 하롱베이는 `ha_long_bay` id를 그대로 씁니다.
- 하롱베이 3(논라)·뉴욕 2(택시)는 인물·브랜드 규정 때문에 뒷모습 실루엣·무브랜드로만 표현합니다.
- 시드니 3의 울루루는 별도 여행지(`uluru`)이므로 엽서에서는 원경 배경으로만 둡니다.
