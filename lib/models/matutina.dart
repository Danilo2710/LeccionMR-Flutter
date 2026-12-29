class MatutinaEntry {
  const MatutinaEntry({
    required this.morningVerse,
    required this.morningReflection,
    required this.eveningVerse,
    required this.eveningReflection,
    required this.bibleYear,
  });

  final String morningVerse;
  final String morningReflection;
  final String eveningVerse;
  final String eveningReflection;
  final String bibleYear;

  factory MatutinaEntry.fromJson(Map<String, dynamic> json) {
    final m = json['morning'] is Map
        ? Map<String, dynamic>.from(json['morning'] as Map)
        : const <String, dynamic>{};
    final e = json['evening'] is Map
        ? Map<String, dynamic>.from(json['evening'] as Map)
        : const <String, dynamic>{};

    return MatutinaEntry(
      morningVerse: (m['verse'] ?? '').toString(),
      morningReflection: (m['reflection'] ?? '').toString(),
      eveningVerse: (e['verse'] ?? '').toString(),
      eveningReflection: (e['reflection'] ?? '').toString(),
      bibleYear: (json['bibleYear'] ?? 'No disponible').toString(),
    );
  }
}
