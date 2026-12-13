import 'package:material_ui/material_ui.dart';

import '../../core/brand/app_brand.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/icons/app_icon.dart';
import '../../shared/widgets/brand_visual.dart';
import '../../shared/widgets/learning_layout.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Về VocaLens')),
    body: ContentWidth(
      width: 640,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(child: BrandMark(size: 88)),
          const SizedBox(height: 20),
          const Text(
            AppBrand.name,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            AppBrand.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 24),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(22),
              child: Text(
                'Học từ vựng từ thế giới quanh bạn: chọn ảnh, khám phá từ mới, nghe phát âm và tạo bộ sưu tập riêng. Ôn lại bằng thẻ ghi nhớ hoặc thử thách bản thân với trắc nghiệm.',
                style: TextStyle(height: 1.9),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              isThreeLine: true,
              leading: AppIcon(Icons.info_outline, color: AppColors.primary),
              title: Text('Học với sự kiểm chứng'),
              subtitle: Text(
                'Nhận diện hỗ trợ 80 loại vật thể phổ biến. Kết quả có thể nhầm; hãy kiểm tra trước khi lưu từ.',
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Thiết kế & tài nguyên',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 12),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: AppIcon(
              Icons.auto_awesome_rounded,
              color: AppColors.primary,
            ),
            title: Text('Lucide Icons'),
            subtitle: Text('Bộ icon mã nguồn mở · Giấy phép ISC'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: AppIcon(Icons.menu_book_rounded, color: AppColors.primary),
            title: Text('Be Vietnam Pro'),
            subtitle: Text('Font hỗ trợ tiếng Việt · SIL Open Font License'),
          ),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: AppBrand.name,
              applicationVersion: '1.0.0',
              applicationIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: BrandMark(size: 60),
              ),
            ),
            icon: const AppIcon(Icons.verified_user_outlined, size: 18),
            label: const Text('Giấy phép nguồn mở'),
          ),
          const SizedBox(height: 28),
          const Text(
            'Phiên bản 1.0.0 · Học từ những điều thật',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}
