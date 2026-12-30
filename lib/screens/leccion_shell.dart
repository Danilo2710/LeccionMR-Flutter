import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/leccion_controller.dart';
import '../widgets/bottom_matutina_player.dart';
import '../widgets/leccion_drawer.dart';
import '../widgets/splash_screen.dart';
import '../widgets/study_background.dart';
import 'about_screen.dart';
import 'home_screen.dart';
import 'lesson_screen.dart';
import 'matutinas_screen.dart';

class LeccionShell extends StatefulWidget {
  const LeccionShell({
    super.key,
    required this.controller,
    this.onWakelockChanged,
  });

  final LeccionController controller;
  final ValueChanged<bool>? onWakelockChanged;

  @override
  State<LeccionShell> createState() => _LeccionShellState();
}

class _LeccionShellState extends State<LeccionShell> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool? _isScreenAwake;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncScreenAwake(true);
  }

  void _syncScreenAwake(bool keepOn) {
    if (_isScreenAwake == keepOn) return;
    _isScreenAwake = keepOn;
    widget.onWakelockChanged?.call(keepOn);
    if (!kIsWeb) {
      WakelockPlus.toggle(enable: keepOn).catchError((_) {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _syncScreenAwake(true);
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _syncScreenAwake(false);
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _syncScreenAwake(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTablet = screenWidth >= 840;
    final hasPersistentSidebar = screenWidth >= 1024;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final p = c.isDarkMode ? LeccionPalette.dark : LeccionPalette.light;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (_scaffoldKey.currentState?.isDrawerOpen == true) {
              _scaffoldKey.currentState?.closeDrawer();
              return;
            }
            if (c.handleSystemBackAttempt()) {
              SystemNavigator.pop();
            }
          },
          child: Stack(
            children: [
              Scaffold(
                key: _scaffoldKey,
                backgroundColor: p.bgTop,
                drawer: hasPersistentSidebar
                    ? null
                    : LeccionDrawer(controller: c),
                appBar: AppBar(
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  backgroundColor: const Color(0xFF13203A),
                  foregroundColor: Colors.white,
                  shape: const Border(
                    bottom: BorderSide(color: Color(0x38DFA14B)),
                  ),
                  flexibleSpace: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF13203A), Color(0xFF0C1426)],
                      ),
                    ),
                  ),
                  automaticallyImplyLeading: false,
                  leading: hasPersistentSidebar
                      ? null
                      : IconButton(
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                          tooltip: 'Menú y lecciones',
                          icon: const Icon(Icons.menu_rounded,
                              color: Colors.white),
                        ),
                  titleSpacing: hasPersistentSidebar ? 16 : 2,
                  title: Row(
                    children: [
                      GestureDetector(
                        onTap: c.openHome,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: const Color(0xA6DFA14B),
                              width: 1.3,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/icon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: c.openHome,
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                LeccionConstants.appTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                LeccionConstants.appSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFECC173),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isTablet && !hasPersistentSidebar) ...[
                        _HeaderQuickNav(
                          activeSection: c.activeSection,
                          onHome: c.openHome,
                          onLessons: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                          onMatutinas: c.openMatutinas,
                          onAbout: c.openAbout,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  actions: [
                    _buildAuthAction(c, p),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: c.toggleTheme,
                      tooltip: 'Cambiar modo claro/oscuro',
                      icon: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0x1AFFFFFF),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0x24FFFFFF)),
                        ),
                        child: Icon(
                          c.isDarkMode
                              ? Icons.wb_sunny_rounded
                              : Icons.dark_mode_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                body: StudyBackground(
                  palette: p,
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (hasPersistentSidebar)
                              SizedBox(
                                width: 292,
                                child: LeccionNavigationPanel(controller: c),
                              ),
                            Expanded(
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                      child: _buildBody(
                                          c, p, hasPersistentSidebar)),
                                  if (c.activeToast != null)
                                    Positioned(
                                      bottom: 14,
                                      right: 16,
                                      left: 16,
                                      child: Center(
                                        child: _ToastCard(
                                          notice: c.activeToast!,
                                          palette: p,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      BottomMatutinaPlayer(controller: c),
                      if (!isTablet)
                        _MobileQuickNav(
                          activeSection: c.activeSection,
                          onHome: c.openHome,
                          onLessons: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                          onMatutinas: c.openMatutinas,
                          onAbout: c.openAbout,
                        ),
                    ],
                  ),
                ),
              ),
              if (c.splashVisible)
                LeccionSplashScreen(
                  visible: c.splashVisible,
                  onTapDismiss: c.dismissSplash,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAuthAction(LeccionController c, LeccionPalette p) {
    final user = c.currentUser;
    if (user != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Colors.white24,
            backgroundImage:
                user.photoUrl.isNotEmpty ? NetworkImage(user.photoUrl) : null,
            child: user.photoUrl.isEmpty
                ? const Icon(Icons.person_rounded, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 85),
            child: Text(
              user.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: c.signOut,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x26FFFFFF),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white24),
              ),
              child: const Text(
                'Salir',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return InkWell(
      onTap: c.isSigningIn ? null : c.signInWithGoogle,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0x1AFFFFFF) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: p.isDark ? const Color(0x33FFFFFF) : const Color(0xFFDADCE0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (c.isSigningIn)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Text(
                'G',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13.5,
                  color: p.isDark
                      ? const Color(0xFF8AB4F8)
                      : const Color(0xFF4285F4),
                ),
              ),
            const SizedBox(width: 6),
            Text(
              'Iniciar Sesión',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: p.isDark
                    ? const Color(0xFFF1F5F9)
                    : const Color(0xFF182948),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    LeccionController c,
    LeccionPalette p,
    bool hasPersistentSidebar,
  ) {
    switch (c.activeSection) {
      case AppSection.home:
        return HomeScreen(
          controller: c,
          palette: p,
          onOpenLessonsMenu: () => _scaffoldKey.currentState?.openDrawer(),
        );
      case AppSection.lesson:
        if (c.currentLesson == null) {
          return HomeScreen(
            controller: c,
            palette: p,
            onOpenLessonsMenu: () => _scaffoldKey.currentState?.openDrawer(),
          );
        }
        return LessonScreen(
          lesson: c.currentLesson!,
          controller: c,
          palette: p,
          onOpenLessonsMenu: hasPersistentSidebar
              ? null
              : () => _scaffoldKey.currentState?.openDrawer(),
        );
      case AppSection.matutinas:
        return MatutinasScreen(controller: c, palette: p);
      case AppSection.about:
        return AboutScreen(controller: c, palette: p);
    }
  }
}

class _HeaderQuickNav extends StatelessWidget {
  const _HeaderQuickNav({
    required this.activeSection,
    required this.onHome,
    required this.onLessons,
    required this.onMatutinas,
    required this.onAbout,
  });

  final AppSection activeSection;
  final VoidCallback onHome;
  final VoidCallback onLessons;
  final VoidCallback onMatutinas;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pill(Icons.home_rounded, 'Inicio', activeSection == AppSection.home,
            onHome),
        const SizedBox(width: 4),
        _pill(Icons.menu_book_rounded, 'Lecciones',
            activeSection == AppSection.lesson, onLessons),
        const SizedBox(width: 4),
        _pill(Icons.wb_sunny_rounded, 'Matutinas',
            activeSection == AppSection.matutinas, onMatutinas),
        const SizedBox(width: 4),
        _pill(Icons.info_rounded, 'Info', activeSection == AppSection.about,
            onAbout),
      ],
    );
  }

  Widget _pill(
      IconData icon, String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFDFA14B) : const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? const Color(0xFF0B1220) : Colors.white,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? const Color(0xFF0B1220) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileQuickNav extends StatelessWidget {
  const _MobileQuickNav({
    required this.activeSection,
    required this.onHome,
    required this.onLessons,
    required this.onMatutinas,
    required this.onAbout,
  });

  final AppSection activeSection;
  final VoidCallback onHome;
  final VoidCallback onLessons;
  final VoidCallback onMatutinas;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFA0E172A),
        border: Border(top: BorderSide(color: Color(0x3CDFA14B))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _tab(Icons.home_rounded, 'Inicio',
                  activeSection == AppSection.home, onHome),
              _tab(Icons.menu_book_rounded, 'Lecciones',
                  activeSection == AppSection.lesson, onLessons),
              _tab(Icons.wb_sunny_rounded, 'Matutinas',
                  activeSection == AppSection.matutinas, onMatutinas),
              _tab(Icons.info_rounded, 'Info',
                  activeSection == AppSection.about, onAbout),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(IconData icon, String label, bool selected, VoidCallback onTap) {
    final color = selected ? const Color(0xFFECC173) : Colors.white70;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: selected ? const Color(0x28DFA14B) : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.notice, required this.palette});

  final ToastNotice notice;
  final LeccionPalette palette;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (notice.type) {
      ToastType.success => (Icons.check_circle_rounded, const Color(0xFF256F63)),
      ToastType.error => (Icons.error_rounded, const Color(0xFFDC2626)),
      ToastType.info => (Icons.info_rounded, const Color(0xFFC47B2B)),
    };

    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: palette.cardSolid,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38000000),
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              notice.message,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
