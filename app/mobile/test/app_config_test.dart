import 'package:english_vocabulary_app/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default API URL targets Android emulator host', () {
    expect(AppConfig.apiBaseUrl, 'http://10.0.2.2:3000/api');
  });
}
