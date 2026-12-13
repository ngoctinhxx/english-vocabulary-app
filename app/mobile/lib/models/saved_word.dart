import 'vocabulary.dart';

class SavedWord {
  final String id;
  final Vocabulary vocabulary;
  final String status;
  SavedWord({required this.id, required this.vocabulary, required this.status});
  factory SavedWord.fromJson(Map<String, dynamic> json) => SavedWord(
    id: json['_id'],
    vocabulary: Vocabulary.fromJson({
      ...Map<String, dynamic>.from(json['vocabulary_id']),
      if (json['image_url'] != null) 'image_url': json['image_url'],
    }),
    status: json['status'],
  );
}
