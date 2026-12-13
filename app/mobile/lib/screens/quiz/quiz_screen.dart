import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/learning_layout.dart';
import '../../shared/widgets/vocabulary_image.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic>? questions;
  int index = 0;
  String? selected, error;
  bool saving = false;
  DateTime started = DateTime.now();
  final answers = <Map<String, dynamic>>[];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final app = context.read<AppProvider>();
      final words = await app.api.savedWords();
      if (!mounted) return;
      app.savedWords = words;
      final result = await app.api.generateQuiz();
      if (!mounted) return;
      setState(() {
        if (result.isEmpty) {
          error = 'Chưa có câu hỏi. Hãy lưu ít nhất 4 từ và thử lại.';
          return;
        }
        questions = result;
        started = DateTime.now();
      });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  void choose(String answer) {
    if (selected != null) return;
    setState(() {
      selected = answer;
      answers.add({
        'vocabulary_id': questions![index]['vocabulary_id'],
        'selected': answer,
        'response_time_ms': DateTime.now().difference(started).inMilliseconds,
      });
    });
  }

  Future<void> next() async {
    if (saving) return;
    if (index + 1 < questions!.length) {
      setState(() {
        index++;
        selected = null;
        started = DateTime.now();
      });
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    final app = context.read<AppProvider>();
    try {
      final result = await app.api.submitQuiz(answers);
      await app.loadDashboard();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Kết quả ôn tập'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .6, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack,
                builder: (_, value, __) => Transform.scale(
                  scale: value,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.mint,
                      shape: BoxShape.circle,
                    ),
                    child: const AppIcon(
                      Icons.emoji_events_outlined,
                      size: 42,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '${result['correct_answers']}/${questions!.length}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Kết quả đã được lưu vào lịch sử học tập.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.8,
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hoàn thành'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Chưa lưu được kết quả: $e. Hãy thử lại.';
          saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = questions;
    if (items == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ôn tập')),
        body: Center(
          child: error == null
              ? const CircularProgressIndicator()
              : LearningEmpty(
                  title: 'Cùng chuẩn bị cho buổi ôn tập',
                  message: error!,
                  icon: Icons.psychology_outlined,
                  action: () => Navigator.pop(context),
                  actionLabel: 'Quay lại học từ',
                ),
        ),
      );
    }
    final q = items[index];
    final word = context
        .read<AppProvider>()
        .savedWords
        .firstWhere((s) => s.vocabulary.id == q['vocabulary_id'])
        .vocabulary
        .word;
    return Scaffold(
      appBar: AppBar(title: Text('Câu ${index + 1}/${items.length}')),
      body: ContentWidth(
        width: 720,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            LinearProgressIndicator(
              value: (index + 1) / items.length,
              minHeight: 6,
            ),
            const SizedBox(height: 20),
            if (q['image_url'] != null)
              SizedBox(
                height: 200,
                child: VocabularyImage(source: q['image_url']),
              ),
            const SizedBox(height: 24),
            Text(
              'Chọn từ tiếng Anh tương ứng:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              q['meaning_vi'],
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            ...List<String>.from(q['options']).asMap().entries.map((entry) {
              final option = entry.value;
              final answered = selected != null;
              final correct = answered && option == word;
              final wrong = answered && selected == option && !correct;
              final color = correct
                  ? const Color(0xFF27875D)
                  : wrong
                  ? const Color(0xFFD75353)
                  : AppColors.primary;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    color: correct
                        ? const Color(0xFFE8F6EE)
                        : wrong
                        ? const Color(0xFFFFEEEE)
                        : Colors.white,
                    border: Border.all(
                      color: correct || wrong ? color : AppColors.border,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    onTap: answered ? null : () => choose(option),
                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: .10),
                      child: Text(
                        String.fromCharCode(65 + entry.key),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(
                      option,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: correct
                        ? AppIcon(Icons.check_circle_rounded, color: color)
                        : wrong
                        ? AppIcon(Icons.cancel_rounded, color: color)
                        : const AppIcon(
                            Icons.radio_button_unchecked_rounded,
                            color: AppColors.border,
                          ),
                  ),
                ),
              );
            }),
            if (selected != null) ...[
              Text(
                selected == word ? 'Chính xác!' : 'Đáp án đúng: $word',
                style: TextStyle(
                  color: selected == word ? Colors.green : Colors.red,
                ),
              ),
              FilledButton(
                onPressed: saving ? null : next,
                child: Text(
                  saving
                      ? 'Đang lưu...'
                      : index + 1 == items.length
                      ? 'Lưu kết quả'
                      : 'Câu tiếp theo',
                ),
              ),
            ],
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
