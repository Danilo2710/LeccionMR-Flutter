import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

class MatutinaAudioHandler extends BaseAudioHandler with SeekHandler {
  MatutinaAudioHandler() {
    _init();
  }

  final AudioPlayer _player = AudioPlayer();

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  Future<void> _init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {}

    _player.playbackEventStream.listen(_broadcastState);
    _player.durationStream.listen((dur) {
      final cur = mediaItem.value;
      if (cur != null && dur != null && cur.duration != dur) {
        mediaItem.add(cur.copyWith(duration: dur));
      }
    });
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        playing ? MediaControl.pause : MediaControl.play,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.playPause,
      },
      androidCompactActionIndices: const [0, 1],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
    ));
  }

  Future<bool> checkAudioExists(String url) async {
    try {
      final res = await http
          .head(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<void> playUrl({
    required String url,
    required String title,
    required String subtitle,
  }) async {
    mediaItem.add(MediaItem(
      id: url,
      title: title,
      artist: subtitle,
      album: 'Luz para el Alma 2027',
    ));
    await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
    await _player.play();
  }

  Future<void> setVolume(double v) => _player.setVolume(v.clamp(0.0, 1.0));

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }
}

Future<MatutinaAudioHandler> initMatutinaAudioService() async {
  try {
    return await AudioService.init(
      builder: () => MatutinaAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.danilosandoval.LeccionMR_2027.audio',
        androidNotificationChannelName: 'Matutinas y Vespertinas',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'mipmap/ic_launcher',
      ),
    );
  } catch (_) {
    return MatutinaAudioHandler();
  }
}
