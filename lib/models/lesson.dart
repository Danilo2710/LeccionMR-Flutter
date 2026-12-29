class BibleVerse {
  const BibleVerse({
    required this.ref,
    required this.text,
  });

  final String ref;
  final String text;

  factory BibleVerse.fromJson(Map<String, dynamic> json) {
    return BibleVerse(
      ref: (json['ref'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
    );
  }
}

class LessonQuestion {
  const LessonQuestion({
    required this.questionText,
    required this.verses,
    required this.quotes,
    required this.hasResponse,
  });

  final String questionText;
  final List<BibleVerse> verses;
  final List<String> quotes;
  final bool hasResponse;

  factory LessonQuestion.fromJson(Map<String, dynamic> json) {
    final rawVerses = json['verses'] as List<dynamic>? ?? const [];
    final rawQuotes = json['quotes'] as List<dynamic>? ?? const [];
    return LessonQuestion(
      questionText: (json['questionText'] ?? '').toString(),
      verses: rawVerses
          .whereType<Map>()
          .map((e) => BibleVerse.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      quotes: rawQuotes.map((e) => e.toString()).toList(growable: false),
      hasResponse: json['hasResponse'] == true,
    );
  }
}

enum LessonSectionType { day, additionalStudy, notes }

class LessonSection {
  const LessonSection({
    required this.type,
    this.dayTitle = '',
    this.title = '',
    this.paragraphs = const [],
    this.questions = const [],
  });

  final LessonSectionType type;
  final String dayTitle;
  final String title;
  final List<String> paragraphs;
  final List<LessonQuestion> questions;

  factory LessonSection.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? 'day').toString();
    final type = switch (rawType) {
      'additional_study' => LessonSectionType.additionalStudy,
      'notes' => LessonSectionType.notes,
      _ => LessonSectionType.day,
    };
    final rawParagraphs = json['paragraphs'] as List<dynamic>? ?? const [];
    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];
    return LessonSection(
      type: type,
      dayTitle: (json['dayTitle'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      paragraphs: rawParagraphs.map((e) => e.toString()).toList(growable: false),
      questions: rawQuestions
          .whereType<Map>()
          .map((e) => LessonQuestion.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.icon,
    required this.date,
    required this.intro,
    required this.sections,
  });

  final String id;
  final String title;
  final String icon; // 'star' | 'book'
  final String date;
  final List<String> intro;
  final List<LessonSection> sections;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    final rawIntro = json['intro'] as List<dynamic>? ?? const [];
    final rawSections = json['sections'] as List<dynamic>? ?? const [];
    return Lesson(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      icon: (json['icon'] ?? 'book').toString(),
      date: (json['date'] ?? '').toString(),
      intro: rawIntro.map((e) => e.toString()).toList(growable: false),
      sections: rawSections
          .whereType<Map>()
          .map((e) => LessonSection.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }
}

class TextHighlight {
  const TextHighlight({
    required this.id,
    required this.blockKey,
    required this.start,
    required this.end,
    required this.colorKey,
  });

  final int id;
  final String blockKey;
  final int start;
  final int end;
  final String colorKey;

  Map<String, dynamic> toJson() => {
        'id': id,
        'blockKey': blockKey,
        'start': start,
        'end': end,
        'colorKey': colorKey,
      };

  factory TextHighlight.fromJson(Map<String, dynamic> json) {
    return TextHighlight(
      id: (json['id'] as num?)?.toInt() ?? 0,
      blockKey: (json['blockKey'] ?? '').toString(),
      start: (json['start'] as num?)?.toInt() ?? 0,
      end: (json['end'] as num?)?.toInt() ?? 0,
      colorKey: (json['colorKey'] ?? 'yellow').toString(),
    );
  }
}

String buildResponseIdentifier({
  required String lessonTitle,
  String? dayTitle,
  String? questionText,
  bool isNotes = false,
}) {
  if (isNotes) {
    return '$lessonTitle-Notas adicionales';
  }
  return '$lessonTitle-${dayTitle ?? ''}-${questionText ?? ''}';
}
