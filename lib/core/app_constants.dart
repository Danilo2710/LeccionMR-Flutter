import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

enum AppSection { home, lesson, matutinas, about }

enum HighlightColorKey {
  yellow('yellow', 'Amarillo', Color(0xCCFFF176), Color(0x88FFF176)),
  green('green', 'Verde', Color(0xCCA5D6A7), Color(0x7781C784)),
  blue('blue', 'Azul', Color(0xCC90CAF9), Color(0x7764B5F6)),
  pink('pink', 'Rosa', Color(0xCCF48FB1), Color(0x77F06292));

  const HighlightColorKey(
    this.keyName,
    this.label,
    this.lightColor,
    this.darkColor,
  );

  final String keyName;
  final String label;
  final Color lightColor;
  final Color darkColor;

  static HighlightColorKey fromKey(String key) {
    return HighlightColorKey.values.firstWhere(
      (e) => e.keyName == key,
      orElse: () => HighlightColorKey.yellow,
    );
  }
}

class LeccionConstants {
  static const String appTitle = 'Escuela Sabática 2027';
  static const String appSubtitle = 'Los Milagros de Jesús';
  static const String semesterSubtitle = 'Primer Semestre 2027';
  static const String drawerTitle = 'Lecciones 2027';

  static const String googleWebClientId =
      '329531539665-vnjfdl4q2bk9aofjajm0j4lrbbfbda5u.apps.googleusercontent.com';

  static const FirebaseOptions androidFirebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyAp8JRva9QU7400dSwKRu9b_mrBZPfkvns',
    appId: '1:329531539665:android:0878e4aed8e374050285f0',
    messagingSenderId: '329531539665',
    projectId: 'leccion2026',
    storageBucket: 'leccion2026.firebasestorage.app',
  );

  static const FirebaseOptions fallbackWebFirebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyD-Wdu-Du5Ne5r4k7KQW6Kgz5iGqbRSENQ',
    appId: '1:329531539665:web:936353523b41a88d0285f0',
    messagingSenderId: '329531539665',
    projectId: 'leccion2026',
    authDomain: 'leccion2026.firebaseapp.com',
    storageBucket: 'leccion2026.firebasestorage.app',
  );

  static const String matutinaAudioBase =
      'https://danilo2710.github.io/Matutina/audios';
  static const String webPlayerBase =
      'https://materialadventista.page.gd/reproductor/?audio=';

  static const String contactEmail = 'danielsandoval1986@gmail.com';
  static const String paypalUrl = 'https://paypal.me/DanielSandoval27';

  static const String prefTheme = 'theme';
  static const String prefFontSize = 'fontSize';

  static String matutinaAudioUrl(String dateKey, {required bool isMorning}) {
    final prefix = isMorning ? 'Mat' : 'Ves';
    return '$matutinaAudioBase/${prefix}_$dateKey.mp3';
  }

  static String formatDuration(Duration d) {
    if (d.inSeconds < 0) return '00:00';
    final mins = d.inMinutes.toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}
