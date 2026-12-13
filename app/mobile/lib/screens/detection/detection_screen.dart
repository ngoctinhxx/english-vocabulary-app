import '../../shared/icons/app_icon.dart';

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/feedback_panel.dart';
import '../../shared/widgets/section_heading.dart';
import '../../shared/widgets/learning_layout.dart';
import 'widgets/detection_preview.dart';
import '../../providers/app_provider.dart';
import '../vocabulary/vocabulary_detail_screen.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});
  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final picker = ImagePicker();
  XFile? image;
  Uint8List? imageBytes;
  List<Detection>? results;
  int? selectedIndex;
  bool loading = false;
  String? error;
  Future<void> pick(ImageSource source) async {
    try {
      final selected = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (selected == null) return;
      final bytes = await selected.readAsBytes();
      if (!mounted) return;
      setState(() {
        image = selected;
        imageBytes = bytes;
        results = null;
        selectedIndex = null;
        error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Không mở được camera/thư viện. Hãy kiểm tra quyền truy cập.',
        );
      }
    }
  }

  Future<void> detect() async {
    if (image == null) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final detected = await context.read<AppProvider>().detect(image!);
      if (!mounted) return;
      results = detected;
      selectedIndex = detected.isEmpty ? null : 0;
    } catch (e) {
      error = e.toString();
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> openWord(Detection item) async {
    final word = item.vocabulary;
    if (word == null) return;
    if (item.warning != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Kiểm tra trước khi học'),
          content: Text(
            'Mô hình dự đoán "${word.word}" (${word.meaningVi}) với độ tin cậy ${(item.confidence * 100).round()}%. Vật thể trong ảnh có đúng không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Chọn lại'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Đúng vật thể'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => VocabularyDetailScreen(word: word),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nhận diện vật thể')),
    body: ContentWidth(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Khám phá qua ống kính',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chọn ảnh rõ nét, đủ ánh sáng và có đồ vật quen thuộc.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 20),
          if (image != null && results != null && results!.isNotEmpty)
            DetectionPreview(
              image: imageBytes!,
              results: results!,
              selectedIndex: selectedIndex,
              onSelect: (index) => setState(() => selectedIndex = index),
            )
          else
            Container(
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: image == null
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            Icons.add_photo_alternate_outlined,
                            size: 60,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Một bức ảnh. Một khám phá mới.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Chọn ảnh JPG hoặc PNG · Tối đa 5 MB',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Image.memory(imageBytes!, fit: BoxFit.contain),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: loading ? null : () => pick(ImageSource.camera),
                  icon: const AppIcon(Icons.camera_alt),
                  label: const Text('Chụp ảnh'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: loading ? null : () => pick(ImageSource.gallery),
                  icon: const AppIcon(Icons.photo_library),
                  label: const Text('Thư viện'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: image == null || loading ? null : detect,
            icon: const AppIcon(Icons.search),
            label: Text(loading ? 'Đang nhận diện...' : 'Nhận diện'),
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: LinearProgressIndicator(),
            ),
          if (error != null)
            FeedbackPanel(message: error!, isError: true, onRetry: detect),
          if (results == null)
            const FeedbackPanel(
              message: 'Nhận diện 80 loại vật thể phổ biến. Ảnh được gửi đến máy chủ để xử lý; kết quả có thể nhầm, hãy kiểm tra trước khi lưu từ.',
            ),
          if (results != null && results!.isNotEmpty)
            const SectionHeading(
              'Bạn đã khám phá được',
              subtitle:
                  'Chạm khung trên ảnh để chọn, chạm thẻ từ để xem chi tiết.',
            ),
          if (results != null && results!.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Không nhận diện được vật thể phù hợp. Hãy thử ảnh rõ hơn.',
                textAlign: TextAlign.center,
              ),
            ),
          if (results != null)
            ...results!.asMap().entries.map((entry) {
              final item = entry.value;
              return Card(
                color: selectedIndex == entry.key
                    ? AppColors.mint
                    : Colors.white,
                child: ListTile(
                  leading: CircleAvatar(child: Text('${entry.key + 1}')),
                  title: Text(
                    '${item.vocabulary?.word ?? item.label} · ${(item.confidence * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    item.warning ??
                        item.vocabulary?.meaningVi ??
                        'Chưa có dữ liệu từ vựng cho vật thể này.',
                  ),
                  trailing: item.vocabulary == null
                      ? null
                      : const AppIcon(Icons.chevron_right),
                  onTap: item.vocabulary == null ? null : () => openWord(item),
                ),
              );
            }),
        ],
      ),
    ),
  );
}
