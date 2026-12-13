import 'package:english_vocabulary_app/core/theme/app_theme.dart';
import 'package:english_vocabulary_app/providers/app_provider.dart';
import 'package:english_vocabulary_app/screens/quiz/random_image_quiz_screen.dart';
import 'package:english_vocabulary_app/services/api_service.dart';
import 'package:english_vocabulary_app/services/http/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class TestImageQuizApi extends ApiService {
  TestImageQuizApi({this.available = 5, this.failFirstFinish = false});
  final int available;
  final bool failFirstFinish;
  int generated = 0, answers = 0, finishes = 0;
  @override
  Future<Map<String, dynamic>> randomImageQuizStatus() async => {
    'ready': available >= 5,
    'available_questions': available,
  };
  @override
  Future<Map<String, dynamic>> generateRandomImageQuiz() async {
    generated++;
    return {
      'attempt_id': 'attempt',
      'question_count': available,
      'notice': available < 10 ? 'Bài này có $available câu thay vì 10.' : null,
      'questions': List.generate(
        available,
        (i) => {
          'question_id': '$i',
          'image_url': '/quiz-images/test-$i.jpg',
          'normalized_bbox': <double>[],
          'aspect_ratio': 4 / 3,
          'options': ['word$i', 'other${i}a', 'other${i}b'],
        },
      ),
    };
  }

  @override
  Future<Map<String, dynamic>> answerRandomImageQuiz(
    String attemptId,
    String questionId,
    String choice,
    int elapsedMs,
  ) async {
    answers++;
    return {
      'selected_choice': choice,
      'correct_choice': 'A',
      'correct_word': 'word$questionId',
      'meaning_vi': 'Nghĩa $questionId',
      'is_correct': choice == 'A',
    };
  }

  @override
  Future<Map<String, dynamic>> finishRandomImageQuiz(String attemptId) async {
    finishes++;
    if (failFirstFinish && finishes == 1) throw ApiException('Mất kết nối');
    return {'correct_answers': available, 'total_questions': available};
  }
}

class TestLearner extends AppProvider {
  @override
  Future<void> loadDashboard() async {}
}

Widget app(TestImageQuizApi api) => ChangeNotifierProvider<AppProvider>(
  create: (_) => TestLearner(),
  child: MaterialApp(
    theme: AppTheme.light,
    home: RandomImageQuizScreen(api: api),
  ),
);

Future<void> tapVisible(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    180,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'A bank below five questions shows the update message and disables starting',
    (tester) async {
      final api = TestImageQuizApi(available: 4);
      await tester.pumpWidget(app(api));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Chưa đủ 5 câu hợp lệ'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Chưa đủ 5 câu hợp lệ'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Bóc đề ngẫu nhiên'),
      );
      expect(button.onPressed, isNull);
      expect(api.generated, 0);
    },
  );

  testWidgets(
    'A five-question test offers ABC and shows the server feedback and saved result',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = TestImageQuizApi();
      await tester.pumpWidget(app(api));
      await tester.pumpAndSettle();
      await tapVisible(tester, 'Bóc đề ngẫu nhiên');
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsNothing);
      for (var i = 0; i < 5; i++) {
        await tapVisible(tester, 'word$i');
        expect(find.textContaining('Chính xác!'), findsOneWidget);
        await tapVisible(tester, i == 4 ? 'Lưu kết quả' : 'Câu tiếp theo');
      }
      expect(find.text('5/5'), findsOneWidget);
      expect(api.answers, 5);
      expect(api.finishes, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'A failed result save can be retried without answering the questions again',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = TestImageQuizApi(failFirstFinish: true);
      await tester.pumpWidget(app(api));
      await tester.pumpAndSettle();
      await tapVisible(tester, 'Bóc đề ngẫu nhiên');
      for (var i = 0; i < 5; i++) {
        await tapVisible(tester, 'word$i');
        await tapVisible(tester, i == 4 ? 'Lưu kết quả' : 'Câu tiếp theo');
      }
      expect(find.textContaining('Chưa lưu được kết quả'), findsOneWidget);
      await tapVisible(tester, 'Lưu kết quả');
      expect(find.text('5/5'), findsOneWidget);
      expect(api.answers, 5);
      expect(api.finishes, 2);
    },
  );

  testWidgets('The random image test fits a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(TestImageQuizApi()));
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Bóc đề ngẫu nhiên');
    expect(find.text('word0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
