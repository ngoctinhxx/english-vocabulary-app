import '../icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'brand_visual.dart';

class ContentWidth extends StatelessWidget {
  const ContentWidth({required this.child, this.width = 820, super.key});
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: SizedBox.expand(child: child),
    ),
  );
}

class LearningEmpty extends StatelessWidget {
  const LearningEmpty({
    required this.title,
    required this.message,
    this.icon = Icons.auto_stories_rounded,
    this.action,
    this.actionLabel,
    super.key,
  });
  final String title, message;
  final IconData icon;
  final VoidCallback? action;
  final String? actionLabel;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Reveal(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(32),
              ),
              child: AppIcon(icon, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.muted,
                  height: 1.9,
                  fontSize: 13,
                ),
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: action,
                icon: const AppIcon(Icons.arrow_forward_rounded, size: 18),
                label: Text(actionLabel ?? 'Khám phá ngay'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
