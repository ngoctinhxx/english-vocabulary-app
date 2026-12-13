import 'package:english_vocabulary_app/main.dart';
import 'package:english_vocabulary_app/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Login opens registration', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider(),
        child: const VocabularyApp(showIntro: false),
      ),
    );
    expect(find.text('Đăng nhập'), findsOneWidget);
    await tester.ensureVisible(find.text('Chưa có tài khoản? Đăng ký'));
    await tester.tap(find.text('Chưa có tài khoản? Đăng ký'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng ký'), findsWidgets);
  });
}
