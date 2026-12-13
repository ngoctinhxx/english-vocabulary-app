import 'dart:ui' show Size;

import 'package:english_vocabulary_app/main.dart';
import 'package:english_vocabulary_app/models/models.dart';
import 'package:english_vocabulary_app/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class DashboardFixture extends AppProvider {
  DashboardFixture() {
    user = {'full_name': 'Người học thử', 'username': 'student'};
  }
  @override
  Future<void> loadDashboard() async {}
}

void main() {
  test('Saved word retains the learner photo for detail and review', () {
    final saved = SavedWord.fromJson({
      '_id': 'saved-1',
      'status': 'learning',
      'image_url': 'data:image/jpeg;base64,photo',
      'vocabulary_id': {
        '_id': 'word-1',
        'word': 'apple',
        'label': 'apple',
        'meaning_vi': 'quả táo',
        'image_url': null,
      },
    });
    expect(saved.vocabulary.imageUrl, 'data:image/jpeg;base64,photo');
  });

  test('Detection accepts normalized coordinates and legacy responses', () {
    final detection = Detection.fromJson({
      'label': 'apple',
      'confidence': 0.8,
      'normalized_bbox': [0.1, 0.2, 0.8, 0.9],
      'aspect_ratio': 1.5,
    });
    expect(detection.normalizedBox, [0.1, 0.2, 0.8, 0.9]);
    expect(detection.aspectRatio, 1.5);
    expect(
      Detection.fromJson({'label': 'apple', 'confidence': 0.5}).normalizedBox,
      isEmpty,
    );
  });

  testWidgets('Empty login validates fields without sending a request', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider(),
        child: const VocabularyApp(showIntro: false),
      ),
    );
    await tester.ensureVisible(find.text('Đăng nhập'));
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Nhập tên đăng nhập của bạn.'), findsOneWidget);
    expect(find.text('Nhập mật khẩu của bạn.'), findsOneWidget);
  });

  testWidgets('Dashboard fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>(
        create: (_) => DashboardFixture(),
        child: const VocabularyApp(showIntro: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Khám phá bằng ảnh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
