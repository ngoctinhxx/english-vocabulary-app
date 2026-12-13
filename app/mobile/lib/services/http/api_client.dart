import 'dart:async';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient extends http.BaseClient {
  final http.Client _inner = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      return await _inner.send(request).timeout(const Duration(seconds: 70));
    } on TimeoutException {
      throw ApiException('Máy chủ phản hồi quá lâu. Hãy thử lại.');
    } on http.ClientException {
      throw ApiException('Kết nối bị gián đoạn. Hãy thử lại.');
    }
  }

  @override
  void close() => _inner.close();
}
