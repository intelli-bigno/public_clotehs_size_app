import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RefreshCountFileCategories extends ChangeNotifier {
  Map<String, Map<String, int>> _fileCounts = {};

  Map<String, Map<String, int>> get fileCounts => _fileCounts;

  Future<void> countFilesInCategories(Map<String, List<String>> clothingCategories) async {
    _fileCounts = {};

    try {
      // 병렬로 모든 카테고리 쿼리 실행
      final futures = <Future<void>>[];
      
      for (var category in clothingCategories.keys) {
        futures.add(_countCategoryFiles(category, clothingCategories[category]!));
      }
      
      // 모든 쿼리가 완료될 때까지 대기
      await Future.wait(futures);
      
    } catch (e) {
      print('카테고리 파일 카운트 오류: $e');
    }

    notifyListeners();
  }
  
  Future<void> _countCategoryFiles(String category, List<String> subCategories) async {
    Map<String, int> subCategoryCounts = {};
    
    // 카테고리에 대한 단일 쿼리로 모든 데이터 가져오기
    final categorySnapshot = await FirebaseFirestore.instance
        .collection('images')
        .where('category', isEqualTo: category)
        .get();
    
    // 서브카테고리별 카운트 초기화
    for (var subCategory in subCategories) {
      subCategoryCounts[subCategory] = 0;
    }
    
    // 데이터 카운트
    for (var doc in categorySnapshot.docs) {
      final subCategory = doc.data()['subCategory'] as String?;
      if (subCategory != null && subCategories.contains(subCategory)) {
        subCategoryCounts[subCategory] = (subCategoryCounts[subCategory] ?? 0) + 1;
      }
    }
    
    _fileCounts[category] = subCategoryCounts;
  }
}