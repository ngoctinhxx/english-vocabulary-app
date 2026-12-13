import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/app_provider.dart';
import '../../../shared/icons/app_icon.dart';

class LearningPath extends StatelessWidget {
  const LearningPath({
    required this.app,
    required this.onDiscover,
    required this.onWords,
    required this.onQuiz,
    super.key,
  });
  final AppProvider app;
  final VoidCallback onDiscover, onWords, onQuiz;
  @override
  Widget build(BuildContext context) {
    final total = (app.stats['total_words'] as num?)?.toInt() ?? 0;
    final quizzes = (app.stats['quiz_attempts'] as num?)?.toInt() ?? 0;
    final steps = [
      (
        '01',
        'Khám phá',
        'Chọn ảnh, tìm từ mới',
        Icons.camera_alt_outlined,
        total > 0,
        onDiscover,
      ),
      (
        '02',
        'Tạo bộ từ',
        '$total từ đã lưu · Từ 4 từ để ôn tập',
        Icons.bookmarks_outlined,
        total >= 4,
        onWords,
      ),
      (
        '03',
        'Ghi nhớ',
        '$quizzes lượt trắc nghiệm đã hoàn thành',
        Icons.bolt_rounded,
        quizzes > 0,
        onQuiz,
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hành trình của bạn',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 6),
          const Text(
            'Từ những điều nhìn thấy đến những từ nhớ lâu.',
            style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.8),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (_, box) {
              final wide = box.maxWidth >= 700;
              final cards = steps
                  .map(
                    (step) => Material(
                      color: step.$5
                          ? const Color(0xFFF1F8E7)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: step.$6,
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: step.$5
                                    ? AppColors.lime
                                    : AppColors.mint,
                                child: AppIcon(
                                  step.$5 ? Icons.check_rounded : step.$4,
                                  size: 19,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${step.$1}  ${step.$2}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      step.$3,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.muted,
                                        height: 1.7,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!wide)
                                const AppIcon(
                                  Icons.chevron_right,
                                  size: 17,
                                  color: AppColors.muted,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList();
              return wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(child: cards[i]),
                        ],
                      ],
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          cards[i],
                        ],
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }
}
