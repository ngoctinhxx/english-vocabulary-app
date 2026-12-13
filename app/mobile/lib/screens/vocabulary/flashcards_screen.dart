import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../shared/icons/app_icon.dart';
import '../../shared/widgets/learning_layout.dart';
import '../../shared/widgets/vocabulary_image.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});
  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  final tts = FlutterTts();
  final pageScroll = ScrollController();
  int index = 0;
  bool back = false;

  @override
  void dispose() {
    flip.dispose();
    pageScroll.dispose();
    tts.stop().catchError((_) => null);
    super.dispose();
  }

  void turn() {
    if (flip.isAnimating) return;
    setState(() => back = !back);
    if (back) {
      flip.forward();
    } else {
      flip.reverse();
    }
  }

  void move(int delta) {
    flip.value = 0;
    setState(() {
      index += delta;
      back = false;
    });
    if (pageScroll.hasClients) {
      pageScroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> speak(String word) async {
    try {
      await tts.setLanguage('en-US');
      await tts.speak(word);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Chưa phát được âm thanh. Hãy kiểm tra giọng đọc tiếng Anh của thiết bị.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.watch<AppProvider>().savedWords;
    if (words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Thẻ ghi nhớ')),
        body: LearningEmpty(
          title: 'Bắt đầu với từ đầu tiên',
          message:
              'Lưu từ từ những bức ảnh của bạn để tạo bộ thẻ ghi nhớ riêng.',
          action: () => Navigator.pop(context),
          actionLabel: 'Quay lại khám phá',
        ),
      );
    }
    final current = index.clamp(0, words.length - 1);
    final word = words[current].vocabulary;
    return Scaffold(
      appBar: AppBar(title: const Text('Thẻ ghi nhớ')),
      body: ContentWidth(
        width: 640,
        child: ListView(
          controller: pageScroll,
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'MỖI LẦN LẬT, MỘT LẦN NHỚ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.muted,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Text(
                  'Thẻ ${current + 1}/${words.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (current + 1) / words.length,
                minHeight: 6,
                backgroundColor: AppColors.mint,
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              button: true,
              label: back ? 'Lật về từ tiếng Anh' : 'Lật thẻ xem nghĩa',
              child: GestureDetector(
                onTap: turn,
                child: AnimatedBuilder(
                  animation: flip,
                  builder: (_, __) {
                    final showBack = flip.value >= .5;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, .001)
                        ..rotateY(flip.value * math.pi),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(showBack ? math.pi : 0),
                        child: Container(
                          key: ValueKey('${word.id}-$showBack'),
                          constraints: const BoxConstraints(minHeight: 360),
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: showBack ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: .07),
                                blurRadius: 30,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                showBack
                                    ? 'NGHĨA TIẾNG VIỆT'
                                    : 'TỪ VỰNG CỦA BẠN',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: showBack
                                      ? Colors.white70
                                      : AppColors.muted,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 24),
                              if (!showBack && word.imageUrl != null) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: SizedBox(
                                    height: 130,
                                    child: VocabularyImage(
                                      source: word.imageUrl,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                              ],
                              Text(
                                showBack ? word.meaningVi : word.word,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 32,
                                  height: 1.5,
                                  fontWeight: FontWeight.w800,
                                  color: showBack
                                      ? Colors.white
                                      : AppColors.ink,
                                ),
                              ),
                              if (!showBack && word.pronunciation != null)
                                Text(
                                  word.pronunciation!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    height: 2,
                                  ),
                                ),
                              if (showBack && word.exampleEn != null) ...[
                                const SizedBox(height: 22),
                                Text(
                                  word.exampleEn!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    height: 1.8,
                                  ),
                                ),
                                if (word.exampleVi != null)
                                  Text(
                                    word.exampleVi!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      height: 1.8,
                                    ),
                                  ),
                              ],
                              const SizedBox(height: 28),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppIcon(
                                    Icons.autorenew_rounded,
                                    size: 16,
                                    color: showBack
                                        ? Colors.white70
                                        : AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Chạm để lật thẻ',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: showBack
                                            ? Colors.white70
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => speak(word.word),
              icon: const AppIcon(Icons.volume_up),
              label: const Text('Nghe phát âm'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: current == 0 ? null : () => move(-1),
                    icon: const AppIcon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Thẻ trước'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: current + 1 == words.length
                        ? () => Navigator.pop(context)
                        : () => move(1),
                    icon: AppIcon(
                      current + 1 == words.length
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                    label: Text(
                      current + 1 == words.length
                          ? 'Hoàn thành'
                          : 'Thẻ tiếp theo',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Thẻ giúp bạn làm quen với từ. Làm trắc nghiệm để ghi nhận kết quả học tập.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
