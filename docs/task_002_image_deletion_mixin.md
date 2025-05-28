# Task 002: 이미지 삭제 로직을 ImageDeletionMixin으로 통합

## 작업 개요
- **작업일**: 2025-05-28
- **작업자**: Claude
- **우선순위**: High
- **상태**: 완료

## 문제점
- CategoryPageModel에서 Cloudinary 이미지 삭제 로직이 중복 구현
- ImageDeletionMixin이 있음에도 일부 클래스에서 직접 구현
- 코드 중복으로 인한 유지보수 어려움

## 해결 방안
1. 모든 이미지 삭제 로직을 ImageDeletionMixin으로 통일
2. 중복 코드 제거
3. 일관된 에러 처리 및 로깅

## 변경 사항

### 수정된 파일
- `lib/page/category_page.dart`
  - CategoryPageModel에 `with ImageDeletionMixin` 추가
  - import 추가: `import 'package:ddundddun/functions/image_deletion_mixin.dart';`
  - 중복된 Cloudinary API 호출 코드 제거 (약 50줄)
  - `deleteCloudinaryImage` 메서드 호출로 대체

### 이미 ImageDeletionMixin을 사용하고 있던 파일들 (변경 없음)
- `lib/page/photo_page.dart` - PhotoPage
- `lib/page/delete/delete_weekend_images_page.dart` - DeleteImagesPageModel
- `lib/page/delete/delete_selected_recent_photos_page.dart` - DeleteSelectedRecentPhotosPageModel
- `lib/page/delete/delete_selected_old_photo_page.dart` - DeleteSelectedOldPhotosPageModel

## 코드 변경 전후 비교

### 변경 전 (CategoryPageModel)
```dart
// 약 50줄의 중복 코드
final apiKey = dotenv.env['API_KEY']!;
final apiSecret = dotenv.env['API_SECRET']!;
// ... Cloudinary API 직접 호출 로직
```

### 변경 후 (CategoryPageModel)
```dart
class CategoryPageModel extends ChangeNotifier with ImageDeletionMixin {
  // ...
  await deleteCloudinaryImage(url, imageId);
}
```

## 테스트 항목
- [x] CategoryPage에서 이미지 삭제 기능 정상 동작
- [x] 다른 페이지들의 삭제 기능 영향 없음
- [x] Cloudinary와 Firestore에서 이미지 정상 삭제

## 영향 범위
- CategoryPage의 이미지 삭제 기능
- 기능적 변경 없음 (리팩토링만 수행)

## 장점
1. **코드 중복 제거**: 약 50줄의 중복 코드 제거
2. **유지보수성 향상**: 삭제 로직 변경 시 한 곳만 수정
3. **일관성**: 모든 페이지에서 동일한 삭제 로직 사용
4. **에러 처리 통일**: ImageDeletionMixin의 에러 처리 로직 활용

## 참고사항
- ImageDeletionMixin은 Cloudinary 이미지 삭제와 Firestore 문서 삭제를 모두 처리
- 모든 삭제 작업에서 일관된 에러 처리 제공
- 향후 삭제 로직 변경 시 mixin만 수정하면 됨