import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;

class MinioService {
  MinioService({
    required this.endpoint,
    required this.accessKey,
    required this.secretKey,
    this.useSSL = false,
  });

  final String endpoint;
  final String accessKey;
  final String secretKey;
  final bool useSSL;
  final Dio _dio = Dio();

  Future<String?> uploadFile({
    required File file,
    required String bucketName,
    String? objectName,
  }) async {
    final fileName = objectName ?? path.basename(file.path);
    final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
    final url =
        '${useSSL ? 'https' : 'http'}://$endpoint/$bucketName/$fileName';
    try {
      await _dio.put(
        url,
        data: await file.readAsBytes(),
        options: Options(
          headers: {
            'Content-Type': mimeType,
          },
        ),
      );

      return url;
    } catch (e) {
      return null;
    }
  }
}

final minioService = MinioService(
  endpoint: 'localhost:9000',
  accessKey: 'minioadmin',
  secretKey: 'minioadmin',
);
