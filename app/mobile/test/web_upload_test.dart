import 'dart:typed_data';

import 'package:english_vocabulary_app/services/api_service.dart';
import 'package:english_vocabulary_app/services/http/api_exception.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => FlutterSecureStorage.setMockInitialValues({'token': 'test-token'}),
  );

  for (final fixture in [
    ('jpeg', <int>[255, 216, 255, 224]),
    ('png', <int>[137, 80, 78, 71, 13, 10, 26, 10]),
  ]) {
    test('Web upload sends explicit image/${fixture.$1} from bytes', () async {
      var sent = false;
      final api = ApiService(
        client: MockClient((request) async {
          sent = true;
          expect(request.headers['Authorization'], 'Bearer test-token');
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data'),
          );
          expect(
            String.fromCharCodes(request.bodyBytes),
            contains('content-type: image/${fixture.$1}'),
          );
          return http.Response('{"detections":[]}', 200);
        }),
      );
      final image = XFile.fromData(
        Uint8List.fromList(fixture.$2),
        name: 'browser-upload',
        mimeType: 'application/octet-stream',
      );
      expect(await api.detect(image), isEmpty);
      expect(sent, isTrue);
    });
  }

  test(
    'Unsupported and oversized uploads stop before a network request',
    () async {
      final api = ApiService(
        client: MockClient(
          (_) async => fail('Upload must be rejected locally'),
        ),
      );
      await expectLater(
        api.detect(
          XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'bad.jpg'),
        ),
        throwsA(isA<ApiException>()),
      );
      final bytes = Uint8List(5 * 1024 * 1024 + 1)
        ..setRange(0, 3, [255, 216, 255]);
      await expectLater(
        api.detect(XFile.fromData(bytes, name: 'large.jpg')),
        throwsA(isA<ApiException>()),
      );
    },
  );
}
