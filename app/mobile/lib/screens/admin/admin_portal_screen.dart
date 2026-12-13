import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../shared/icons/app_icon.dart';
import '../../shared/widgets/brand_visual.dart';
import '../../shared/widgets/learning_layout.dart';

class AdminPortalScreen extends StatelessWidget {
  const AdminPortalScreen({super.key});

  Uri get adminUrl =>
      Uri.parse(AppConfig.apiBaseUrl)
          .replace(path: '/admin/', query: null, fragment: null);

  Future<void> open(BuildContext context, [String? page]) async {
    try {
      if (!await launchUrl(
        adminUrl.replace(fragment: page),
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      )) {
        throw StateError('Browser unavailable');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Chưa mở được trình duyệt. Bạn có thể sao chép đường dẫn quản trị bên dưới.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('VocaLens · Quản trị'),
        actions: [
          TextButton.icon(
            onPressed: () => app.logout(),
            icon: const AppIcon(Icons.logout, size: 18),
            label: const Text('Đăng xuất'),
          ),
        ],
      ),
      body: ContentWidth(
        width: 960,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(size: 60),
                  const SizedBox(height: 24),
                  const Chip(
                    label: Text('TÀI KHOẢN QUẢN TRỊ'),
                    avatar: AppIcon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    side: BorderSide.none,
                    backgroundColor: AppColors.mint,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Xin chào, ${app.user?['full_name'] ?? 'quản trị viên'}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Không gian quản lý dành riêng cho admin',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Quản lý người dùng, kho từ vựng và hoạt động học tập trên web quản trị. Ứng dụng học từ dành cho tài khoản người học.',
                    style: TextStyle(color: AppColors.muted, height: 1.9),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => open(context),
                    icon: const AppIcon(Icons.grid_view_rounded, size: 19),
                    label: const Text('Mở web quản trị'),
                  ),
                  const SizedBox(height: 14),
                  SelectableText(
                    adminUrl.toString(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Đăng nhập bằng tài khoản quản trị trên web để tiếp tục.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 30),
                  LayoutBuilder(
                    builder: (_, box) {
                      final width = box.maxWidth >= 700
                          ? (box.maxWidth - 14) / 2
                          : box.maxWidth;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (final item in [
                            (
                              'users',
                              'Quản lý tài khoản',
                              'Tạo, chỉnh sửa, phân quyền và khóa/mở tài khoản.',
                              Icons.person_outline_rounded,
                            ),
                            (
                              'vocabularies',
                              'Kho từ vựng',
                              'Quản lý nghĩa tiếng Việt, IPA, ví dụ và nhãn nhận diện.',
                              Icons.menu_book_rounded,
                            ),
                            (
                              'quizzes',
                              'Kết quả học tập',
                              'Xem lịch sử ôn và đáp án từng câu của người học.',
                              Icons.insights_rounded,
                            ),
                            (
                              'system',
                              'Trạng thái hệ thống',
                              'Kiểm tra API, cơ sở dữ liệu và dịch vụ nhận diện.',
                              Icons.verified_user_outlined,
                            ),
                          ])
                            SizedBox(
                              width: width,
                              child: HoverSurface(
                                onTap: () => open(context, item.$1),
                                child: Padding(
                                  padding: const EdgeInsets.all(22),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppIcon(
                                        item.$4,
                                        color: AppColors.primary,
                                        size: 27,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        item.$2,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.$3,
                                        style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12,
                                          height: 1.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
