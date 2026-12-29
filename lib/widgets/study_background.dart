import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';

class StudyBackground extends StatelessWidget {
  const StudyBackground({
    super.key,
    required this.palette,
    required this.child,
  });

  final LeccionPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final topScrim = palette.isDark
        ? const Color(0xB80B1220)
        : const Color(0xB8FBF7EE);
    final bottomScrim = palette.isDark
        ? const Color(0xE0090E1A)
        : const Color(0xD6F3EAD8);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bgTop,
        image: DecorationImage(
          image: AssetImage(palette.backgroundAsset),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [topScrim, bottomScrim],
          ),
        ),
        child: child,
      ),
    );
  }
}
