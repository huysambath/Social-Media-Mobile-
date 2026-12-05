import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/core/network/api_client.dart';
import 'package:flutter_basic/core/utils/json_utils.dart';

class ImageUploadService {
  ImageUploadService({ApiClient? client}) {
    _client = client ?? ApiClient();
  }

  late final ApiClient _client;

  Future<String> uploadImage({
    required String fileName,
    String? filePath,
    Uint8List? fileBytes,
  }) async {
    final file = await _buildUploadFile(
      fileName: fileName,
      filePath: filePath,
      fileBytes: fileBytes,
    );

    final response = await _client.dio.post(
      ApiConstants.uploadImagePath,
      data: FormData.fromMap({'file': file}),
      options: await _client.authOptions(
        contentType: Headers.multipartFormDataContentType,
      ),
    );

    final imageUrl = _findImageUrl(response.data);
    if (imageUrl.isEmpty) {
      throw StateError('Upload response did not include an image URL');
    }

    return imageUrl;
  }

  Future<String> uploadVideo({
    required String fileName,
    String? filePath,
    Uint8List? fileBytes,
  }) async {
    final file = await _buildUploadFile(
      fileName: fileName,
      filePath: filePath,
      fileBytes: fileBytes,
    );

    final response = await _client.dio.post(
      ApiConstants.uploadVideoPath,
      data: FormData.fromMap({'video': file}),
      options: await _client.authOptions(
        contentType: Headers.multipartFormDataContentType,
      ),
    );

    final videoUrl = _findMediaUrl(response.data, mediaType: 'video');
    if (videoUrl.isEmpty) {
      throw StateError('Upload response did not include a video URL');
    }

    return videoUrl;
  }

  Future<MultipartFile> _buildUploadFile({
    required String fileName,
    String? filePath,
    Uint8List? fileBytes,
  }) async {
    if (fileBytes != null) {
      return MultipartFile.fromBytes(fileBytes, filename: fileName);
    }

    if (filePath != null && filePath.isNotEmpty) {
      return MultipartFile.fromFile(filePath, filename: fileName);
    }

    throw StateError('Selected image file is not available');
  }

  String _findImageUrl(dynamic responseData) {
    return _findMediaUrl(responseData, mediaType: 'image');
  }

  String _findMediaUrl(dynamic responseData, {required String mediaType}) {
    final json = readMap(responseData);
    final mediaKey = '${mediaType}_url';

    final directUrl = json['url'] ?? json[mediaKey];
    if (directUrl is String) return directUrl;

    final data = readMap(json['data']);
    final nestedUrl = data['url'] ?? data[mediaKey];
    if (nestedUrl is String) return nestedUrl;

    return '';
  }
}
