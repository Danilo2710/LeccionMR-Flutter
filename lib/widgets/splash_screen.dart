import 'package:material_ui/material_ui.dart';

class LeccionSplashScreen extends StatefulWidget {
  const LeccionSplashScreen({
    super.key,
    required this.visible,
    required this.onTapDismiss,
  });

  final bool visible;
  final VoidCallback onTapDismiss;

  @override
  State<LeccionSplashScreen> createState() => _LeccionSplashScreenState();
}

class _LeccionSplashScreenState extends State<LeccionSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2450),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.visible,
      child: AnimatedOpacity(
        opacity: widget.visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOut,
        child: GestureDetector(
          onTap: widget.onTapDismiss,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF0B1220),
              image: DecorationImage(
                image: AssetImage('assets/images/portada.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x800B1220), Color(0xC70B1220)],
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 430),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 34,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xB80F182B),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0x6BDFA14B),
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x99000000),
                        blurRadius: 36,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xA6DFA14B),
                            width: 1.8,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66000000),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/images/icon.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'ESTUDIO BÍBLICO DIARIO',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: Color(0xFFF0BE73),
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Los Milagros\nde Jesús',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 33,
                          fontWeight: FontWeight.w700,
                          height: 1.18,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                          shadows: [
                            Shadow(
                              color: Color(0xCC000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'LECCIONES DE ESCUELA SABÁTICA\nPRIMER SEMESTRE 2027',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          letterSpacing: 0.7,
                          fontWeight: FontWeight.w500,
                          color: Color(0xE6F1F5F9),
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 26),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 220,
                          height: 5,
                          color: const Color(0x33FFFFFF),
                          alignment: Alignment.centerLeft,
                          child: AnimatedBuilder(
                            animation: _anim,
                            builder: (_, _) => FractionallySizedBox(
                              widthFactor: _anim.value.clamp(0.0, 1.0),
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFDFA14B),
                                      Color(0xFF45A697),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
