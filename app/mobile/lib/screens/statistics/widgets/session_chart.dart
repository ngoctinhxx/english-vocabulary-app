import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class SessionChart extends StatelessWidget {
  const SessionChart({required this.sessions, super.key});
  final List<dynamic> sessions;
  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) return const SizedBox.shrink();
    final recent = sessions.take(5).toList().reversed.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mỗi lượt ôn, một bước tiến',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tỉ lệ trả lời đúng trong các lượt ôn gần nhất.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.8,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < recent.length; i++)
                  Expanded(child: _bar(recent[i], i)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(dynamic session, int index) {
    final total = (session['total_questions'] as num?)?.toDouble() ?? 0;
    final correct = (session['correct_answers'] as num?)?.toDouble() ?? 0;
    final ratio = total > 0 ? (correct / total).clamp(0.0, 1.0) : 0.0;
    final date = session['created_at']?.toString() ?? '';
    final label = date.length >= 10
        ? '${date.substring(8, 10)}/${date.substring(5, 7)}'
        : 'Lượt ${index + 1}';
    return Semantics(
      label: '$label: ${correct.toInt()} trên ${total.toInt()} câu đúng',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Column(
          children: [
            Text(
              '${(ratio * 100).round()}%',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 110,
              constraints: const BoxConstraints(maxWidth: 44),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: ratio),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (_, value, __) => Container(
                  height: 110 * value,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
