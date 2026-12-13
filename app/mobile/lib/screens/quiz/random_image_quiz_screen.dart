import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../shared/icons/app_icon.dart';
import '../../shared/widgets/brand_visual.dart';
import '../../shared/widgets/feedback_panel.dart';
import '../../shared/widgets/learning_layout.dart';

class RandomImageQuizScreen extends StatefulWidget {
  const RandomImageQuizScreen({this.api, super.key});
  final ApiService? api;
  @override
  State<RandomImageQuizScreen> createState() => _RandomImageQuizScreenState();
}

class _RandomImageQuizScreenState extends State<RandomImageQuizScreen> {
  ApiService get api => widget.api ?? context.read<AppProvider>().api;
  Map<String, dynamic>? status, attempt, result;
  final Map<String, Map<String, dynamic>> feedback = {};
  bool loading = false, answering = false, saving = false;
  int index = 0;
  String? error;
  DateTime started = DateTime.now();
  final pageScroll = ScrollController();

  @override
  void dispose() {
    pageScroll.dispose();
    super.dispose();
  }

  void scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && pageScroll.hasClients) pageScroll.jumpTo(0);
    });
  }

  @override
  void initState() {
    super.initState();
    loadStatus();
  }

  Future<void> loadStatus() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await api.randomImageQuizStatus();
      if (mounted) setState(() => status = data);
    } catch (failure) {
      if (mounted) setState(() => error = failure.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> start() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await api.generateRandomImageQuiz();
      if (mounted) {
        setState(() {
          attempt = data;
          result = null;
          index = 0;
          feedback.clear();
          started = DateTime.now();
        });
        scrollToTop();
      }
    } catch (failure) {
      if (mounted) setState(() => error = failure.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> choose(String choice) async {
    final question = attempt!['questions'][index];
    if (answering || feedback.containsKey(question['question_id'])) return;
    setState(() {
      answering = true;
      error = null;
    });
    try {
      final data = await api.answerRandomImageQuiz(
        attempt!['attempt_id'],
        question['question_id'],
        choice,
        DateTime.now().difference(started).inMilliseconds,
      );
      if (mounted) setState(() => feedback[question['question_id']] = data);
    } catch (failure) {
      if (mounted) setState(() => error = failure.toString());
    } finally {
      if (mounted) setState(() => answering = false);
    }
  }

  Future<void> next() async {
    if (index + 1 < (attempt!['questions'] as List).length) {
      setState(() {
        index++;
        started = DateTime.now();
        error = null;
      });
      scrollToTop();
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final data = await api.finishRandomImageQuiz(attempt!['attempt_id']);
      if (!mounted) return;
      setState(() => result = data);
      scrollToTop();
      await context.read<AppProvider>().loadDashboard();
    } catch (failure) {
      if (mounted) {
        setState(() => error = 'Chưa lưu được kết quả: $failure. Hãy thử lại.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trắc nghiệm ảnh A/B/C')),
    body: ContentWidth(
      width: 760,
      child: ListView(
        controller: pageScroll,
        padding: const EdgeInsets.all(22),
        children: [
          if (result != null)
            ..._resultView()
          else if (attempt == null)
            ..._intro()
          else
            ..._questionView(),
          if (error != null) FeedbackPanel(message: error!, isError: true),
        ],
      ),
    ),
  );

  List<Widget> _intro() => [
    const Reveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Chip(
            label: Text('THỬ THÁCH MỖI NGÀY'),
            avatar: AppIcon(
              Icons.bolt_rounded,
              color: AppColors.primary,
              size: 17,
            ),
            backgroundColor: AppColors.mint,
            side: BorderSide.none,
          ),
          SizedBox(height: 18),
          Text(
            'Một bức ảnh.\nBa lựa chọn. Một đáp án đúng.',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w800,
              height: 1.5,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'Bóc ngẫu nhiên tối đa 10 ảnh từ ngân hàng chung. Nhìn vật thể trong khung và chọn từ tiếng Anh đúng.',
            style: TextStyle(color: AppColors.muted, height: 1.9),
          ),
        ],
      ),
    ),
    const SizedBox(height: 24),
    const Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Rule(
              Icons.photo_library,
              'Không lặp ảnh hoặc đáp án đúng trong cùng đề.',
            ),
            _Rule(
              Icons.quiz,
              'A/B/C khác nhau; hai đáp án sai lấy từ database.',
            ),
            _Rule(Icons.schedule, 'Có 30 phút để hoàn thành và lưu kết quả.'),
            _Rule(
              Icons.info_outline,
              'Nếu chưa đủ 10 câu, đề có 5–9 câu. Dưới 5 câu thì cần cập nhật ngân hàng.',
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 18),
    if (loading)
      const LinearProgressIndicator()
    else if (status != null)
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              AppIcon(
                status!['ready'] == true
                    ? Icons.check_circle_rounded
                    : Icons.info_outline,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  status!['ready'] == true
                      ? 'Ngân hàng hiện đủ ${status!['available_questions']} câu hợp lệ cho một đề.'
                      : 'Chưa đủ 5 câu hợp lệ (hiện có ${status!['available_questions']}). Vui lòng nhờ admin cập nhật thêm ảnh và từ vựng.',
                  style: const TextStyle(height: 1.8, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    const SizedBox(height: 16),
    FilledButton.icon(
      onPressed: !loading && status?['ready'] == true ? start : null,
      icon: const AppIcon(Icons.bolt_rounded, size: 19),
      label: Text(loading ? 'Đang chuẩn bị…' : 'Bóc đề ngẫu nhiên'),
    ),
    const SizedBox(height: 10),
    TextButton.icon(
      onPressed: loading ? null : loadStatus,
      icon: const AppIcon(Icons.autorenew_rounded, size: 17),
      label: const Text('Kiểm tra lại ngân hàng ảnh'),
    ),
  ];

  List<Widget> _questionView() {
    final questions = attempt!['questions'] as List;
    final question = Map<String, dynamic>.from(questions[index]);
    final answer = feedback[question['question_id']];
    final options = List<String>.from(question['options']);
    return [
      Wrap(
        spacing: 18,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Câu ${index + 1}/${questions.length}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const Chip(
            label: Text('3 đáp án · 1 đúng'),
            backgroundColor: AppColors.mint,
            side: BorderSide.none,
          ),
        ],
      ),
      const SizedBox(height: 12),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: (index + 1) / questions.length,
          minHeight: 6,
          backgroundColor: AppColors.mint,
        ),
      ),
      if (attempt!['notice'] != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            attempt!['notice'],
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              height: 1.7,
            ),
          ),
        ),
      const SizedBox(height: 18),
      Text(
        (question['normalized_bbox'] as List).length == 4
            ? 'Vật thể trong khung là gì?'
            : 'Từ tiếng Anh nào đúng với ảnh?',
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 16),
      QuizTargetImage(question: question),
      const SizedBox(height: 20),
      for (var i = 0; i < options.length; i++)
        _option('ABC'[i], options[i], answer),
      if (answering)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: LinearProgressIndicator(),
        ),
      if (answer != null) ...[
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: answer['is_correct'] == true
                ? const Color(0xFFE8F6EE)
                : const Color(0xFFFFF0E6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '${answer['is_correct'] == true ? 'Chính xác!' : 'Đáp án đúng: ${answer['correct_choice']}.'} ${answer['correct_word']} — ${answer['meaning_vi']}',
            style: const TextStyle(fontWeight: FontWeight.w600, height: 1.8),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: saving ? null : next,
          icon: AppIcon(
            index + 1 == questions.length
                ? Icons.check_rounded
                : Icons.arrow_forward_rounded,
            size: 18,
          ),
          label: Text(
            saving
                ? 'Đang lưu…'
                : index + 1 == questions.length
                ? 'Lưu kết quả'
                : 'Câu tiếp theo',
          ),
        ),
      ],
    ];
  }

  Widget _option(String letter, String text, Map<String, dynamic>? answer) {
    final correct = answer?['correct_choice'] == letter;
    final wrong = answer?['selected_choice'] == letter && !correct;
    final color = correct
        ? const Color(0xFF27875D)
        : wrong
        ? const Color(0xFFD75353)
        : AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: correct
              ? const Color(0xFFE8F6EE)
              : wrong
              ? const Color(0xFFFFEEEE)
              : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: correct || wrong ? color : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(17),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 7,
            ),
            onTap: answer != null || answering ? null : () => choose(letter),
            leading: CircleAvatar(
              backgroundColor: color.withValues(alpha: .10),
              child: Text(
                letter,
                style: TextStyle(color: color, fontWeight: FontWeight.w700),
              ),
            ),
            title: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: correct
                ? AppIcon(Icons.check_circle_rounded, color: color)
                : wrong
                ? AppIcon(Icons.cancel_rounded, color: color)
                : null,
          ),
        ),
      ),
    );
  }

  List<Widget> _resultView() => [
    const SizedBox(height: 20),
    const Center(
      child: AppIcon(
        Icons.emoji_events_outlined,
        size: 64,
        color: AppColors.primary,
      ),
    ),
    const SizedBox(height: 24),
    const Text(
      'Hoàn thành bài kiểm tra!',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
    ),
    const SizedBox(height: 16),
    Text(
      '${result!['correct_answers']}/${result!['total_questions']}',
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 50,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      ),
    ),
    const Text(
      'Kết quả đã được lưu vào lịch sử học tập.',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.muted, height: 1.8),
    ),
    const SizedBox(height: 24),
    for (final item in feedback.values)
      Card(
        child: ListTile(
          leading: AppIcon(
            item['is_correct'] == true
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            color: item['is_correct'] == true
                ? const Color(0xFF27875D)
                : const Color(0xFFD75353),
          ),
          title: Text(
            item['correct_word'],
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(item['meaning_vi'] ?? ''),
        ),
      ),
    const SizedBox(height: 20),
    FilledButton.icon(
      onPressed: loading ? null : start,
      icon: const AppIcon(Icons.autorenew_rounded, size: 18),
      label: Text(loading ? 'Đang tạo đề…' : 'Làm đề mới'),
    ),
    const SizedBox(height: 10),
    OutlinedButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('Về trang chủ'),
    ),
  ];
}

class _Rule extends StatelessWidget {
  const _Rule(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(icon, color: AppColors.primary, size: 19),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(height: 1.8, fontSize: 12)),
        ),
      ],
    ),
  );
}

class QuizTargetImage extends StatelessWidget {
  const QuizTargetImage({required this.question, super.key});
  final Map<String, dynamic> question;
  @override
  Widget build(BuildContext context) {
    final box = List<num>.from(question['normalized_bbox'] ?? []);
    final ratio = (question['aspect_ratio'] as num?)?.toDouble() ?? 4 / 3;
    final image = AspectRatio(
      aspectRatio: ratio > 0 ? ratio : 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: LayoutBuilder(
          builder: (_, size) => Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                Uri.parse(AppConfig.apiBaseUrl)
                    .resolve(question['image_url'])
                    .toString(),
                fit: BoxFit.fill,
                errorBuilder: (_, _, _) => const Center(
                  child: Text('Không tải được ảnh. Kiểm tra kết nối server.'),
                ),
              ),
              if (box.length == 4)
                Positioned.fromRect(
                  rect: Rect.fromLTRB(
                    box[0].toDouble().clamp(0, 1) * size.maxWidth,
                    box[1].toDouble().clamp(0, 1) * size.maxHeight,
                    box[2].toDouble().clamp(0, 1) * size.maxWidth,
                    box[3].toDouble().clamp(0, 1) * size.maxHeight,
                  ),
                  child: IgnorePointer(
                    child: Container(
                      alignment: Alignment.topLeft,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.lime, width: 4),
                        color: AppColors.lime.withValues(alpha: .07),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        color: AppColors.lime,
                        child: const Text(
                          '?',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 350),
          child: image,
        ),
      ),
    );
  }
}

