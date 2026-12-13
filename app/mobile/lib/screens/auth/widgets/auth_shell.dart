import '../../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/brand_visual.dart';

class AuthShell extends StatelessWidget {
  const AuthShell({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final form = Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 48 : 24,
                vertical: 36,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Reveal(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          BrandMark(size: 36),
                          SizedBox(width: 10),
                          Text(
                            'VocaLens',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 44),
                      child,
                      const SizedBox(height: 32),
                      const Text(
                        'Học một chút mỗi ngày. Tiến xa hơn mỗi ngày.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          if (!wide) return form;
          return Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF7768EE), Color(0xFF4739BB)],
                      ),
                    ),
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(40),
                        child: Reveal(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .13),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: const Text(
                                  'MỖI NGÀY MỘT KHÁM PHÁ',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 26),
                              const Text(
                                'Một thế giới mới.\nMột từ mới.\nMột phiên bản tốt hơn.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  height: 1.45,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.7,
                                ),
                              ),
                              const Center(child: WordOrbit()),
                              const Text(
                                'Biến những điều quen thuộc thành vốn từ của bạn.',
                                style: TextStyle(
                                  color: Color(0xFFDFDAFF),
                                  fontSize: 14,
                                  height: 1.8,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Wrap(
                                spacing: 18,
                                runSpacing: 10,
                                children: [
                                  _Feature(
                                    Icons.camera_alt_outlined,
                                    'Học qua hình ảnh',
                                  ),
                                  _Feature(
                                    Icons.headphones_rounded,
                                    'Nghe phát âm',
                                  ),
                                  _Feature(
                                    Icons.bolt_rounded,
                                    'Ôn tập thông minh',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(child: form),
            ],
          );
        },
      ),
    ),
  );
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon(icon, color: AppColors.lime, size: 17),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
    ],
  );
}
