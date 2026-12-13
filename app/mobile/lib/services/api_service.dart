import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/app_config.dart';
import 'http/api_client.dart';
import 'http/api_exception.dart';
import '../models/models.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? ApiClient();
  final http.Client _client;
  final _storage = const FlutterSecureStorage();
  Future<String?> get token => _storage.read(key: 'token');
  Future<Map<String, String>> _headers() async {
    final accessToken = await token;
    return {
      'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  dynamic _decode(http.Response response) {
    dynamic body;
    try {
      body = response.body.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(
        'Máy chủ trả dữ liệu không hợp lệ (${response.statusCode}).',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(body?['message'] ?? 'Có lỗi xảy ra.');
    }
    return body;
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final data = _decode(
      await _client.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      ),
    );
    await _storage.write(key: 'token', value: data['token']);
    return Map<String, dynamic>.from(data['user']);
  }

  Future<Map<String, dynamic>> register(
    String name,
    String username,
    String password,
  ) async {
    final data = _decode(
      await _client.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': name,
          'username': username,
          'password': password,
        }),
      ),
    );
    await _storage.write(key: 'token', value: data['token']);
    return Map<String, dynamic>.from(data['user']);
  }

  Future<void> logout() => _storage.delete(key: 'token');
  Future<Map<String, dynamic>> profile() async => Map<String, dynamic>.from(
    _decode(
      await _client.get(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/profile'),
        headers: await _headers(),
      ),
    ),
  );
  Future<List<Detection>> detect(XFile file) async {
    final bytes = await file.readAsBytes();
    final isJpeg =
        bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff;
    const pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];
    final isPng =
        bytes.length >= pngSignature.length &&
        List.generate(
          pngSignature.length,
          (i) => bytes[i] == pngSignature[i],
        ).every((matches) => matches);
    if (!isJpeg && !isPng) {
      throw ApiException('Chỉ hỗ trợ ảnh JPG, JPEG hoặc PNG.');
    }
    if (bytes.length > 5 * 1024 * 1024) {
      throw ApiException('Ảnh vượt quá 5 MB. Hãy chọn ảnh nhỏ hơn.');
    }
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('${AppConfig.apiBaseUrl}/detection'),
          )
          ..headers['Authorization'] = 'Bearer ${await token}'
          ..files.add(
            http.MultipartFile.fromBytes(
              'image',
              bytes,
              filename: file.name,
              contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
            ),
          );
    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);
    final data = _decode(response);
    return (data['detections'] as List)
        .map((item) => Detection.fromJson(item))
        .toList();
  }

  Future<List<SavedWord>> savedWords() async => (_decode(
    await _client.get(
      Uri.parse('${AppConfig.apiBaseUrl}/saved-words'),
      headers: await _headers(),
    ),
  ) as List).map((item) => SavedWord.fromJson(item)).toList();
  Future<void> saveWord(String id, {String? imageUrl}) async => _decode(
    await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}/saved-words'),
      headers: await _headers(),
      body: jsonEncode({'vocabulary_id': id, 'image_url': imageUrl}),
    ),
  );
  Future<void> updateSavedWord(String id, String status) async => _decode(
    await _client.patch(
      Uri.parse('${AppConfig.apiBaseUrl}/saved-words/$id'),
      headers: await _headers(),
      body: jsonEncode({'status': status}),
    ),
  );
  Future<void> deleteSavedWord(String id) async => _decode(
    await _client.delete(
      Uri.parse('${AppConfig.apiBaseUrl}/saved-words/$id'),
      headers: await _headers(),
    ),
  );
  Future<Map<String, dynamic>> statistics() async => Map<String, dynamic>.from(
    _decode(
      await _client.get(
        Uri.parse('${AppConfig.apiBaseUrl}/statistics'),
        headers: await _headers(),
      ),
    ),
  );
  Future<List<dynamic>> recommendations() async => List<dynamic>.from(
    _decode(
      await _client.get(
        Uri.parse('${AppConfig.apiBaseUrl}/recommendations'),
        headers: await _headers(),
      ),
    ),
  );
  Future<List<dynamic>> generateQuiz() async => List<dynamic>.from(
    _decode(
      await _client.post(
        Uri.parse('${AppConfig.apiBaseUrl}/quiz/generate'),
        headers: await _headers(),
        body: jsonEncode({'count': 5}),
      ),
    )['questions'],
  );
  Future<Map<String, dynamic>> submitQuiz(
    List<Map<String, dynamic>> answers,
  ) async => Map<String, dynamic>.from(
    _decode(
      await _client.post(
        Uri.parse('${AppConfig.apiBaseUrl}/quiz/submit'),
        headers: await _headers(),
        body: jsonEncode({'answers': answers}),
      ),
    ),
  );
  Future<List<dynamic>> quizHistory() async => List<dynamic>.from(
    _decode(
      await _client.get(
        Uri.parse('${AppConfig.apiBaseUrl}/quiz/history'),
        headers: await _headers(),
      ),
    ),
  );

  Future<Map<String, dynamic>> randomImageQuizStatus() async =>
      Map<String, dynamic>.from(
        _decode(
          await _client.get(
            Uri.parse('${AppConfig.apiBaseUrl}/quiz/random-images/status'),
            headers: await _headers(),
          ),
        ),
      );

  Future<Map<String, dynamic>> generateRandomImageQuiz() async =>
      Map<String, dynamic>.from(
        _decode(
          await _client.post(
            Uri.parse('${AppConfig.apiBaseUrl}/quiz/random-images/generate'),
            headers: await _headers(),
            body: jsonEncode({}),
          ),
        ),
      );

  Future<Map<String, dynamic>> answerRandomImageQuiz(
    String attemptId,
    String questionId,
    String choice,
    int elapsedMs,
  ) async => Map<String, dynamic>.from(
    _decode(
      await _client.post(
        Uri.parse(
          '${AppConfig.apiBaseUrl}/quiz/random-images/$attemptId/answer',
        ),
        headers: await _headers(),
        body: jsonEncode({
          'question_id': questionId,
          'selected_choice': choice,
          'response_time_ms': elapsedMs,
        }),
      ),
    ),
  );

  Future<Map<String, dynamic>> finishRandomImageQuiz(String attemptId) async =>
      Map<String, dynamic>.from(
        _decode(
          await _client.post(
            Uri.parse(
              '${AppConfig.apiBaseUrl}/quiz/random-images/$attemptId/finish',
            ),
            headers: await _headers(),
            body: jsonEncode({}),
          ),
        ),
      );
}
