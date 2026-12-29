import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../models/lesson.dart';
import '../state/leccion_controller.dart';
import '../widgets/community_modal.dart';
import '../widgets/highlightable_text.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    required this.controller,
    required this.palette,
    this.onOpenLessonsMenu,
  });

  final Lesson lesson;
  final LeccionController controller;
  final LeccionPalette palette;
  final VoidCallback? onOpenLessonsMenu;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _introExpanded = false;
  final Set<String> _expandedQuotes = <String>{};
  final Map<String, TextEditingController> _textControllers = {};
  final Set<String> _publishingIds = <String>{};

  @override
  void didUpdateWidget(covariant LessonScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lesson.id != widget.lesson.id) {
      _introExpanded = false;
      _expandedQuotes.clear();
      for (final c in _textControllers.values) {
        c.dispose();
      }
      _textControllers.clear();
    }
  }

  @override
  void dispose() {
    for (final c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String identifier) {
    return _textControllers.putIfAbsent(
      identifier,
      () => TextEditingController(
        text: widget.controller.savedResponses[identifier] ?? '',
      ),
    );
  }

  Future<void> _publish(
    String identifier,
    String questionTitle,
    TextEditingController textCtrl,
  ) async {
    setState(() => _publishingIds.add(identifier));
    try {
      await widget.controller.publishCommunityResponse(
        identifier: identifier,
        responseText: textCtrl.text,
        questionTitle: questionTitle,
      );
    } finally {
      if (mounted) setState(() => _publishingIds.remove(identifier));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final l = widget.lesson;
    final fs = c.fontScale;

    return Column(
      children: [
        // Barra fija de lectura y fuente (no se superpone con el contenido)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.cardBg,
            border: Border(bottom: BorderSide(color: p.borderColor)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Wrap(
                alignment: widget.onOpenLessonsMenu != null
                    ? WrapAlignment.spaceBetween
                    : WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (widget.onOpenLessonsMenu != null)
                    OutlinedButton.icon(
                      onPressed: widget.onOpenLessonsMenu,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.secondary,
                        side: BorderSide(
                          color: p.secondary.withValues(alpha: 0.45),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.list_alt_rounded, size: 17),
                      label: const Text(
                        'Lecciones',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  _FontSizePillBar(
                    palette: p,
                    fontScale: fs,
                    onDecrease: c.decreaseFontSize,
                    onIncrease: c.increaseFontSize,
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 28),
            children: [
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 880),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: p.isDark
                            ? const Color(0x40000000)
                            : const Color(0x14182948),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              l.icon == 'star'
                                  ? Icons.star_rounded
                                  : Icons.book_rounded,
                              color: p.secondary,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l.title,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 20 * fs,
                                  fontWeight: FontWeight.w700,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (l.date.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: p.accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: p.accent.withValues(alpha: 0.30),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_month_rounded,
                                    size: 15, color: p.accent),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    l.date,
                                    style: TextStyle(
                                      fontSize: 13 * fs,
                                      fontWeight: FontWeight.w600,
                                      color: p.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (l.intro.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        InkWell(
                          onTap: () =>
                              setState(() => _introExpanded = !_introExpanded),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [p.introBgStart, p.introBgEnd],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border(
                                left: BorderSide(color: p.secondary, width: 4),
                              ),
                            ),
                            child: Row(
                              children: [
                                AnimatedRotation(
                                  turns: _introExpanded ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: p.textPrimary),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _introExpanded
                                        ? 'Ocultar introducción'
                                        : 'Ver introducción de la lección',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5 * fs,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_introExpanded)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [p.quoteBgStart, p.quoteBgEnd],
                              ),
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(12),
                              ),
                              border: Border(
                                left: BorderSide(color: p.secondary, width: 4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < l.intro.length; i++) ...[
                                  HighlightableText(
                                    blockKey: '${l.id}-intro-$i',
                                    text: l.intro[i],
                                    controller: c,
                                    palette: p,
                                    style: TextStyle(
                                      fontSize: 15 * fs,
                                      height: 1.65,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  if (i < l.intro.length - 1)
                                    const SizedBox(height: 10),
                                ],
                              ],
                            ),
                          ),
                      ],
                      const SizedBox(height: 18),
                      for (var sIdx = 0; sIdx < l.sections.length; sIdx++)
                        _buildSection(l, l.sections[sIdx], sIdx, p, c, fs),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
    Lesson l,
    LessonSection s,
    int sIdx,
    LeccionPalette p,
    LeccionController c,
    double fs,
  ) {
    if (s.type == LessonSectionType.additionalStudy) {
      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.questionBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.title,
              style: TextStyle(
                fontSize: 17 * fs,
                fontWeight: FontWeight.w700,
                color: p.primary,
              ),
            ),
            const SizedBox(height: 10),
            for (var pIdx = 0; pIdx < s.paragraphs.length; pIdx++) ...[
              HighlightableText(
                blockKey: '${l.id}-add-$sIdx-$pIdx',
                text: s.paragraphs[pIdx],
                controller: c,
                palette: p,
                style: TextStyle(
                  fontSize: 15 * fs,
                  height: 1.6,
                  color: p.textPrimary,
                ),
              ),
              if (pIdx < s.paragraphs.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      );
    }

    if (s.type == LessonSectionType.notes) {
      final notesId = buildResponseIdentifier(
        lessonTitle: l.title,
        isNotes: true,
      );
      final textCtrl = _controllerFor(notesId);
      final status = c.inlineSaveStatus[notesId];

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.questionBg,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: p.secondary, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.sticky_note_2_rounded, color: p.secondary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.title,
                    style: TextStyle(
                      fontSize: 16.5 * fs,
                      fontWeight: FontWeight.w700,
                      color: p.secondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textCtrl,
              minLines: 4,
              maxLines: 8,
              style: TextStyle(color: p.textPrimary, fontSize: 14.5 * fs),
              decoration: InputDecoration(
                hintText: 'Escribe tus notas adicionales aquí...',
                hintStyle: TextStyle(color: p.textSecondary),
                filled: true,
                fillColor: p.inputBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: p.secondary),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildResponseActions(
              p: p,
              c: c,
              identifier: notesId,
              textCtrl: textCtrl,
              saveLabel: 'Guardar notas',
              savedStatusText: 'Notas guardadas',
              status: status,
            ),
          ],
        ),
      );
    }

    // Day Section
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (s.dayTitle.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 18, color: p.secondary),
                const SizedBox(width: 8),
                Text(
                  s.dayTitle,
                  style: TextStyle(
                    fontSize: 18 * fs,
                    fontWeight: FontWeight.w700,
                    color: p.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          for (var pIdx = 0; pIdx < s.paragraphs.length; pIdx++) ...[
            HighlightableText(
              blockKey: '${l.id}-p-$sIdx-$pIdx',
              text: s.paragraphs[pIdx],
              controller: c,
              palette: p,
              style: TextStyle(
                fontSize: 15.2 * fs,
                height: 1.65,
                color: p.textPrimary,
              ),
            ),
            if (pIdx < s.paragraphs.length - 1) const SizedBox(height: 12),
          ],
          for (var qIdx = 0; qIdx < s.questions.length; qIdx++)
            _buildQuestion(l, s, sIdx, s.questions[qIdx], qIdx, p, c, fs),
        ],
      ),
    );
  }

  Widget _buildQuestion(
    Lesson l,
    LessonSection s,
    int sIdx,
    LessonQuestion q,
    int qIdx,
    LeccionPalette p,
    LeccionController c,
    double fs,
  ) {
    final quoteKey = '${sIdx}_$qIdx';
    final quoteOpen = _expandedQuotes.contains(quoteKey);
    final identifier = buildResponseIdentifier(
      lessonTitle: l.title,
      dayTitle: s.dayTitle,
      questionText: q.questionText,
    );
    final textCtrl = q.hasResponse ? _controllerFor(identifier) : null;
    final status = q.hasResponse ? c.inlineSaveStatus[identifier] : null;
    final isPublishing = _publishingIds.contains(identifier);

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.questionBg,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: p.secondary, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HighlightableText(
            blockKey: '${l.id}-q-$sIdx-$qIdx',
            text: q.questionText,
            controller: c,
            palette: p,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15.5 * fs,
              height: 1.5,
              color: p.primary,
            ),
          ),
          if (q.verses.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [p.verseBgStart, p.verseBgEnd],
                ),
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(12),
                ),
                border: Border(left: BorderSide(color: p.secondary, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var vIdx = 0; vIdx < q.verses.length; vIdx++) ...[
                    HighlightableText(
                      blockKey: '${l.id}-v-$sIdx-$qIdx-$vIdx',
                      text: q.verses[vIdx].text,
                      leadingBoldPrefix: q.verses[vIdx].ref,
                      leadingBoldStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15 * fs,
                        height: 1.6,
                        color: p.secondary,
                      ),
                      controller: c,
                      palette: p,
                      style: TextStyle(
                        fontSize: 15 * fs,
                        height: 1.6,
                        color: p.textPrimary,
                      ),
                    ),
                    if (vIdx < q.verses.length - 1) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          if (q.quotes.isNotEmpty) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                setState(() {
                  if (quoteOpen) {
                    _expandedQuotes.remove(quoteKey);
                  } else {
                    _expandedQuotes.add(quoteKey);
                  }
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedRotation(
                      turns: quoteOpen ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: Icon(Icons.keyboard_arrow_down_rounded,
                          size: 18, color: p.secondary),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      quoteOpen ? 'Ocultar cita' : 'Ver cita',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14 * fs,
                        color: p.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (quoteOpen)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [p.quoteBgStart, p.quoteBgEnd],
                  ),
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(12),
                  ),
                  border: Border(left: BorderSide(color: p.accent, width: 4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var cIdx = 0; cIdx < q.quotes.length; cIdx++) ...[
                      HighlightableText(
                        blockKey: '${l.id}-c-$sIdx-$qIdx-$cIdx',
                        text: q.quotes[cIdx],
                        controller: c,
                        palette: p,
                        style: TextStyle(
                          fontSize: 14.8 * fs,
                          height: 1.6,
                          color: p.textPrimary,
                        ),
                      ),
                      if (cIdx < q.quotes.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
          ],
          if (q.hasResponse && textCtrl != null) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_note_rounded, color: p.secondary, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      'Mi respuesta:',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5 * fs,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => CommunityModal(
                          identifier: identifier,
                          questionTitle: q.questionText,
                          controller: c,
                          palette: p,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            p.isDark ? p.secondary : const Color(0xFF1A2236),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.forum_rounded, size: 15),
                      label: const Text(
                        'Respuestas',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: c.currentUser != null
                          ? 'Publicar respuesta en la comunidad'
                          : 'Inicia sesión con Google para publicar',
                      child: SizedBox(
                        width: 34,
                        height: 32,
                        child: ElevatedButton(
                          onPressed: c.currentUser == null || isPublishing
                              ? null
                              : () => _publish(
                                    identifier,
                                    q.questionText,
                                    textCtrl,
                                  ),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: const Color(0xFF34A853),
                            disabledBackgroundColor: const Color(0xFF9AA0A6),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: isPublishing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.share_rounded, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: textCtrl,
              minLines: 3,
              maxLines: 6,
              style: TextStyle(color: p.textPrimary, fontSize: 14.5 * fs),
              decoration: InputDecoration(
                hintText: 'Escribe tu respuesta aquí...',
                hintStyle: TextStyle(color: p.textSecondary),
                filled: true,
                fillColor: p.inputBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: p.secondary),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildResponseActions(
              p: p,
              c: c,
              identifier: identifier,
              textCtrl: textCtrl,
              saveLabel: 'Guardar',
              savedStatusText: 'Respuesta guardada',
              status: status,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResponseActions({
    required LeccionPalette p,
    required LeccionController c,
    required String identifier,
    required TextEditingController textCtrl,
    required String saveLabel,
    required String savedStatusText,
    required String? status,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                textCtrl.clear();
                c.clearLocalResponse(identifier);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: p.textSecondary,
                side: BorderSide(color: p.inputBorder),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: const Text('Limpiar', style: TextStyle(fontSize: 13)),
            ),
            ElevatedButton.icon(
              onPressed: () => c.saveLocalResponse(identifier, textCtrl.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.secondary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.save_rounded, size: 16),
              label: Text(saveLabel, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
        if (status != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.check_circle_rounded, size: 16, color: p.accent),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  status == 'saved' ? savedStatusText : 'Respuesta eliminada',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: p.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FontSizePillBar extends StatelessWidget {
  const _FontSizePillBar({
    required this.palette,
    required this.fontScale,
    required this.onDecrease,
    required this.onIncrease,
  });

  final LeccionPalette palette;
  final double fontScale;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final pct = (fontScale * 100).round();

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.softPanel,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pillBtn(
            tooltip: 'Disminuir tamaño de fuente',
            label: 'A−',
            onTap: fontScale > 0.7 ? onDecrease : null,
            p: p,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$pct%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.textSecondary,
              ),
            ),
          ),
          _pillBtn(
            tooltip: 'Aumentar tamaño de fuente',
            label: 'A+',
            onTap: fontScale < 1.5 ? onIncrease : null,
            p: p,
          ),
        ],
      ),
    );
  }

  Widget _pillBtn({
    required String tooltip,
    required String label,
    required VoidCallback? onTap,
    required LeccionPalette p,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: onTap == null ? Colors.transparent : p.cardSolid,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: onTap == null
                    ? p.textSecondary.withValues(alpha: 0.4)
                    : p.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
