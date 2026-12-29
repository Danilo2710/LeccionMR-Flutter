import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/leccion_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.palette,
    required this.onOpenLessonsMenu,
  });

  final LeccionController controller;
  final LeccionPalette palette;
  final VoidCallback onOpenLessonsMenu;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ChristianHeroBanner(palette: palette),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 700;
                  final cards = [
                    _HomeOptionCard(
                      icon: Icons.menu_book_rounded,
                      iconTint: palette.secondary,
                      iconBg: palette.secondary.withValues(alpha: 0.14),
                      title: 'Lecciones',
                      ctaLabel: 'Abrir lecciones',
                      description:
                          'Estudia las 30 lecciones de Escuela Sabática con notas y respuestas comunitarias',
                      palette: palette,
                      onTap: onOpenLessonsMenu,
                    ),
                    _HomeOptionCard(
                      icon: Icons.wb_sunny_rounded,
                      iconTint: palette.accent,
                      iconBg: palette.accent.withValues(alpha: 0.14),
                      title: 'Matutinas',
                      ctaLabel: 'Ver calendario',
                      description:
                          'Consulta las meditaciones matutinas, vespertinas, audio y Año Bíblico',
                      palette: palette,
                      onTap: controller.openMatutinas,
                    ),
                    _HomeOptionCard(
                      icon: Icons.info_rounded,
                      iconTint: palette.isDark
                          ? const Color(0xFFECC173)
                          : const Color(0xFF182948),
                      iconBg: palette.isDark
                          ? const Color(0x26ECC173)
                          : const Color(0x18182948),
                      title: 'Información',
                      ctaLabel: 'Explorar detalles',
                      description:
                          'Conoce los recursos, sugerencias y opciones de apoyo al ministerio',
                      palette: palette,
                      onTap: controller.openAbout,
                    ),
                  ];

                  if (wide) {
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < cards.length; i++) ...[
                            Expanded(child: cards[i]),
                            if (i < cards.length - 1) const SizedBox(width: 14),
                          ],
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        cards[i],
                        if (i < cards.length - 1) const SizedBox(height: 14),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Text(
                'Lecciones de Escuela Sabática · ${LeccionConstants.semesterSubtitle}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                LeccionConstants.appSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: palette.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChristianHeroBanner extends StatelessWidget {
  const _ChristianHeroBanner({required this.palette});

  final LeccionPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0x59DFA14B),
          width: 1.1,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF162849), Color(0xFF21425B)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x360E182B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.30,
              child: Image.asset(
                'assets/images/portada.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 390;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (!narrow) ...[
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xB8DFA14B),
                            width: 1.6,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x55000000),
                              blurRadius: 14,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/icon.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x38DFA14B),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: const Color(0x7ADFA14B),
                              ),
                            ),
                            child: const Text(
                              'PRIMER SEMESTRE 2027',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Color(0xFFF4CC88),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            LeccionConstants.appSubtitle,
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Estudio diario de Escuela Sabática, meditaciones matutinas y lectura bíblica.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: Color(0xE0F1F5F9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeOptionCard extends StatelessWidget {
  const _HomeOptionCard({
    required this.icon,
    required this.iconTint,
    required this.iconBg,
    required this.title,
    required this.ctaLabel,
    required this.description,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final Color iconTint;
  final Color iconBg;
  final String title;
  final String ctaLabel;
  final String description;
  final LeccionPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.cardBg,
      borderRadius: BorderRadius.circular(18),
      elevation: palette.isDark ? 3 : 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.borderColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 30, color: iconTint),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 19.5,
                  fontWeight: FontWeight.w700,
                  color: palette.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      ctaLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: palette.secondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
