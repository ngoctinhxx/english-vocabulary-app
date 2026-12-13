import 'package:english_vocabulary_app/main.dart';
import 'package:english_vocabulary_app/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RoleFixture extends AppProvider {
  RoleFixture(String role) {
    user = {'role': role, 'full_name': 'Tài khoản kiểm thử', 'username': role};
  }
  @override
  Future<void> loadDashboard() async {}
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  testWidgets(
    'Admin enters the management portal instead of the learner dashboard',
    (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>(
          create: (_) => RoleFixture('admin'),
          child: const VocabularyApp(showIntro: false),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mở web quản trị'), findsOneWidget);
      expect(find.text('Khám phá bằng ảnh'), findsNothing);
      await tester.tap(find.text('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(find.text('Đăng nhập'), findsOneWidget);
    },
  );

  testWidgets('Learner enters the learning dashboard', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>(
        create: (_) => RoleFixture('user'),
        child: const VocabularyApp(showIntro: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Khám phá bằng ảnh'), findsOneWidget);
    expect(find.text('Mở web quản trị'), findsNothing);
  });
}
