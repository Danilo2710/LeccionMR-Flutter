import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../state/leccion_controller.dart';

class LeccionDrawer extends StatelessWidget {
  const LeccionDrawer({
    super.key,
    required this.controller,
  });

  final LeccionController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF10192D),
      child: LeccionNavigationPanel(
        controller: controller,
        isDrawer: true,
        onCloseDrawer: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class LeccionNavigationPanel extends StatefulWidget {
  const LeccionNavigationPanel({
    super.key,
    required this.controller,
    this.isDrawer = false,
    this.onCloseDrawer,
  });

  final LeccionController controller;
  final bool isDrawer;
  final VoidCallback? onCloseDrawer;

  @override
  State<LeccionNavigationPanel> createState() => _LeccionNavigationPanelState();
}

class _LeccionNavigationPanelState extends State<LeccionNavigationPanel> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateSection(VoidCallback action) {
    if (widget.isDrawer) {
      widget.onCloseDrawer?.call();
    }
    action();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final activeId = c.currentLesson?.id;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? c.lessons
        : c.lessons
            .where(
              (l) =>
                  l.title.toLowerCase().contains(q) ||
                  l.date.toLowerCase().contains(q),
            )
            .toList(growable: false);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF10192D),
            Color(0xFF15253E),
            Color(0xFF101A2E),
          ],
        ),
        border: Border(
          right: BorderSide(color: Color(0x2EDFA14B)),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x880A101E), Color(0x2E256F63)],
                ),
                border: Border(
                  bottom: BorderSide(color: Color(0x1AFFFFFF)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: const Color(0x99DFA14B),
                        width: 1.4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/icon.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Escuela Sabática',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          LeccionConstants.semesterSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFECC173),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.isDrawer)
                    IconButton(
                      onPressed: widget.onCloseDrawer,
                      tooltip: 'Cerrar menú',
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                ],
              ),
            ),

            // Secciones principales
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 6, bottom: 6),
                    child: Text(
                      'SECCIONES',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: Color(0x88FFFFFF),
                      ),
                    ),
                  ),
                  _SectionShortcutTile(
                    icon: Icons.home_rounded,
                    label: 'Inicio',
                    selected: c.activeSection == AppSection.home,
                    onTap: () => _navigateSection(c.openHome),
                  ),
                  const SizedBox(height: 4),
                  _SectionShortcutTile(
                    icon: Icons.wb_sunny_rounded,
                    label: 'Matutinas y Vespertinas',
                    selected: c.activeSection == AppSection.matutinas,
                    onTap: () => _navigateSection(c.openMatutinas),
                  ),
                  const SizedBox(height: 4),
                  _SectionShortcutTile(
                    icon: Icons.info_rounded,
                    label: 'Información y Apoyo',
                    selected: c.activeSection == AppSection.about,
                    onTap: () => _navigateSection(c.openAbout),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0x14FFFFFF)),

            // Filtro de lecciones
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LECCIONES (${c.lessons.length})',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: Color(0x88FFFFFF),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0x12FFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x1FFFFFFF)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 16,
                          color: Color(0xFFECC173),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _query = v),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Buscar lección...',
                              hintStyle: TextStyle(
                                color: Color(0x80FFFFFF),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        if (_query.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            child: const Icon(
                              Icons.close_rounded,
                              size: 15,
                              color: Colors.white60,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Lista de lecciones
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                itemCount: filtered.length,
                itemBuilder: (_, idx) {
                  final lesson = filtered[idx];
                  final selected = lesson.id == activeId &&
                      c.activeSection == AppSection.lesson;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Material(
                      color: selected
                          ? const Color(0x38DFA14B)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: selected
                              ? const Color(0x73DFA14B)
                              : Colors.transparent,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () =>
                            _navigateSection(() => c.openLesson(lesson.id)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  lesson.icon == 'star'
                                      ? Icons.star_rounded
                                      : Icons.book_rounded,
                                  size: 17,
                                  color: const Color(0xFFDFA14B),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lesson.title,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (lesson.date.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today_rounded,
                                            size: 11,
                                            color: Color(0xCCECC173),
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              lesson.date,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11.2,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xB8ECC173),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Footer del panel
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: const BoxDecoration(
                color: Color(0x33000000),
                border: Border(
                  top: BorderSide(color: Color(0x1AFFFFFF)),
                ),
              ),
              child: const Column(
                children: [
                  Text(
                    LeccionConstants.semesterSubtitle,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    LeccionConstants.appSubtitle,
                    style: TextStyle(
                      color: Color(0xFFDFA14B),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionShortcutTile extends StatelessWidget {
  const _SectionShortcutTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0x2EDFA14B) : const Color(0x0AFFFFFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(
          color: selected ? const Color(0x66DFA14B) : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0x26DFA14B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: const Color(0xFFECC173)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
