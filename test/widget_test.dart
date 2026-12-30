import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:leccion_mr/core/app_constants.dart';
import 'package:leccion_mr/core/app_theme.dart';
import 'package:leccion_mr/models/lesson.dart';
import 'package:leccion_mr/screens/about_screen.dart';
import 'package:leccion_mr/screens/home_screen.dart';
import 'package:leccion_mr/screens/leccion_shell.dart';
import 'package:leccion_mr/screens/lesson_screen.dart';
import 'package:leccion_mr/screens/matutinas_screen.dart';
import 'package:leccion_mr/services/auth_community_service.dart';
import 'package:leccion_mr/services/lesson_repository.dart';
import 'package:leccion_mr/services/matutina_audio_handler.dart';
import 'package:leccion_mr/state/leccion_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthCommunityService extends AuthCommunityService {
  @override
  Future<void> initialize() async {}
}

class _FakeAudioHandler extends BaseAudioHandler
    with SeekHandler
    implements MatutinaAudioHandler {
  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<Duration?> get durationStream => const Stream.empty();

  @override
  Stream<PlayerState> get playerStateStream => const Stream.empty();

  @override
  Future<bool> checkAudioExists(String url) async => false;

  @override
  Future<void> playUrl({
    required String url,
    required String title,
    required String subtitle,
  }) async {}

  @override
  Future<void> setVolume(double v) async {}

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LeccionMR 2027 tests', () {
    test('loads all 30 bundled lessons and 181 matutinas', () async {
      const repo = LessonRepository();
      final lessons = await repo.loadLessons();
      final matutinas = await repo.loadMatutinas();

      expect(lessons.length, 30);
      expect(lessons.first.id, 'introduccion');
      expect(lessons[1].id, 'leccion1');
      expect(lessons[1].sections.length, 9);
      expect(lessons[1].sections.first.questions.first.verses.first.ref, 'Juan 2:1-2');
      expect(lessons[1].sections[1].questions.first.verses.first.ref, 'Juan 2:3');
      expect(
        lessons.firstWhere((l) => l.id == 'leccion14').title,
        'Lección 14: Caminando sobre el agua',
      );
      expect(matutinas.length, 181);
      expect(matutinas['2027-01-01']?.bibleYear, 'Gn. 1-3');
      expect(
        matutinas['2027-03-30']?.morningVerse,
        contains('Salmos 16:11 - Me mostrarás la senda de la vida'),
      );
      expect(
        matutinas['2027-06-13']?.eveningVerse.endsWith('.He'),
        isFalse,
      );
      expect(
        matutinas['2027-05-16']?.eveningVerse,
        contains('manantial de aguas, cuyas aguas nunca faltan.'),
      );
    });

    test('buildResponseIdentifier preserves exact Cordova key format', () {
      expect(
        buildResponseIdentifier(
          lessonTitle: 'Lección 1: Test',
          dayTitle: 'DOMINGO',
          questionText: '1. ¿Pregunta?',
        ),
        'Lección 1: Test-DOMINGO-1. ¿Pregunta?',
      );
      expect(
        buildResponseIdentifier(lessonTitle: 'Lección 1: Test', isNotes: true),
        'Lección 1: Test-Notas adicionales',
      );
    });

    test('LeccionController handles local responses, highlights and back flow', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = LeccionController(
        audioHandler: _FakeAudioHandler(),
        authService: _FakeAuthCommunityService(),
      );
      await controller.initialize();
      controller.dismissSplash();

      await controller.openLesson('leccion1');
      expect(controller.activeSection, AppSection.lesson);
      expect(controller.currentLesson?.id, 'leccion1');

      final id = buildResponseIdentifier(
        lessonTitle: controller.currentLesson!.title,
        isNotes: true,
      );
      await controller.saveLocalResponse(id, 'Nota guardada de prueba');
      expect(controller.savedResponses[id], 'Nota guardada de prueba');

      await controller.addHighlight(
        blockKey: 'leccion1-intro-0',
        start: 0,
        end: 5,
        colorKey: 'yellow',
      );
      expect(controller.currentHighlights.length, 1);

      await controller.eraseHighlights(
        blockKey: 'leccion1-intro-0',
        start: 0,
        end: 5,
      );
      expect(controller.currentHighlights.isEmpty, isTrue);

      // Back returns to home screen first
      expect(controller.handleSystemBackAttempt(), isFalse);
      expect(controller.activeSection, AppSection.home);

      // Double-back required to exit
      expect(controller.handleSystemBackAttempt(), isFalse);
      expect(controller.activeToast?.message, contains('Presiona atrás otra vez'));
      expect(controller.handleSystemBackAttempt(), isTrue);

      controller.dispose();
    });

    testWidgets('HomeScreen and LessonScreen render cleanly on mobile width', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = LeccionController(
        audioHandler: _FakeAudioHandler(),
        authService: _FakeAuthCommunityService(),
      );
      await tester.runAsync(() => controller.initialize());
      controller.dismissSplash();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeScreen(
              controller: controller,
              palette: LeccionPalette.light,
              onOpenLessonsMenu: () {},
            ),
          ),
        ),
      );
      expect(find.text('Lecciones'), findsOneWidget);
      expect(find.text('Matutinas'), findsOneWidget);
      expect(find.text('Información'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.runAsync(() => controller.openLesson('leccion1'));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LessonScreen(
              lesson: controller.currentLesson!,
              controller: controller,
              palette: LeccionPalette.light,
              onOpenLessonsMenu: () {},
            ),
          ),
        ),
      );
      expect(find.text('Regresar'), findsNothing);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('DOMINGO'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('A+'));
      await tester.pump();
      expect(controller.fontScale, closeTo(1.1, 0.001));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MatutinasScreen(
              controller: controller,
              palette: LeccionPalette.light,
            ),
          ),
        ),
      );
      expect(find.text('Matutinas y Vespertinas'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AboutScreen(
              controller: controller,
              palette: LeccionPalette.dark,
            ),
          ),
        ),
      );
      expect(find.text('Información'), findsOneWidget);
      expect(tester.takeException(), isNull);

      controller.dispose();
    });

    testWidgets('LeccionShell adapts cleanly on Tablet width with persistent sidebar', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = LeccionController(
        audioHandler: _FakeAudioHandler(),
        authService: _FakeAuthCommunityService(),
      );
      await tester.runAsync(() => controller.initialize());
      controller.dismissSplash();

      final wakeLog = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          home: LeccionShell(
            controller: controller,
            onWakelockChanged: wakeLog.add,
          ),
        ),
      );
      expect(wakeLog, [true]);
      expect(find.text('LECCIONES (30)'), findsOneWidget);
      expect(find.text('Sábado, 2 de enero de 2027'), findsOneWidget);
      expect(find.text('Matutinas y Vespertinas'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.runAsync(() => controller.openLesson('leccion1'));
      await tester.pump();
      expect(find.text('Regresar'), findsNothing);
      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('DOMINGO'), findsOneWidget);
      expect(wakeLog, [true]);
      expect(tester.takeException(), isNull);

      await tester.runAsync(() => controller.openMatutinas());
      await tester.pump();
      expect(find.text('Matutinas y Vespertinas'), findsWidgets);
      expect(wakeLog, [true]);
      expect(tester.takeException(), isNull);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(wakeLog, [true, false]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(wakeLog, [true, false, true]);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(wakeLog, [true, false, true, false]);

      controller.dispose();
    });
  });
}
