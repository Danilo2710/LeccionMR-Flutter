import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/leccion_controller.dart';

class HighlightableText extends StatefulWidget {
  const HighlightableText({
    super.key,
    required this.blockKey,
    required this.text,
    required this.controller,
    required this.palette,
    required this.style,
    this.leadingBoldPrefix,
    this.leadingBoldStyle,
  });

  final String blockKey;
  final String text;
  final LeccionController controller;
  final LeccionPalette palette;
  final TextStyle style;
  final String? leadingBoldPrefix;
  final TextStyle? leadingBoldStyle;

  @override
  State<HighlightableText> createState() => _HighlightableTextState();
}

class _HighlightableTextState extends State<HighlightableText> {
  TextSelection _selection = const TextSelection.collapsed(offset: -1);

  int get _prefixLen =>
      widget.leadingBoldPrefix != null && widget.leadingBoldPrefix!.isNotEmpty
          ? widget.leadingBoldPrefix!.length + 1
          : 0;

  TextSpan _buildSpan() {
    final fullPrefix = _prefixLen > 0 ? '${widget.leadingBoldPrefix} ' : '';
    final fullText = '$fullPrefix${widget.text}';
    final relevant = widget.controller.currentHighlights
        .where((h) => h.blockKey == widget.blockKey)
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    if (relevant.isEmpty) {
      if (_prefixLen > 0) {
        return TextSpan(
          children: [
            TextSpan(text: fullPrefix, style: widget.leadingBoldStyle),
            TextSpan(text: widget.text, style: widget.style),
          ],
        );
      }
      return TextSpan(text: widget.text, style: widget.style);
    }

    final children = <TextSpan>[];
    var cursor = 0;
    for (final hl in relevant) {
      final start = hl.start.clamp(0, fullText.length);
      final end = hl.end.clamp(0, fullText.length);
      if (start >= end || end <= cursor) continue;

      if (start > cursor) {
        _appendStyledSlice(children, fullText, cursor, start, null);
      }
      final colorOpt = HighlightColorKey.fromKey(hl.colorKey);
      final bg =
          widget.palette.isDark ? colorOpt.darkColor : colorOpt.lightColor;
      _appendStyledSlice(children, fullText, start, end, bg);
      cursor = end;
    }

    if (cursor < fullText.length) {
      _appendStyledSlice(children, fullText, cursor, fullText.length, null);
    }

    return TextSpan(children: children);
  }

  void _appendStyledSlice(
    List<TextSpan> target,
    String fullText,
    int start,
    int end,
    Color? highlightBg,
  ) {
    if (start >= end) return;
    if (_prefixLen > 0 && start < _prefixLen && end > _prefixLen) {
      target.add(TextSpan(
        text: fullText.substring(start, _prefixLen),
        style: (widget.leadingBoldStyle ?? widget.style)
            .copyWith(backgroundColor: highlightBg),
      ));
      target.add(TextSpan(
        text: fullText.substring(_prefixLen, end),
        style: widget.style.copyWith(backgroundColor: highlightBg),
      ));
      return;
    }

    final baseStyle = (end <= _prefixLen && widget.leadingBoldStyle != null)
        ? widget.leadingBoldStyle!
        : widget.style;
    target.add(TextSpan(
      text: fullText.substring(start, end),
      style: highlightBg != null
          ? baseStyle.copyWith(backgroundColor: highlightBg)
          : baseStyle,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final hasSel = !_selection.isCollapsed && _selection.start != _selection.end;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText.rich(
          _buildSpan(),
          onSelectionChanged: (sel, _) {
            if (!mounted) return;
            setState(() => _selection = sel);
          },
          contextMenuBuilder: (ctx, editableTextState) {
            final items = editableTextState.contextMenuButtonItems;
            return AdaptiveTextSelectionToolbar.buttonItems(
              anchors: editableTextState.contextMenuAnchors,
              buttonItems: [
                ...items,
                for (final hl in HighlightColorKey.values)
                  ContextMenuButtonItem(
                    label: hl.label,
                    onPressed: () {
                      final s = _selection.start < _selection.end
                          ? _selection.start
                          : _selection.end;
                      final e = _selection.start < _selection.end
                          ? _selection.end
                          : _selection.start;
                      editableTextState.hideToolbar();
                      widget.controller.addHighlight(
                        blockKey: widget.blockKey,
                        start: s,
                        end: e,
                        colorKey: hl.keyName,
                      );
                    },
                  ),
                ContextMenuButtonItem(
                  label: 'Quitar',
                  onPressed: () {
                    final s = _selection.start < _selection.end
                        ? _selection.start
                        : _selection.end;
                    final e = _selection.start < _selection.end
                        ? _selection.end
                        : _selection.start;
                    editableTextState.hideToolbar();
                    widget.controller.eraseHighlights(
                      blockKey: widget.blockKey,
                      start: s,
                      end: e,
                    );
                  },
                ),
              ],
            );
          },
        ),
        if (hasSel)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: widget.palette.isDark
                      ? const Color(0xFF1F2B44)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: widget.palette.borderColor),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final hl in HighlightColorKey.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () {
                            final s = _selection.start < _selection.end
                                ? _selection.start
                                : _selection.end;
                            final e = _selection.start < _selection.end
                                ? _selection.end
                                : _selection.start;
                            widget.controller.addHighlight(
                              blockKey: widget.blockKey,
                              start: s,
                              end: e,
                              colorKey: hl.keyName,
                            );
                            setState(() => _selection =
                                const TextSelection.collapsed(offset: -1));
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: hl.lightColor.withValues(alpha: 1.0),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () {
                        final s = _selection.start < _selection.end
                            ? _selection.start
                            : _selection.end;
                        final e = _selection.start < _selection.end
                            ? _selection.end
                            : _selection.start;
                        widget.controller.eraseHighlights(
                          blockKey: widget.blockKey,
                          start: s,
                          end: e,
                        );
                        setState(() => _selection =
                            const TextSelection.collapsed(offset: -1));
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFF475569),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cleaning_services_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
