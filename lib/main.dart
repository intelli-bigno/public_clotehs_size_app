import 'package:flutter/material.dart';
import 'package:ddundddun/page/category_selection_page.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ddundddun/page/recent_photos_page.dart';
import 'package:ddundddun/functions/refresh_count_file_categories.dart';
import 'package:ddundddun/page/delete/delete_weekend_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:ddundddun/models/radio_view_model.dart';
import 'package:ddundddun/constants/app_categories.dart';
import 'package:ddundddun/services/image_service.dart';
import 'package:ddundddun/constants/app_constants.dart';
import 'package:ddundddun/utils/result.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp();
  PaintingBinding.instance.imageCache.maximumSize = AppConstants.imageCacheMaxSize;
  PaintingBinding.instance.imageCache.maximumSizeBytes = AppConstants.imageCacheSizeBytes;
  runApp(
    ChangeNotifierProvider(
      create: (context) => RadioViewModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Size App',
      theme: ThemeData(
        fontFamily: AppConstants.englishFont,
        primarySwatch: Colors.blue,
        textTheme: const TextTheme(
          titleMedium: TextStyle(fontFamily: AppConstants.koreanFont), // 디버그 배너 폰트 변경
        ),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _countFileCategories = RefreshCountFileCategories(); // 카테고리 파일 개수 새로고침

  late RecentPhotosPageModel _recentPhotosPageModel;
  final ImageService _imageService = ImageService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: 1,
    );
    _requestPermission();

    _recentPhotosPageModel = RecentPhotosPageModel();
    _recentPhotosPageModel.fetchImages();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _recentPhotosPageModel.dispose();
    _countFileCategories.dispose();
    super.dispose();
  }


  // 카메라 및 사진, 저장소 접근 권한 요청
  Future<void> _requestPermission() async {
    final status = await [
      Permission.camera,
      Permission.photos,
    ].request();

    if (status[Permission.camera]!.isDenied ||
        status[Permission.photos]!.isDenied) {
      // 권한이 거부되면 추가적인 안내를 제공
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title:
              const Text("필요한 권한", style: TextStyle(fontFamily: 'KoreanFont')),
          content: const Text("앱에서 필요한 권한이 거부되었습니다. 설정에서 권한을 허용해주세요.",
              style: TextStyle(fontFamily: 'KoreanFont')),
          actions: [
            TextButton(
              onPressed: () {
                openAppSettings(); // 사용자가 앱 설정 페이지로 이동시키는 함수
                Navigator.of(context).pop();
              },
              child: const Text("설정으로 이동",
                  style: TextStyle(fontFamily: 'KoreanFont')),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child:
                  const Text("취소", style: TextStyle(fontFamily: 'KoreanFont')),
            ),
          ],
        ),
      );
    }
  }


  Future<void> _takePicture() async {
    final pickedImage = await _imageService.pickImageFromCamera();
    if (pickedImage != null) {
      await _showCategoryDialog(pickedImage.path);
    }
  }

  Future<void> _selectImageFromGallery() async {
    final pickedImage = await _imageService.pickImageFromGallery();
    if (pickedImage != null) {
      await _showCategoryDialog(pickedImage.path);
    }
  }

  Future<void> _showCategoryDialog(String imagePath) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Category'),
          content: SingleChildScrollView(
            child: ListBody(
              children: AppCategories.clothingCategories.entries.map((entry) {
                final category = entry.key;
                final subCategories = entry.value;
                return ExpansionTile(
                  title: Text(category,
                      style: TextStyle(fontFamily: AppConstants.koreanFont)),
                  children: subCategories.map((subCategory) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        _saveImage(imagePath, category, subCategory);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
                        child: Text(subCategory,
                            style: TextStyle(fontFamily: AppConstants.koreanFont)),
                      ),
                    );
                  }).toList(),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveImage(
      String imagePath, String category, String subCategory) async {
    // 로딩 다이얼로그 표시
    showDialog(
      context: context,
      barrierDismissible: false, // 바깥 클릭으로 닫기 방지
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                const Text(
                  '사진 저장 중...',
                  style: TextStyle(
                    fontFamily: AppConstants.koreanFont,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      final result = await _imageService.uploadAndSaveImage(
        imagePath: imagePath,
        category: category,
        subCategory: subCategory,
      );

      // 로딩 다이얼로그 닫기
      Navigator.pop(context);
      
      result.when(
        success: (imageUrl) async {

          // 저장 완료 메시지
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '" $category -> $subCategory "에 저장되었습니다.',
                style: TextStyle(fontFamily: AppConstants.koreanFont),
              ),
              duration: AppConstants.snackBarDuration,
            ),
          );

      // 이미지 미리보기 표시
      if (mounted) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            content: Image.network(
              imageUrl,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('확인',
                    style: TextStyle(fontFamily: AppConstants.koreanFont)),
              ),
            ],
          ),
        );
      }
        },
        failure: (error) {
          // 에러 메시지 표시
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error,
                style: TextStyle(fontFamily: AppConstants.koreanFont),
              ),
              backgroundColor: Colors.red,
              duration: AppConstants.errorSnackBarDuration,
            ),
          );
        },
      );
    } catch (e) {
      // 예상치 못한 에러
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppError.unknownError,
            style: TextStyle(fontFamily: AppConstants.koreanFont),
          ),
          backgroundColor: Colors.red,
          duration: AppConstants.errorSnackBarDuration,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _recentPhotosPageModel,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            '[ UN;BUTTY ] ... Size App',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          backgroundColor: Colors.black,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DeleteSelectionPage(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.grey),
              onPressed: () {
                setState(() {
                  _countFileCategories
                      .countFilesInCategories(AppCategories.clothingCategories);
                });
              },
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            RecentPhotosPage(),
            _buildHomeTab(),
            CategorySelectionPage(),
          ],
        ),
        bottomNavigationBar: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: TabBar(
            indicatorColor: Colors.black38,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            controller: _tabController,
            tabs: [
              const Tab(text: 'Recent'),
              const Tab(text: 'Home'),
              const Tab(text: 'Categories'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/logo2.png',
            width: 200,
            height: 120,
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _selectImageFromGallery,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[600],
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Gallery',
                  style: TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 20),
              ElevatedButton(
                onPressed: _takePicture,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[800],
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Camera',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
