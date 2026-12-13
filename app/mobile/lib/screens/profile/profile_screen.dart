import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/learning_layout.dart';
import '../../shared/widgets/brand_visual.dart';
import 'about_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ContentWidth(
        width: 600,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Center(child: Reveal(child: BrandMark(size: 88))),
            const SizedBox(height: 20),
            Text(
              app.user?['full_name'] ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '@${app.user?['username'] ?? ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Center(
              child: Chip(
                backgroundColor: AppColors.mint,
                side: BorderSide.none,
                avatar: const AppIcon(
                  Icons.verified_user_outlined,
                  color: AppColors.primary,
                  size: 16,
                ),
                label: Text(
                  app.user?['role'] == 'admin' ? 'Quản trị viên' : 'Người học',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Card(
              child: ListTile(
                leading: const AppIcon(Icons.bookmark),
                title: const Text('Từ đã lưu'),
                trailing: Text('${app.stats['total_words'] ?? 0}'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const AppIcon(Icons.quiz),
                title: const Text('Lượt ôn tập'),
                trailing: Text('${app.stats['quiz_attempts'] ?? 0}'),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const AppIcon(Icons.info_outline),
                title: const Text('Về VocaLens'),
                trailing: const AppIcon(Icons.chevron_right, size: 18),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                await app.logout();
                if (context.mounted) Navigator.pop(context);
              },
              icon: const AppIcon(Icons.logout),
              label: const Text('Đăng xuất'),
            ),
          ],
        ),
      ),
    );
  }
}
