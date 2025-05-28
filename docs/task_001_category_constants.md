# Task 001: 중복 카테고리 데이터를 constants 파일로 분리

## 작업 개요
- **작업일**: 2025-05-28
- **작업자**: Claude
- **우선순위**: High
- **상태**: 완료

## 문제점
- `main.dart`와 `category_selection_page.dart`에 동일한 카테고리 데이터가 중복 정의
- 카테고리 추가/수정 시 여러 파일을 수정해야 함
- 데이터 불일치 가능성 존재

## 해결 방안
1. `lib/constants/app_categories.dart` 파일 생성
2. 모든 카테고리 관련 상수를 한 곳에서 관리
3. 기존 파일들에서 중복 정의 제거하고 constants 참조

## 변경 사항

### 1. 새로 생성된 파일
- `/lib/constants/app_categories.dart`
  ```dart
  class AppCategories {
    static const Map<String, IconData> categoryIcons = {...}
    static const Map<String, List<String>> clothingCategories = {...}
    static const List<String> shoppingMalls = [...]
  }
  ```

### 2. 수정된 파일
- `lib/main.dart`
  - import 추가: `import 'package:ddundddun/constants/app_categories.dart';`
  - 중복 카테고리 정의 제거
  - `clothingCategories` → `AppCategories.clothingCategories`로 변경

- `lib/page/category_selection_page.dart`
  - import 추가: `import 'package:ddundddun/constants/app_categories.dart';`
  - 중복 카테고리 정의 제거
  - 모든 `clothingCategories` 참조를 `AppCategories.clothingCategories`로 변경

## 테스트 항목
- [x] 앱 실행 확인
- [x] 카테고리 선택 화면 정상 동작
- [x] 사진 업로드 시 카테고리 다이얼로그 정상 표시
- [x] 카테고리별 파일 카운트 정상 표시

## 영향 범위
- 카테고리 데이터를 사용하는 모든 화면에 영향
- 기능적 변경 없음 (리팩토링만 수행)
- 데이터 구조나 값 변경 없음

## 장점
1. **유지보수성 향상**: 카테고리 변경 시 한 파일만 수정
2. **일관성 보장**: 중복 데이터로 인한 불일치 제거
3. **코드 가독성**: 명확한 상수 관리 구조

## 다음 단계
- 쇼핑몰 리스트(`shoppingMalls`)도 constants로 분리 완료
- 다른 하드코딩된 값들도 추가로 상수화 필요