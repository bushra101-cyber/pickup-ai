import '../models/resume_card.dart';

/// Turns a voice transcript (+ optional OCR text) into a Resume Card.
///
/// Production path: call the on-device LLM (Gemini Nano / Apple on-device
/// model) through a platform channel. The rules-based fallback below keeps
/// the app working on devices without one, and is what the MVP demo uses.
abstract class Summarizer {
  Future<ResumeCard> summarize({
    required String transcript,
    String? ocrText,
    String? photoPath,
  });
}

class RulesSummarizer implements Summarizer {
  @override
  Future<ResumeCard> summarize({
    required String transcript,
    String? ocrText,
    String? photoPath,
  }) async {
    final sentences = transcript
        .split(RegExp(r'(?<=[.!?])\s+|,\s+(?=next|then)', caseSensitive: false))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final nextIdx = sentences.indexWhere(
      (s) => RegExp(r'\b(next|then|after that|going to|i\'ll)\b',
              caseSensitive: false)
          .hasMatch(s),
    );

    final nextStep = nextIdx >= 0 ? sentences[nextIdx] : 'Review where you left off.';
    final rest = [
      for (var i = 0; i < sentences.length; i++)
        if (i != nextIdx) sentences[i],
    ];

    final whereIWas = rest.isNotEmpty ? rest.first : transcript;
    final whatIKnew = rest.length > 1 ? rest.skip(1).join(' ') : '';

    return ResumeCard(
      createdAt: DateTime.now(),
      whereIWas: whereIWas,
      whatIKnew: whatIKnew,
      nextStep: nextStep,
      transcript: transcript,
      ocrText: ocrText,
      photoPath: photoPath,
    );
  }
}
