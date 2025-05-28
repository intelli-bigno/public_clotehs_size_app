/// API 호출이나 작업의 결과를 나타내는 클래스
class Result<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  const Result._({
    this.data,
    this.error,
    required this.isSuccess,
  });

  /// 성공 결과 생성
  factory Result.success(T data) {
    return Result._(
      data: data,
      isSuccess: true,
    );
  }

  /// 실패 결과 생성
  factory Result.failure(String error) {
    return Result._(
      error: error,
      isSuccess: false,
    );
  }

  /// 성공 여부 확인
  bool get isFailure => !isSuccess;

  /// 결과에 따라 다른 동작 수행
  R when<R>({
    required R Function(T data) success,
    required R Function(String error) failure,
  }) {
    if (isSuccess) {
      return success(data as T);
    } else {
      return failure(error!);
    }
  }
}

/// 에러 타입 정의
class AppError {
  static const String networkError = '네트워크 연결을 확인해주세요';
  static const String uploadError = '이미지 업로드에 실패했습니다';
  static const String deleteError = '이미지 삭제에 실패했습니다';
  static const String permissionError = '권한이 필요합니다';
  static const String unknownError = '알 수 없는 오류가 발생했습니다';
  static const String firebaseError = '데이터베이스 오류가 발생했습니다';
  static const String validationError = '입력 값을 확인해주세요';
}