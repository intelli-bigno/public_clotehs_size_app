# Task 006: 하드코딩된 값들을 상수로 분리

## 작업 개요
- **작업일**: 2025-05-28
- **작업자**: Claude
- **우선순위**: Medium
- **상태**: 완료

## 문제점
- 이미지 로드 개수, 캐시 크기 등이 하드코딩
- 동일한 값이 여러 파일에 중복
- 값 변경 시 여러 파일 수정 필요
- 유지보수 어려움

## 해결 방안
1. `AppConstants` 클래스 생성
2. 모든 하드코딩된 값을 상수로 정의
3. 기존 코드에서 상수 참조

## 변경 사항

### 1. 새로 생성된 파일
- `/lib/constants/app_constants.dart`
  - 이미지 캐시 설정
  - 이미지 로드 개수
  - 배치 처리 크기
  - UI 설정
  - 폰트 설정
  - 타임아웃 설정

### 2. 수정된 파일

#### main.dart
- 이미지 캐시 설정 상수화
- 폰트 이름 상수화
- SnackBar 지속 시간 상수화

#### recent_photos_page.dart
- 이미지 로드 개수 상수화 (45 → initialLoadCount, 24 → additionalLoadCount)
- 그리드 설정 상수화 (columns, spacing, aspectRatio)

#### category_page.dart
- 카테고리 로드 개수 상수화 (15 → categoryLoadCount)
- 그리드 설정 상수화

#### delete_selected_recent_photos_page.dart
- 이미지 로드 개수 상수화 (45 → initialLoadCount)
- 배치 삭제 크기 상수화 (10 → deleteBatchSize)
- 폰트 이름 상수화

#### delete_selected_old_photo_page.dart
- 동일한 상수화 적용

## 정의된 상수들

```dart
class AppConstants {
  // 이미지 캐시 설정
  static const int imageCacheMaxSize = 100;
  static const int imageCacheSizeBytes = 10 * 1024 * 1024; // 10MB
  
  // 이미지 로드 개수
  static const int initialLoadCount = 45;
  static const int additionalLoadCount = 24;
  static const int categoryLoadCount = 15;
  
  // 배치 처리 크기
  static const int deleteBatchSize = 10;
  
  // UI 설정
  static const double filterHeight = 40;
  static const double imageGridSpacing = 8.0;
  static const int imageGridColumns = 3;
  static const double imageAspectRatio = 1.0;
  
  // 폰트 설정
  static const String koreanFont = 'KoreanFont';
  static const String englishFont = 'EnglishFont';
  
  // 타임아웃 설정
  static const Duration snackBarDuration = Duration(seconds: 2);
  static const Duration errorSnackBarDuration = Duration(seconds: 3);
}
```

## 테스트 항목
- [x] 이미지 로드 개수 정상 동작
- [x] 캐시 설정 적용 확인
- [x] UI 그리드 레이아웃 유지
- [x] 폰트 표시 정상
- [x] SnackBar 타이밍 정상

## 장점

1. **유지보수성 향상**
   - 값 변경 시 한 곳만 수정
   - 일관성 있는 값 관리

2. **가독성 향상**
   - 상수명으로 의미 파악 가능
   - 매직 넘버 제거

3. **재사용성**
   - 다른 파일에서도 쉽게 참조
   - 중복 제거

4. **설정 관리 용이**
   - 모든 설정값이 한 곳에 집중
   - 환경별 설정 변경 용이

## 영향 범위
- 이미지 로딩 동작
- UI 레이아웃
- 캐시 관리
- 기능적 변경 없음 (리팩토링만 수행)

## 추가 고려사항
- 환경별(dev/prod) 다른 값이 필요한 경우 환경 설정 파일 분리
- 사용자 설정으로 변경 가능한 값들은 SharedPreferences 활용