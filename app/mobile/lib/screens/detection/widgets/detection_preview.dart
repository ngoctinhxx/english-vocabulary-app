import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../models/detection.dart';
import '../../../shared/widgets/vocabulary_image.dart';
import '../../../core/theme/app_theme.dart';

class DetectionPreview extends StatelessWidget {
  const DetectionPreview({
    required this.image,
    required this.results,
    required this.selectedIndex,
    required this.onSelect,
    super.key,
  });
  final Uint8List image;
  final List<Detection> results;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    final first = results.isEmpty ? null : results.first;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: first?.aspectRatio ?? 1.2,
        child: LayoutBuilder(
          builder: (_, constraints) => Stack(
            fit: StackFit.expand,
            children: [
              if (first?.vocabulary?.imageUrl != null)
                VocabularyImage(
                  source: first!.vocabulary!.imageUrl,
                  fit: BoxFit.fill,
                )
              else
                Image.memory(image, fit: BoxFit.contain),
              for (var i = 0; i < results.length; i++)
                if (results[i].normalizedBox.length == 4)
                  Positioned.fromRect(
                    rect: Rect.fromLTRB(
                      results[i].normalizedBox[0].clamp(0, 1) *
                          constraints.maxWidth,
                      results[i].normalizedBox[1].clamp(0, 1) *
                          constraints.maxHeight,
                      results[i].normalizedBox[2].clamp(0, 1) *
                          constraints.maxWidth,
                      results[i].normalizedBox[3].clamp(0, 1) *
                          constraints.maxHeight,
                    ),
                    child: Semantics(
                      button: true,
                      label: 'Chọn ${results[i].label}',
                      child: GestureDetector(
                        onTap: () => onSelect(i),
                        child: Container(
                          alignment: Alignment.topLeft,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selectedIndex == i
                                  ? Colors.amber
                                  : AppColors.primary,
                              width: 3,
                            ),
                            color: selectedIndex == i
                                ? Colors.amber.withValues(alpha: 0.15)
                                : Colors.transparent,
                          ),
                          child: Container(
                            color: selectedIndex == i
                                ? Colors.amber
                                : AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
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
  }
}
