import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'package:ddundddun/utils/result.dart';

class ImageService {
  static final ImageService _instance = ImageService._internal();
  factory ImageService() => _instance;
  ImageService._internal();

  final ImagePicker _picker = ImagePicker();

  /// 카메라에서 이미지 선택
  Future<XFile?> pickImageFromCamera() async {
    try {
      return await _picker.pickImage(source: ImageSource.camera);
    } catch (e) {
      print('카메라 이미지 선택 실패: $e');
      return null;
    }
  }

  /// 갤러리에서 이미지 선택
  Future<XFile?> pickImageFromGallery() async {
    try {
      return await _picker.pickImage(source: ImageSource.gallery);
    } catch (e) {
      print('갤러리 이미지 선택 실패: $e');
      return null;
    }
  }

  /// Cloudinary에 이미지 업로드
  Future<Result<String>> uploadImageToCloudinary(String imagePath, String folder) async {
    try {
      // 환경변수 검증
      final cloudName = dotenv.env['CLOUD_NAME'];
      final preset = dotenv.env['CLOUDINARY_PRESET'];
      
      if (cloudName == null || preset == null) {
        return Result.failure('환경 설정이 올바르지 않습니다');
      }
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload'),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imagePath,
        ),
      );

      request.fields.addAll({
        'upload_preset': preset,
        'folder': folder,
      });

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        final errorBody = json.decode(response.body);
        final errorMessage = errorBody['error']?['message'] ?? '업로드 실패';
        return Result.failure(errorMessage);
      }

      final responseData = json.decode(response.body);
      final imageUrl = responseData['secure_url'] as String?;
      
      if (imageUrl == null || imageUrl.isEmpty) {
        return Result.failure('이미지 URL을 받을 수 없습니다');
      }
      
      return Result.success(imageUrl);

    } on SocketException {
      return Result.failure(AppError.networkError);
    } catch (e) {
      print('클라우디너리 이미지 업로드 에러: $e');
      return Result.failure(AppError.uploadError);
    }
  }

  /// 이미지 정보를 Firestore에 저장
  Future<Result<void>> saveImageToFirestore({
    required String imageUrl,
    required String category,
    required String subCategory,
  }) async {
    try {
      final imageData = {
        'url': imageUrl,
        'category': category,
        'subCategory': subCategory,
        'timestamp': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('images').add(imageData);
      return Result.success(null);
    } on FirebaseException catch (e) {
      print('Firestore 에러: ${e.message}');
      return Result.failure(e.message ?? AppError.firebaseError);
    } catch (e) {
      print('Firestore 저장 실패: $e');
      return Result.failure(AppError.firebaseError);
    }
  }

  /// 이미지 업로드 및 저장 통합 처리
  Future<Result<String>> uploadAndSaveImage({
    required String imagePath,
    required String category,
    required String subCategory,
  }) async {
    try {
      // 1. Cloudinary에 업로드
      final cloudinaryPath = '$category/$subCategory';
      final uploadResult = await uploadImageToCloudinary(imagePath, cloudinaryPath);
      
      if (uploadResult.isFailure) {
        return Result.failure(uploadResult.error!);
      }
      
      final imageUrl = uploadResult.data!;

      // 2. Firestore에 저장
      final saveResult = await saveImageToFirestore(
        imageUrl: imageUrl,
        category: category,
        subCategory: subCategory,
      );
      
      if (saveResult.isFailure) {
        // Cloudinary에 업로드는 성공했지만 Firestore 저장 실패
        // TODO: Cloudinary에서 이미지 삭제 고려
        return Result.failure(saveResult.error!);
      }

      return Result.success(imageUrl);
    } catch (e) {
      print('이미지 업로드 및 저장 예외: $e');
      return Result.failure(AppError.unknownError);
    }
  }
}