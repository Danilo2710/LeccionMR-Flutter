import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/leccion_controller.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final LeccionController controller;
  final LeccionPalette palette;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final TextEditingController _msgController = TextEditingController();
  bool _showYape = false;
  bool _emailStatus = false;

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  Future<void> _sendEmail() async {
    final msg = _msgController.text.trim();
    if (msg.isEmpty) {
      widget.controller.showToast(
        'Por favor, escribe un mensaje antes de enviar',
        type: ToastType.error,
      );
      return;
    }
    final uri = Uri.parse(
      'mailto:${LeccionConstants.contactEmail}?subject=${Uri.encodeComponent('Opinión/Sugerencia - App Escuela Sabática')}&body=${Uri.encodeComponent(msg)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (mounted) {
      setState(() => _emailStatus = true);
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) setState(() => _emailStatus = false);
      });
    }
  }

  void _openYapeDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: widget.palette.cardSolid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Yape — Daniel Sandoval',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontWeight: FontWeight.w700,
                      color: widget.palette.primary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded,
                        color: widget.palette.textSecondary),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset('assets/images/yape.jpg'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;

    const features = [
      (Icons.menu_book_rounded, 'Acceso a todas las lecciones del trimestre'),
      (Icons.save_rounded, 'Guardar respuestas personales'),
      (Icons.highlight_rounded, 'Resaltar textos y borrar resaltado'),
      (Icons.calendar_month_rounded, 'Calendario de matutinas y vespertinas'),
      (Icons.devices_rounded, 'Diseño adaptable para móvil y tablet'),
      (Icons.auto_stories_rounded, 'Año bíblico por día'),
      (Icons.headphones_rounded, 'Audio en Matutinas y Vespertinas'),
      (Icons.share_rounded, 'Compartir Matutinas y Vespertinas'),
      (Icons.forum_rounded, 'Publicar respuestas en cada lección'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 28),
      children: [
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 940),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: p.secondary.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_rounded, color: p.secondary, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Información',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: p.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _title('Acerca de esta Aplicación'),
                const SizedBox(height: 8),
                Text(
                  'Esta aplicación está diseñada para facilitar el estudio de las Lecciones de Escuela Sabática del Primer Semestre 2027, enfocadas en Los Milagros de Jesús.',
                  style: TextStyle(
                    color: p.textSecondary,
                    height: 1.6,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 18),
                _title('Características'),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCols = constraints.maxWidth >= 620;
                    final chipWidth = twoCols
                        ? (constraints.maxWidth - 10) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final f in features)
                          Container(
                            width: chipWidth,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: p.softPanel,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: p.borderColor),
                            ),
                            child: Row(
                              children: [
                                Icon(f.$1, size: 18, color: p.secondary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    f.$2,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                _title('Recursos'),
                const SizedBox(height: 8),
                Text(
                  'Las lecciones están basadas en el material proporcionado por la Sociedad Misionera Internacional, Iglesia Adventista del Séptimo Día, Movimiento de Reforma.',
                  style: TextStyle(
                    color: p.textSecondary,
                    height: 1.6,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 18),
                _title('Contacto'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.softPanel,
                    borderRadius: BorderRadius.circular(14),
                    border: Border(
                      left: BorderSide(color: p.accent, width: 4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.forum_rounded,
                              color: p.secondary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Comunícame tu opinión y sugerencias',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: p.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _msgController,
                        minLines: 4,
                        maxLines: 6,
                        style: TextStyle(color: p.textPrimary),
                        decoration: InputDecoration(
                          hintText:
                              'Escribe aquí tus comentarios, opiniones o sugerencias...',
                          hintStyle: TextStyle(color: p.textSecondary),
                          filled: true,
                          fillColor: p.inputBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: p.inputBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: p.inputBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: p.secondary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              _msgController.clear();
                              setState(() => _emailStatus = false);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: p.textSecondary,
                              side: BorderSide(color: p.inputBorder),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 17),
                            label: const Text('Limpiar'),
                          ),
                          ElevatedButton.icon(
                            onPressed: _sendEmail,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: p.secondary,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.send_rounded, size: 17),
                            label: const Text('Enviar Mensaje'),
                          ),
                        ],
                      ),
                      if (_emailStatus) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 16, color: p.secondary),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Redirigiendo a tu cliente de correo...',
                                style:
                                    TextStyle(color: p.secondary, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [p.morningStart, p.morningEnd],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border(
                      left: BorderSide(color: p.secondary, width: 4),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.coffee_rounded, color: p.secondary),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Invítame un café',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: p.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'En forma de apoyo a mi trabajo',
                        style: TextStyle(color: p.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        alignment: WrapAlignment.center,
                        children: [
                          Container(
                            width: 260,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: p.cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.borderColor),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.location_on_rounded,
                                        size: 18, color: p.secondary),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Para Perú',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: p.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Usa Yape para apoyar:',
                                  style: TextStyle(color: p.textSecondary),
                                ),
                                if (_showYape) ...[
                                  const SizedBox(height: 10),
                                  GestureDetector(
                                    onTap: _openYapeDialog,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.asset(
                                        'assets/images/yape.jpg',
                                        width: 190,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      setState(() => _showYape = !_showYape),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: p.secondary,
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: Icon(
                                    _showYape
                                        ? Icons.close_rounded
                                        : Icons.qr_code_rounded,
                                    size: 17,
                                  ),
                                  label: Text(
                                    _showYape
                                        ? 'Ocultar QR'
                                        : 'Ver QR de Yape',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 260,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: p.cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.borderColor),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.public_rounded,
                                        size: 18, color: p.secondary),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Otros Países',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: p.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Usa PayPal para apoyar:',
                                  style: TextStyle(color: p.textSecondary),
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    await launchUrl(
                                      Uri.parse(LeccionConstants.paypalUrl),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0070BA),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.payment_rounded,
                                      size: 17),
                                  label: const Text('Apoyar con PayPal'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'serif',
        fontSize: 17.5,
        fontWeight: FontWeight.w700,
        color: widget.palette.primary,
      ),
    );
  }
}
