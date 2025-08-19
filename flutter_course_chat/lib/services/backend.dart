import 'package:dio/dio.dart';

class BackendService {
  BackendService({
    required this.url,
    this.useSSL = false,
  });

  final String url;
  final bool useSSL;
  final Dio _dio = Dio();

  Future<bool> sendMessagePushNotifications({
    required String title,
    required String body,
  }) async {
    try {
      await _dio.post(
        '${useSSL ? 'https' : 'http'}://$url/send-to-all',
        data: {
          'title': title,
          'body': body,
        },
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}

final backendService = BackendService(
  url: 'localhost:3000',
);
