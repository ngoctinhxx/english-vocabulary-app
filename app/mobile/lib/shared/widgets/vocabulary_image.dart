import '../icons/app_icon.dart';

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Displays server thumbnails and remote vocabulary illustrations consistently.
class VocabularyImage extends StatelessWidget {
  const VocabularyImage({
    required this.source,
    this.fit = BoxFit.contain,
    super.key,
  });
  final String? source;
  final BoxFit fit;
  Widget get placeholder =>
      const Center(child: AppIcon(Icons.image_outlined, size: 56));
  @override
  Widget build(BuildContext context) {
    final url = source;
    if (url == null || url.isEmpty) return placeholder;
    if (url.startsWith('data:image/')) {
      try {
        return Image.memory(
          base64Decode(url.split(',').last),
          fit: fit,
          errorBuilder: (_, _, _) => placeholder,
        );
      } on FormatException {
        return placeholder;
      }
    }
    return Image.network(url, fit: fit, errorBuilder: (_, _, _) => placeholder);
  }
}
