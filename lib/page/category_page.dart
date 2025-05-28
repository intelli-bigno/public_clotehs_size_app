import 'package:ddundddun/widgets/optimized_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:ddundddun/page/photo_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'package:ddundddun/functions/image_deletion_mixin.dart';
import 'package:ddundddun/widgets/shopping_mall_filter.dart';
import 'package:ddundddun/constants/app_constants.dart';

class CategoryPage extends StatelessWidget {
  final String category;
  final String subCategory;

  const CategoryPage(
      {super.key, required this.category, required this.subCategory});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoryPageModel(category, subCategory),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.grey,
          title: Text('$category - $subCategory',
              style: TextStyle(
                  fontFamily: AppConstants.koreanFont,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          actions: [
            Consumer<CategoryPageModel>(
              builder: (context, model, child) => IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: model.isSelectionMode
                    ? model.deleteImages
                    : model.toggleSelectionMode,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildFilterCheckboxes(),
            Expanded(
              child: Consumer<CategoryPageModel>(
                builder: (context, model, child) {
                  if (model.isLoading && model.imageDataList.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (model.hasError) {
                    return Center(child: Text('Error: ${model.errorMessage}'));
                  } else {
                    final imageDataList = model.imageDataList;
                    if (imageDataList.isEmpty) {
                      return Center(
                          child: const Text('해당 카테고리에 저장된 사진이 없습니다.',
                              style:
                                  const TextStyle(fontFamily: 'KoreanFamily')));
                    }
                    return NotificationListener<ScrollNotification>(
                      onNotification: (ScrollNotification scrollInfo) {
                        if (!model.isLoading &&
                            scrollInfo.metrics.pixels ==
                                scrollInfo.metrics.maxScrollExtent) {
                          model.loadImageData();
                        }
                        return true;
                      },
                      child: GridView.builder(
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: AppConstants.imageGridColumns,
                          crossAxisSpacing: 1,
                          mainAxisSpacing: 1,
                        ),
                        padding: EdgeInsets.all(10),
                        itemCount: imageDataList.length + 1,
                        itemBuilder: (context, index) {
                          if (index < imageDataList.length) {
                            final imageData = imageDataList[index];
                            final imageUrl = imageData['url'];
                            final imageId = imageData['id'];
                            final category = imageData['subCategory'];
                            final isSelected = model.isImageSelected(imageId);
                            return GestureDetector(
                              onTap: model.isSelectionMode
                                  ? () => model.selectImage(imageId)
                                  : () => _openPhotoPage(
                                      context, imageUrl, category, imageId),
                              child: Stack(
                                children: [
                                  OptimizedCachedImage(imageUrl: imageUrl),
                                  if (model.isSelectionMode)
                                    Positioned(
                                      top: 5,
                                      right: 5,
                                      child: Icon(
                                        isSelected
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                        color: isSelected
                                            ? Colors.green
                                            : Colors.white,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          } else if (model.isLoading) {
                            return Center(child: CircularProgressIndicator());
                          } else {
                            return SizedBox.shrink();
                          }
                        },
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openPhotoPage(
      BuildContext context, String imageUrl, String category, String imageId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PhotoPage(imageUrl: imageUrl, category: category, imageId: imageId),
      ),
    );
  }

  Widget _buildFilterCheckboxes() {
    return Consumer<CategoryPageModel>(
      builder: (context, model, child) {
        return ShoppingMallFilter(
          selectedFilters: model.selectedFilters,
          onFilterToggle: model.toggleFilter,
        );
      },
    );
  }
}

class CategoryPageModel extends ChangeNotifier with ImageDeletionMixin {
  final String category;
  final String subCategory;
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  List<Map<String, dynamic>> imageDataList = [];
  bool isSelectionMode = false;
  final Set<String> selectedImageIds = {};

  // 필터링을 위한 변수
  List<String> selectedFilters = [];

  CategoryPageModel(this.category, this.subCategory) {
    loadImageData();
  }

  // 최신 필터 + 스크롤 시 추가 데이터 로드
  Timestamp? _lastTimestamp;
  String? _lastDocumentId;
  Map<String, Map<String, dynamic>> _imageDataMap = {};

  Future<void> loadImageData() async {
    try {
      final newImageDataList = await _getImageDataList(category, subCategory);
      newImageDataList.forEach((imageData) {
        _imageDataMap[imageData['id']] = imageData;
      });
      imageDataList = _imageDataMap.values.toList();
      isLoading = false;
      notifyListeners();
    } catch (error) {
      isLoading = false;
      hasError = true;
      errorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> _getImageDataList(
      String category, String subCategory) async {
    Query query = FirebaseFirestore.instance
        .collection('images')
        .where('category', isEqualTo: category)
        .where('subCategory', isEqualTo: subCategory)
        .orderBy('timestamp', descending: true);

    if (selectedFilters.isNotEmpty) {
      query = query.where('shoppingMalls', arrayContainsAny: selectedFilters);
    }

    if (_lastTimestamp != null && _lastDocumentId != null) {
      final lastDocumentSnapshot = await FirebaseFirestore.instance
          .collection('images')
          .doc(_lastDocumentId)
          .get();

      query = query.startAfterDocument(lastDocumentSnapshot);
    }

    query = query.limit(AppConstants.categoryLoadCount);

    final querySnapshot = await query.get();

    if (querySnapshot.docs.isNotEmpty) {
      _lastTimestamp = querySnapshot.docs.last['timestamp'] as Timestamp?;
      _lastDocumentId = querySnapshot.docs.last.id;
    }

    print('Last timestamp: $_lastTimestamp');
    print('Last document ID: $_lastDocumentId');
    print('Number of documents: ${querySnapshot.docs.length}');

    final imageDataList = querySnapshot.docs
        .map((doc) => {
              'id': doc.id,
              'url': (doc.data() as Map<String, dynamic>?)?['url'],
              'category': (doc.data() as Map<String, dynamic>?)?['category'],
              'subCategory':
                  (doc.data() as Map<String, dynamic>?)?['subCategory'],
              'timestamp': (doc.data() as Map<String, dynamic>?)?['timestamp'],
            })
        .toList()
        .cast<Map<String, dynamic>>();

    return imageDataList;
  }

  void toggleFilter(String filter) {
    if (selectedFilters.contains(filter)) {
      selectedFilters.remove(filter);
    } else {
      selectedFilters.add(filter);
    }
    _imageDataMap.clear();
    imageDataList.clear();
    _lastTimestamp = null;
    _lastDocumentId = null;
    loadImageData();
  }

  void toggleSelectionMode() {
    isSelectionMode = !isSelectionMode;
    selectedImageIds.clear();
    notifyListeners();
  }

  void selectImage(String imageId) {
    if (selectedImageIds.contains(imageId)) {
      selectedImageIds.remove(imageId);
    } else {
      selectedImageIds.add(imageId);
    }
    notifyListeners();
  }

  bool isImageSelected(String imageId) {
    return selectedImageIds.contains(imageId);
  }

  Future<void> deleteImages() async {
    final confirm = await showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        title:
            Text('사진 삭제', style: TextStyle(fontFamily: AppConstants.koreanFont)),
        content: Text('선택한 이미지를 삭제하시겠습니까?',
            style: TextStyle(fontFamily: AppConstants.koreanFont)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child:
                Text('취소', style: TextStyle(fontFamily: AppConstants.koreanFont)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child:
                Text('삭제', style: TextStyle(fontFamily: AppConstants.koreanFont)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      int successCount = 0;
      int failCount = 0;
      
      for (final imageId in selectedImageIds) {
        final doc = await FirebaseFirestore.instance
            .collection('images')
            .doc(imageId)
            .get();
        final url = doc.data()?['url'] as String? ?? '';

        if (url.isNotEmpty) {
          final result = await deleteCloudinaryImage(url, imageId);
          if (result.isSuccess) {
            successCount++;
          } else {
            failCount++;
            print('이미지 삭제 실패: ${result.error}');
          }
        }
      }

      selectedImageIds.clear();
      isSelectionMode = false;
      await loadImageData();
      
      // 사용자에게 결과 알림
      if (navigatorKey.currentContext != null) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('삭제 완료: 성공 $successCount개${failCount > 0 ? ', 실패 $failCount개' : ''}'),
            duration: AppConstants.snackBarDuration,
          ),
        );
      }
    }
  }
}
