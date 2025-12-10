# 핸드드로잉 스타일 UI 테마 생성 가이드

## 1. 폰트 다운로드
Google Fonts에서 "Permanent Marker" 다운로드:
https://fonts.google.com/specimen/Permanent+Marker

또는 "Indie Flower":
https://fonts.google.com/specimen/Indie+Flower

## 2. 프로젝트에 추가
1. 프로젝트 루트에 `fonts/` 폴더 생성
2. 다운로드한 .ttf 파일을 fonts/ 폴더에 복사
   예: fonts/PermanentMarker-Regular.ttf

## 3. Godot에서 설정
- Godot 에디터에서 폰트 파일을 드래그하여 임포트
- Label 노드 선택 → Inspector → Theme Overrides → Fonts → Font 에 폰트 할당

## 4. 손그림 효과 추가
- UI 요소에 약간의 회전 각도 추가 (rotation: -2~2 degrees)
- 불규칙한 위치 오프셋
- 텍스처: 종이 질감, 크레용/연필 효과
