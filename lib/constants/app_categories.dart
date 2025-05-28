import 'package:flutter/material.dart';

class AppCategories {
  // 메인 페이지에서 사용하는 카테고리 아이콘
  static const Map<String, IconData> categoryIcons = {
    '아우터': Icons.checkroom,
    '상의': Icons.dry_cleaning,
    '원피스': Icons.checkroom,
    '악세사리': Icons.backpack,
    '하의': Icons.accessibility,
    '스커트': Icons.accessibility_new,
  };

  // 카테고리별 서브카테고리 목록
  static const Map<String, List<String>> clothingCategories = {
    '아우터': ['가디건', '자켓/코트(숏)', '자켓/코트(롱)', '점퍼', '베스트(패딩조끼)'],
    '상의': ['티셔츠(긴소매)', '티셔츠(반소매)', '티셔츠(목폴라)', '민소매(조끼)', '블라우스(셔츠)'],
    '원피스': ['긴팔원피스', '반팔원피스', '민소매원피스', '목폴라원피스'],
    '패션소품': ['가방', '신발'],
    '팬츠': ['긴바지', '반바지', '점프수트'],
    '스커트': ['미니스커트', '롱스커트'],
  };

  static const List<String> shoppingMalls = ['UNBUTTY', 'MYUARIN', 'NONBETTER'];
}