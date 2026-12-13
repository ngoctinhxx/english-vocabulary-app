import 'vocabulary.dart';

class Detection {
  final List<double> normalizedBox;
  final double aspectRatio;
  final String label;
  final double confidence;
  final String? warning;
  final Vocabulary? vocabulary;
  Detection({
    this.normalizedBox = const [],
    this.aspectRatio = 1,
    required this.label,
    required this.confidence,
    this.warning,
    this.vocabulary,
  });
  factory Detection.fromJson(Map<String, dynamic> json) => Detection(
    normalizedBox: (json['normalized_bbox'] as List? ?? [])
        .map((v) => (v as num).toDouble())
        .toList(),
    aspectRatio: (json['aspect_ratio'] as num? ?? 1).toDouble(),
    label: json['label'],
    confidence: (json['confidence'] as num).toDouble(),
    warning: json['warning'],
    vocabulary: json['vocabulary'] == null
        ? null
        : Vocabulary.fromJson(json['vocabulary']),
  );
}
