import 'package:english_vocabulary_app/core/theme/app_theme.dart';
import 'package:english_vocabulary_app/models/models.dart';
import 'package:english_vocabulary_app/providers/app_provider.dart';
import 'package:english_vocabulary_app/screens/vocabulary/flashcards_screen.dart';
import 'package:english_vocabulary_app/screens/vocabulary/saved_words_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

AppProvider learner() => AppProvider()
  ..savedWords = [
    SavedWord(
      id: 'saved-apple',
      vocabulary: Vocabulary(
        id: 'apple',
        word: 'apple',
        label: 'apple',
        meaningVi: 'quả táo',
        exampleEn: 'This is an apple.',
      ),
      status: 'learning',
    ),
    SavedWord(
      id: 'saved-cup',
      vocabulary: Vocabulary(
        id: 'cup',
        word: 'cup',
        label: 'cup',
        meaningVi: 'cái cốc',
      ),
      status: 'mastered',
    ),
  ];

Widget app(Widget screen) => ChangeNotifierProvider.value(
  value: learner(),
  child: MaterialApp(theme: AppTheme.light, home: screen),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (_) async => 1,
        ),
  );

  testWidgets(
    'Flashcards flip saved vocabulary and reset the face on navigation',
    (tester) async {
      await tester.pumpWidget(app(const FlashcardsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('apple'), findsOneWidget);
      await tester.tap(find.text('Chạm để lật thẻ'));
      await tester.pumpAndSettle();
      expect(find.text('quả táo'), findsOneWidget);
      expect(find.text('This is an apple.'), findsOneWidget);
      await tester.ensureVisible(find.text('Thẻ tiếp theo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thẻ tiếp theo'));
      await tester.pumpAndSettle();
      expect(find.text('cup'), findsOneWidget);
      expect(find.text('Thẻ 2/2'), findsOneWidget);
      expect(find.text('quả táo'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Saved-word filters and search combine without changing the collection',
    (tester) async {
      await tester.pumpWidget(app(const SavedWordsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đã thuộc (1)'));
      await tester.pumpAndSettle();
      expect(find.text('cup'), findsOneWidget);
      expect(find.text('apple'), findsNothing);
      await tester.enterText(find.byType(TextField), 'không có');
      await tester.pumpAndSettle();
      expect(find.text('Chưa tìm thấy từ này'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.text('Tất cả (2)'));
      await tester.pumpAndSettle();
      expect(find.text('apple'), findsOneWidget);
      expect(find.text('cup'), findsOneWidget);
    },
  );

  testWidgets('Flashcards fit a small phone with large Vietnamese text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(const FlashcardsScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
