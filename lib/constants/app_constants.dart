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

