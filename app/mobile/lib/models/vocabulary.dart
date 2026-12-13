class Vocabulary {
  final String id;
  final String word;
  final String label;
  final String meaningVi;
  final String? pronunciation;
  final String? exampleEn;
  final String? exampleVi;
  final String? imageUrl;
  Vocabulary({
    required this.id,
    required this.word,
    required this.label,
    required this.meaningVi,
    this.pronunciation,
    this.exampleEn,
    this.exampleVi,
    this.imageUrl,
  });
  factory Vocabulary.fromJson(Map<String, dynamic> json) => Vocabulary(
    id: json['_id'] ?? json['id'] ?? '',
    word: json['word'] ?? '',
    label: json['label'] ?? '',
    meaningVi: json['meaning_vi'] ?? '',
    pronunciation: json['pronunciation'],
    exampleEn: json['example_en'],
    exampleVi: json['example_vi'],
    imageUrl: json['image_url'],
  );
}
