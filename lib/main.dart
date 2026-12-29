import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'screens/leccion_shell.dart';
import 'services/matutina_audio_handler.dart';
import 'state/leccion_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final audioHandler = await initMatutinaAudioService();
  final controller = LeccionController(audioHandler: audioHandler);
  await controller.initialize();

  runApp(LeccionMrApp(controller: controller));
}

class LeccionMrApp extends StatelessWidget {
  const LeccionMrApp({super.key, required this.controller});

  final LeccionController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        return MaterialApp(
          title: LeccionConstants.appTitle,
          debugShowCheckedModeBanner: false,
          theme: LeccionPalette.buildThemeData(false),
          darkTheme: LeccionPalette.buildThemeData(true),
          themeMode:
              controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: LeccionShell(controller: controller),
        );
      },
    );
  }
}
