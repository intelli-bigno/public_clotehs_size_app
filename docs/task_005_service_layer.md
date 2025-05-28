# Task 005: 서비스 레이어 생성 및 비즈니스 로직 분리

## 작업 개요
- **작업일**: 2025-05-28
- **작업자**: Claude
- **우선순위**: High
- **상태**: 완료

## 문제점
- `main.dart`에 이미지 업로드 비즈니스 로직이 포함
- UI 레이어와 비즈니스 로직이 혼재
- 코드 재사용성 낮음
- 테스트 어려움

## 해결 방안
1. `ImageService` 서비스 클래스 생성
2. 이미지 관련 모든 비즈니스 로직을 서비스로 이동
3. 싱글톤 패턴으로 서비스 인스턴스 관리
4. 관심사 분리 원칙 적용

## 변경 사항

### 1. 새로 생성된 파일
- `/lib/services/image_service.dart`
  - 이미지 선택 (카메라/갤러리)
  - Cloudinary 업로드
  - Firestore 저장
  - 통합 업로드 및 저장 메서드

### 2. 수정된 파일
- `lib/main.dart`
  - ImageService import 추가
  - 이미지 업로드 로직 제거 (약 35줄)
  - ImagePicker 직접 사용 제거
  - http 패키지 import 제거
  - json import 제거

## 코드 변경 전후 비교

### 변경 전 (main.dart)
```dart
// main.dart에 비즈니스 로직이 혼재
Future<String> uploadImageToCloudinary(
    String imagePath, String cloudinaryImagePath) async {
  try {
    var request = http.MultipartRequest(...);
    // 약 35줄의 업로드 로직
  } catch (e) {
    // 에러 처리
  }
}

Future<void> _takePicture() async {
  final picker = ImagePicker();
  final pickedImage = await picker.pickImage(source: ImageSource.camera);
  // ...
}
```

### 변경 후 (서비스 사용)
```dart
// main.dart는 UI 로직만 담당
final ImageService _imageService = ImageService();

Future<void> _takePicture() async {
  final pickedImage = await _imageService.pickImageFromCamera();
  if (pickedImage != null) {
    await _showCategoryDialog(pickedImage.path);
  }
}

// 업로드 처리
final imageUrl = await _imageService.uploadAndSaveImage(
  imagePath: imagePath,
  category: category,
  subCategory: subCategory,
);
```

## 서비스 레이어 기능

### ImageService 메서드
1. **pickImageFromCamera()**: 카메라에서 이미지 선택
2. **pickImageFromGallery()**: 갤러리에서 이미지 선택
3. **uploadImageToCloudinary()**: Cloudinary 업로드
4. **saveImageToFirestore()**: Firestore 저장
5. **uploadAndSaveImage()**: 통합 업로드 및 저장

## 테스트 항목
- [x] 카메라 이미지 선택 정상 동작
- [x] 갤러리 이미지 선택 정상 동작
- [x] Cloudinary 업로드 성공
- [x] Firestore 저장 성공
- [x] 에러 처리 정상 동작

## 장점

1. **관심사 분리**
   - UI 로직과 비즈니스 로직 명확히 분리
   - main.dart는 UI만 담당

2. **재사용성**
   - 다른 페이지에서도 ImageService 활용 가능
   - 중복 코드 제거

3. **유지보수성**
   - 이미지 관련 로직이 한 곳에 집중
   - 수정 시 영향 범위 명확

4. **테스트 용이성**
   - 서비스 레이어를 독립적으로 테스트 가능
   - Mock 객체 사용 가능

5. **확장성**
   - 새로운 이미지 관련 기능 추가 용이
   - 다른 클라우드 서비스로 전환 시 서비스만 수정

## 영향 범위
- 이미지 업로드 기능 (카메라/갤러리)
- 기능적 변경 없음 (리팩토링만 수행)

## 다음 단계 고려사항
1. 다른 페이지에서도 ImageService 활용
2. 에러 처리를 위한 Result 타입 도입 검토
3. 이미지 압축/리사이징 기능 추가
4. 업로드 진행률 콜백 지원