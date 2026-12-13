import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/learning_layout.dart';
import '../../shared/widgets/vocabulary_image.dart';
import '../detection/detection_screen.dart';
import 'vocabulary_detail_screen.dart';
import 'flashcards_screen.dart';

class SavedWordsScreen extends StatefulWidget {
  const SavedWordsScreen({super.key});
  @override
  State<SavedWordsScreen> createState() => _SavedWordsScreenState();
}

class _SavedWordsScreenState extends State<SavedWordsScreen> {
  String query = '';
  String filter = 'all';
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final items = app.savedWords
        .where((item) => filter == 'all' || item.status == filter)
        .where(
          (item) =>
              item.vocabulary.word.toLowerCase().contains(
                query.trim().toLowerCase(),
              ) ||
              item.vocabulary.meaningVi.toLowerCase().contains(
                query.trim().toLowerCase(),
              ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Từ vựng của tôi'),
        actions: [
          IconButton(
            tooltip: 'Thẻ ghi nhớ',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const FlashcardsScreen()),
            ),
            icon: const AppIcon(Icons.layers_outlined),
          ),
        ],
      ),
      body: ContentWidth(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  for (final choice in [
                    ('all', 'Tất cả'),
                    ('learning', 'Đang học'),
                    ('mastered', 'Đã thuộc'),
                  ]) ...[
                    ChoiceChip(
                      label: Text(
                        '${choice.$2} (${app.savedWords.where((word) => choice.$1 == 'all' || word.status == choice.$1).length})',
                      ),
                      selected: filter == choice.$1,
                      onSelected: (_) => setState(() => filter = choice.$1),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: const InputDecoration(
                  prefixIcon: AppIcon(Icons.search),
                  hintText: 'Tìm kiếm từ đã lưu',
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? LearningEmpty(
                      title: app.savedWords.isEmpty
                          ? 'Bộ sưu tập đang chờ bạn'
                          : 'Chưa tìm thấy từ này',
                      message: app.savedWords.isEmpty
                          ? 'Mỗi bức ảnh là một cơ hội học từ mới. Khám phá và lưu những từ đầu tiên của bạn.'
                          : 'Thử đổi bộ lọc hoặc tìm bằng từ tiếng Anh, nghĩa tiếng Việt khác nhé.',
                      action: app.savedWords.isEmpty
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const DetectionScreen(),
                              ),
                            )
                          : null,
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, index) {
                        final item = items[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: item.vocabulary.imageUrl == null
                                    ? Container(
                                        color: AppColors.mint,
                                        child: const AppIcon(
                                          Icons.menu_book_rounded,
                                          color: AppColors.primary,
                                        ),
                                      )
                                    : VocabularyImage(
                                        source: item.vocabulary.imageUrl,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            title: Text(
                              item.vocabulary.word,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${item.vocabulary.meaningVi} • ${item.status == 'mastered' ? 'Đã thuộc' : 'Đang học'}',
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VocabularyDetailScreen(
                                  word: item.vocabulary,
                                ),
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              tooltip: 'Tùy chọn từ vựng',
                              onSelected: (action) async {
                                try {
                                  if (action == 'delete') {
                                    await app.remove(item.id);
                                  } else {
                                    await app.setWordStatus(item.id, action);
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: item.status == 'mastered'
                                      ? 'learning'
                                      : 'mastered',
                                  child: Text(
                                    item.status == 'mastered'
                                        ? 'Chuyển sang đang học'
                                        : 'Đánh dấu đã thuộc',
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Xóa khỏi bộ sưu tập'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
