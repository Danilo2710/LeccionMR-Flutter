import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../models/community_response.dart';
import '../state/leccion_controller.dart';

class CommunityModal extends StatefulWidget {
  const CommunityModal({
    super.key,
    required this.identifier,
    required this.questionTitle,
    required this.controller,
    required this.palette,
  });

  final String identifier;
  final String questionTitle;
  final LeccionController controller;
  final LeccionPalette palette;

  @override
  State<CommunityModal> createState() => _CommunityModalState();
}

class _CommunityModalState extends State<CommunityModal> {
  late final Future<List<CommunityResponse>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.controller.loadCommunityResponses(widget.identifier);
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Fecha desconocida';
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Dialog(
      backgroundColor: p.cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.borderColor)),
              ),
              child: Row(
                children: [
                  Icon(Icons.forum_rounded, color: p.secondary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Respuestas: ${widget.questionTitle}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: p.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: p.textSecondary),
                  ),
                ],
              ),
            ),
            Flexible(
              child: FutureBuilder<List<CommunityResponse>>(
                future: _future,
                builder: (_, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: p.secondary),
                          const SizedBox(height: 12),
                          Text(
                            'Cargando...',
                            style: TextStyle(color: p.textSecondary),
                          ),
                        ],
                      ),
                    );
                  }
                  if (snap.hasError) {
                    return const Padding(
                      padding: EdgeInsets.all(28),
                      child: Text(
                        'Error al cargar las respuestas',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFFE74C3C)),
                      ),
                    );
                  }
                  final list = snap.data ?? const [];
                  if (list.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'Aún no hay respuestas. ¡Sé el primero en publicar!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.textSecondary),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(14),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final item = list[idx];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: p.bgTop,
                          borderRadius: BorderRadius.circular(10),
                          border: Border(
                            left: BorderSide(color: p.secondary, width: 3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: p.borderColor,
                                  backgroundImage: item.userPhoto.isNotEmpty
                                      ? NetworkImage(item.userPhoto)
                                      : null,
                                  child: item.userPhoto.isEmpty
                                      ? Icon(Icons.person_rounded,
                                          size: 16, color: p.textSecondary)
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatDate(item.timestamp),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.responseText,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: p.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
