import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../state/leccion_controller.dart';

class BottomMatutinaPlayer extends StatefulWidget {
  const BottomMatutinaPlayer({
    super.key,
    required this.controller,
  });

  final LeccionController controller;

  @override
  State<BottomMatutinaPlayer> createState() => _BottomMatutinaPlayerState();
}

class _BottomMatutinaPlayerState extends State<BottomMatutinaPlayer> {
  double? _dragSeconds;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    if (!c.isPlayerVisible) return const SizedBox.shrink();

    final durSec = c.audioDuration.inSeconds > 0
        ? c.audioDuration.inSeconds.toDouble()
        : 1.0;
    final posSec = (_dragSeconds ?? c.audioPosition.inSeconds.toDouble())
        .clamp(0.0, durSec);

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: const BoxDecoration(
          color: Color(0xF70E172A),
          border: Border(top: BorderSide(color: Color(0x45DFA14B))),
          boxShadow: [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 24,
              offset: Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.isPlayerMorning
                        ? const Color(0x2EE67E22)
                        : const Color(0x2E9B59B6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    c.isPlayerMorning
                        ? Icons.wb_sunny_rounded
                        : Icons.nightlight_round,
                    color: c.isPlayerMorning
                        ? const Color(0xFFF39C12)
                        : const Color(0xFFD2B4DE),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.playerTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        c.playerDateLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: c.toggleMute,
                  tooltip: c.playerVolume > 0 ? 'Silenciar' : 'Activar volumen',
                  icon: Icon(
                    c.playerVolume == 0
                        ? Icons.volume_off_rounded
                        : (c.playerVolume < 0.5
                            ? Icons.volume_down_rounded
                            : Icons.volume_up_rounded),
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
                IconButton(
                  onPressed: c.closeAudioPlayer,
                  tooltip: 'Cerrar Reproductor',
                  icon: const Icon(Icons.close_rounded,
                      color: Color(0xFFE74C3C), size: 22),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: c.toggleAudioPlayPause,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(),
                      backgroundColor: const Color(0xFFD98A3E),
                      foregroundColor: Colors.white,
                    ),
                    child: c.isBuffering
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            c.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 20,
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  LeccionConstants.formatDuration(
                    Duration(seconds: posSec.round()),
                  ),
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
                Expanded(
                  child: Slider(
                    min: 0,
                    max: durSec,
                    value: posSec,
                    onChanged: (v) => setState(() => _dragSeconds = v),
                    onChangeEnd: (v) async {
                      await c.seekAudio(Duration(seconds: v.round()));
                      if (mounted) setState(() => _dragSeconds = null);
                    },
                  ),
                ),
                Text(
                  LeccionConstants.formatDuration(c.audioDuration),
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
