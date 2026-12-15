/// A Resume Card: everything you need to pick your train of thought back up.
class ResumeCard {
  final int? id;
  final DateTime createdAt;
  final String whereIWas;
  final String whatIKnew;
  final String nextStep;
  final String? transcript;
  final String? ocrText;
  final String? photoPath;

  const ResumeCard({
    this.id,
    required this.createdAt,
    required this.whereIWas,
    required this.whatIKnew,
    required this.nextStep,
    this.transcript,
    this.ocrText,
    this.photoPath,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'created_at': createdAt.toIso8601String(),
        'where_i_was': whereIWas,
        'what_i_knew': whatIKnew,
        'next_step': nextStep,
        'transcript': transcript,
        'ocr_text': ocrText,
        'photo_path': photoPath,
      };

  factory ResumeCard.fromMap(Map<String, Object?> m) => ResumeCard(
        id: m['id'] as int?,
        createdAt: DateTime.parse(m['created_at'] as String),
        whereIWas: m['where_i_was'] as String,
        whatIKnew: m['what_i_knew'] as String,
        nextStep: m['next_step'] as String,
        transcript: m['transcript'] as String?,
        ocrText: m['ocr_text'] as String?,
        photoPath: m['photo_path'] as String?,
      );
}
