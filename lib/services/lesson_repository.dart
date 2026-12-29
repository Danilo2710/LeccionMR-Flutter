import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/lesson.dart';
import '../models/matutina.dart';

class LessonRepository {
  const LessonRepository();

  Future<List<Lesson>> loadLessons() async {
    final rawStr = await rootBundle.loadString('assets/data/lessons.json');
    final decoded = jsonDecode(rawStr) as List<dynamic>;
    return decoded
        .whereType<Map>()
        .map((e) => Lesson.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<Map<String, MatutinaEntry>> loadMatutinas() async {
    final rawStr = await rootBundle.loadString('assets/data/matutinas.json');
    final decoded = jsonDecode(rawStr) as Map<String, dynamic>;
    final map = <String, MatutinaEntry>{};
    decoded.forEach((key, value) {
      if (value is Map) {
        map[key] = MatutinaEntry.fromJson(Map<String, dynamic>.from(value));
      }
    });
    return map;
  }
}
