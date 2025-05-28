# Task 003: 필터 UI를 재사용 가능한 위젯으로 분리

## 작업 개요
- **작업일**: 2025-05-28
- **작업자**: Claude
- **우선순위**: Medium
- **상태**: 완료

## 문제점
- `RecentPhotosPage`와 `CategoryPage`에서 동일한 필터 체크박스 UI가 중복
- 각 페이지에서 약 30줄의 동일한 코드 반복
- UI 변경 시 여러 파일을 수정해야 함

## 해결 방안
1. 공통 필터 UI를 `ShoppingMallFilter` 위젯으로 분리
2. 쇼핑몰 리스트를 constants에서 가져와 동적으로 생성
3. 커스터마이징 가능한 옵션 제공

## 변경 사항

### 1. 새로 생성된 파일
- `/lib/widgets/shopping_mall_filter.dart`
  - 재사용 가능한 쇼핑몰 필터 위젯
  - 커스터마이징 가능한 속성: height, backgroundColor, padding
  - AppCategories.shoppingMalls 사용하여 동적 생성

### 2. 수정된 파일
- `lib/page/category_page.dart`
  - import 추가: `import 'package:ddundddun/widgets/shopping_mall_filter.dart';`
  - 중복 코드 제거 (약 25줄)
  - ShoppingMallFilter 위젯 사용

- `lib/page/recent_photos_page.dart`
  - import 추가: `import 'package:ddundddun/widgets/shopping_mall_filter.dart';`
  - 중복 코드 제거 (약 25줄)
  - ShoppingMallFilter 위젯 사용

## 코드 변경 전후 비교

### 변경 전
```dart
Widget _buildFilterCheckboxes() {
  return Consumer<RecentPhotosPageModel>(
    builder: (context, model, child) {
      return Container(
        height: 40,
        color: Colors.grey[200],
        padding: EdgeInsets.all(3.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFilterCheckbox('UNBUTTY', model),
            _buildFilterCheckbox('MYUARIN', model),
            _buildFilterCheckbox('NONBETTER', model),
          ],
        ),
      );
    },
  );
}

Widget _buildFilterCheckbox(String label, Model model) {
  // 체크박스 구현 코드...
}
```

### 변경 후
```dart
Widget _buildFilterCheckboxes() {
  return Consumer<RecentPhotosPageModel>(
    builder: (context, model, child) {
      return ShoppingMallFilter(
        selectedFilters: model.selectedFilters,
        onFilterToggle: model.toggleFilter,
      );
    },
  );
}
```

## 테스트 항목
- [x] RecentPhotosPage에서 필터 정상 동작
- [x] CategoryPage에서 필터 정상 동작
- [x] 필터 선택/해제 시 이미지 목록 필터링
- [x] UI 스타일 유지

## 장점
1. **코드 중복 제거**: 각 페이지에서 약 25줄의 중복 코드 제거
2. **유지보수성 향상**: 필터 UI 변경 시 한 곳만 수정
3. **확장성**: 새로운 쇼핑몰 추가 시 constants만 수정
4. **재사용성**: 다른 페이지에서도 쉽게 사용 가능
5. **커스터마이징**: height, backgroundColor, padding 조정 가능

## 영향 범위
- CategoryPage의 필터 UI
- RecentPhotosPage의 필터 UI
- 기능적 변경 없음 (리팩토링만 수행)

## 다음 단계 고려사항
- 필터 상태를 전역으로 관리할 필요가 있는지 검토
- 더 많은 필터 옵션이 추가될 경우를 대비한 확장 구조 고려