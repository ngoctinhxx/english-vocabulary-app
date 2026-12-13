import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../shared/widgets/vocabulary_image.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/learning_layout.dart';

class VocabularyDetailScreen extends StatefulWidget {
  final Vocabulary word;
  const VocabularyDetailScreen({super.key, required this.word});
  @override
  State<VocabularyDetailScreen> createState() => _VocabularyDetailScreenState();
}

class _VocabularyDetailScreenState extends State<VocabularyDetailScreen> {
  final tts = FlutterTts();
  bool saving = false;
  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết từ vựng')),
      body: ContentWidth(
        width: 640,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (word.imageUrl != null) ...[
              SizedBox(
                height: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: VocabularyImage(source: word.imageUrl),
                ),
              ),
              const SizedBox(height: 20),
            ],
            const CircleAvatar(
              backgroundColor: AppColors.mint,
              radius: 44,
              child: AppIcon(
                Icons.translate,
                size: 42,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              word.word,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            if (word.pronunciation != null)
              Text(
                word.pronunciation!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            const SizedBox(height: 12),
            Text(
              word.meaningVi,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  final available = await tts.isLanguageAvailable('en-US');
                  if (available != true && available != 1) {
                    throw StateError('TTS unavailable');
                  }
                  await tts.setLanguage('en-US');
                  await tts.speak(word.word);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Chưa phát được âm thanh. Hãy kiểm tra giọng tiếng Anh trong cài đặt thiết bị.',
                        ),
                      ),
                    );
                  }
                }
              },
              icon: const AppIcon(Icons.volume_up),
              label: const Text('Nghe phát âm'),
            ),
            if (word.exampleEn != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ví dụ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(word.exampleEn!),
                      if (word.exampleVi != null)
                        Text(
                          word.exampleVi!,
                          style: const TextStyle(color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: saving
                  ? null
                  : () async {
                      setState(() => saving = true);
                      try {
                        await context.read<AppProvider>().save(word);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Đã lưu từ vựng.')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(e.toString())));
                        }
                      } finally {
                        if (mounted) setState(() => saving = false);
                      }
                    },
              icon: const AppIcon(Icons.bookmark_add),
              label: const Text('Lưu từ vựng'),
            ),
          ],
        ),
      ),
    );
  }
}
