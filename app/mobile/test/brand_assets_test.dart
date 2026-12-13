import 'package:english_vocabulary_app/core/brand/app_brand.dart';
import 'package:english_vocabulary_app/shared/icons/app_icon.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All mapped Lucide icons, brand variants and license notices are bundled',
    () async {
      for (final icon in AppIcon.assets.values.toSet()) {
        expect(
          await rootBundle.loadString('assets/icons/lucide/$icon.svg'),
          contains('<svg'),
        );
      }
      expect(await rootBundle.loadString(AppBrand.mark), contains('<svg'));
      expect(await rootBundle.loadString(AppBrand.lightMark), contains('<svg'));
      expect(
        await rootBundle.loadString('assets/icons/lucide/LICENSE'),
        contains('ISC License'),
      );
      expect(
        await rootBundle.loadString('assets/fonts/OFL.txt'),
        contains('SIL OPEN FONT LICENSE'),
      );
    },
  );
}
