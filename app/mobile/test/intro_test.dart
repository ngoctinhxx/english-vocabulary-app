import 'package:english_vocabulary_app/main.dart';
import 'package:english_vocabulary_app/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Intro can be skipped and does not replay on auth changes', (
    tester,
  ) async {
    final provider = AppProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const VocabularyApp(),
      ),
    );
    expect(find.text('Bỏ qua'), findsOneWidget);
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập'), findsOneWidget);
    provider.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.text('Bỏ qua'), findsNothing);
  });

  testWidgets('Intro automatically enters the app on each new launch', (
    tester,
  ) async {
    for (var launch = 0; launch < 2; launch++) {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AppProvider(),
          child: VocabularyApp(key: ValueKey(launch)),
        ),
      );
      expect(find.text('Bỏ qua'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 3500));
      await tester.pumpAndSettle();
      expect(find.text('Đăng nhập'), findsOneWidget);
    }
  });
}
