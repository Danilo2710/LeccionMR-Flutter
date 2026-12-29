import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../models/matutina.dart';
import '../state/leccion_controller.dart';

class MatutinasScreen extends StatelessWidget {
  const MatutinasScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final LeccionController controller;
  final LeccionPalette palette;

  static const _monthNames = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const _dayNames = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final mat = c.selectedMatutina;
    final today = DateTime.now();

    final firstDay =
        DateTime(c.displayedMonth.year, c.displayedMonth.month, 1);
    final daysInMonth =
        DateTime(c.displayedMonth.year, c.displayedMonth.month + 1, 0).day;
    final startingWeekday = firstDay.weekday % 7; // Sunday = 0
    final prevMonthLastDay =
        DateTime(c.displayedMonth.year, c.displayedMonth.month, 0).day;

    final calendarWidget = _buildCalendarCard(
      c: c,
      p: p,
      today: today,
      daysInMonth: daysInMonth,
      startingWeekday: startingWeekday,
      prevMonthLastDay: prevMonthLastDay,
    );
    final readingWidget = _buildReadingCard(c: c, p: p, mat: mat);

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 28),
      children: [
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1020),
            padding: const EdgeInsets.all(18),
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
                      Icon(Icons.wb_sunny_rounded,
                          color: p.secondary, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Matutinas y Vespertinas',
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
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 780) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 340, child: calendarWidget),
                          const SizedBox(width: 18),
                          Expanded(child: readingWidget),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        calendarWidget,
                        const SizedBox(height: 18),
                        readingWidget,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard({
    required LeccionController c,
    required LeccionPalette p,
    required DateTime today,
    required int daysInMonth,
    required int startingWeekday,
    required int prevMonthLastDay,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.softPanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: c.prevMonth,
                icon: Icon(Icons.chevron_left_rounded, color: p.primary),
              ),
              Expanded(
                child: Text(
                  '${_monthNames[c.displayedMonth.month - 1]} ${c.displayedMonth.year}',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: p.primary,
                  ),
                ),
              ),
              IconButton(
                onPressed: c.nextMonth,
                icon: Icon(Icons.chevron_right_rounded, color: p.primary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: _dayNames
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: p.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 42,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (_, idx) {
              if (idx < startingWeekday) {
                final dayNum = prevMonthLastDay - startingWeekday + idx + 1;
                return Center(
                  child: Text(
                    '$dayNum',
                    style: TextStyle(
                      color: p.textSecondary.withValues(alpha: 0.4),
                    ),
                  ),
                );
              }
              final dayNum = idx - startingWeekday + 1;
              if (dayNum > daysInMonth) {
                return Center(
                  child: Text(
                    '${dayNum - daysInMonth}',
                    style: TextStyle(
                      color: p.textSecondary.withValues(alpha: 0.4),
                    ),
                  ),
                );
              }
              final cellDate = DateTime(
                c.displayedMonth.year,
                c.displayedMonth.month,
                dayNum,
              );
              final isToday = cellDate.year == today.year &&
                  cellDate.month == today.month &&
                  cellDate.day == today.day;
              final isSelected = cellDate.year == c.selectedDate.year &&
                  cellDate.month == c.selectedDate.month &&
                  cellDate.day == c.selectedDate.day;

              final bgColor = isSelected
                  ? p.secondary
                  : (isToday ? p.accent : p.cardSolid);
              final txtColor =
                  (isSelected || isToday) ? Colors.white : p.textPrimary;

              return Material(
                color: bgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: (isSelected || isToday)
                        ? Colors.transparent
                        : p.borderColor,
                  ),
                ),
                child: InkWell(
                  onTap: () => c.selectMatutinaDate(cellDate),
                  borderRadius: BorderRadius.circular(10),
                  child: Center(
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                        fontWeight: (isSelected || isToday)
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: txtColor,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReadingCard({
    required LeccionController c,
    required LeccionPalette p,
    required MatutinaEntry? mat,
  }) {
    if (mat == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.softPanel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'No hay meditaciones disponibles para esta fecha',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: p.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Selecciona otra fecha (Enero - Mayo 2027) para ver las meditaciones correspondientes.',
              style: TextStyle(color: p.textSecondary),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.softPanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: p.borderColor),
              ),
            ),
            child: Text(
              'Meditaciones para el ${LeccionController.formatDisplayDate(c.selectedDate)}',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 17.5,
                fontWeight: FontWeight.w700,
                color: p.primary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: c.shareCurrentMatutina,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.cardSolid,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.borderColor),
                  ),
                  child: Icon(Icons.share_rounded,
                      size: 18, color: p.secondary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: p.cardSolid,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.menu_book_rounded, size: 16, color: p.accent),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Año Bíblico: ${mat.bibleYear}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _meditationCard(
            p,
            title: 'Matutina',
            icon: Icons.wb_sunny_rounded,
            gradStart: p.morningStart,
            gradEnd: p.morningEnd,
            borderColor: p.secondary,
            verse: mat.morningVerse,
            reflection: mat.morningReflection,
            checking: c.checkingMorningAudio,
            available: c.morningAudioAvailable ?? false,
            onPlay: () => c.playMatutinaAudio(isMorning: true),
          ),
          const SizedBox(height: 16),
          _meditationCard(
            p,
            title: 'Vespertina',
            icon: Icons.nightlight_round,
            gradStart: p.eveningStart,
            gradEnd: p.eveningEnd,
            borderColor: const Color(0xFF3C639C),
            verse: mat.eveningVerse,
            reflection: mat.eveningReflection,
            checking: c.checkingEveningAudio,
            available: c.eveningAudioAvailable ?? false,
            onPlay: () => c.playMatutinaAudio(isMorning: false),
          ),
        ],
      ),
    );
  }

  Widget _meditationCard(
    LeccionPalette p, {
    required String title,
    required IconData icon,
    required Color gradStart,
    required Color gradEnd,
    required Color borderColor,
    required String verse,
    required String reflection,
    required bool checking,
    required bool available,
    required VoidCallback onPlay,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [gradStart, gradEnd]),
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: borderColor, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, size: 19, color: p.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: p.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: (!checking && available) ? onPlay : null,
                borderRadius: BorderRadius.circular(999),
                child: Opacity(
                  opacity: (!checking && !available) ? 0.5 : 1.0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: p.cardSolid,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (!checking && !available)
                            ? Colors.transparent
                            : p.borderColor,
                      ),
                    ),
                    child: checking
                        ? Padding(
                            padding: const EdgeInsets.all(9),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: p.secondary,
                            ),
                          )
                        : Icon(
                            available
                                ? Icons.play_arrow_rounded
                                : Icons.volume_off_rounded,
                            size: 19,
                            color: p.secondary,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Versículo: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                TextSpan(
                  text: verse,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontStyle: FontStyle.italic,
                    color: p.textPrimary,
                  ),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 14.5, height: 1.55),
          ),
          const SizedBox(height: 10),
          Text(
            reflection,
            style: TextStyle(
              fontSize: 14.2,
              height: 1.6,
              color: p.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
