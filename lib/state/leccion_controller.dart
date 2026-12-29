import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../core/app_constants.dart';
import '../models/community_response.dart';
import '../models/lesson.dart';
import '../models/matutina.dart';
import '../services/auth_community_service.dart';
import '../services/lesson_repository.dart';
import '../services/matutina_audio_handler.dart';

enum ToastType { info, success, error }

class ToastNotice {
  const ToastNotice({required this.message, required this.type});

  final String message;
  final ToastType type;
}

class LeccionController extends ChangeNotifier {
  LeccionController({
    required this.audioHandler,
    LessonRepository? repository,
    AuthCommunityService? authService,
  })  : _repository = repository ?? const LessonRepository(),
        _authService = authService ?? AuthCommunityService();

  final MatutinaAudioHandler audioHandler;
  final LessonRepository _repository;
  final AuthCommunityService _authService;

  bool isInitialized = false;
  bool splashVisible = true;
  bool isDarkMode = false;
  double fontScale = 1.0;

  AppSection activeSection = AppSection.home;
  Lesson? currentLesson;
  List<Lesson> lessons = const [];
  Map<String, MatutinaEntry> matutinas = const {};

  // Auth & Community
  AuthUserSummary? currentUser;
  bool isSigningIn = false;
  StreamSubscription<AuthUserSummary?>? _authSub;

  // Lesson saved responses & highlights
  final Map<String, String> savedResponses = {};
  final Map<String, String> inlineSaveStatus = {};
  final List<TextHighlight> currentHighlights = [];

  // Matutinas & Calendar state
  DateTime displayedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDate = DateTime.now();
  bool checkingMorningAudio = false;
  bool checkingEveningAudio = false;
  bool? morningAudioAvailable;
  bool? eveningAudioAvailable;

  // Bottom audio player state
  bool isPlayerVisible = false;
  bool isPlayerMorning = true;
  String playerTitle = 'Meditación Matutina';
  String playerDateLabel = '';
  bool isPlaying = false;
  bool isBuffering = false;
  Duration audioPosition = Duration.zero;
  Duration audioDuration = Duration.zero;
  double playerVolume = 0.8;
  double _lastNonZeroVolume = 0.8;

  // Toast & Double-back exit
  ToastNotice? activeToast;
  Timer? _toastTimer;
  Timer? _splashTimer;
  DateTime? _lastBackPress;
  bool _isDisposed = false;
  final Map<String, Timer> _statusTimers = {};

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;

  Future<void> initialize() async {
    await _loadPreferences();
    lessons = await _repository.loadLessons();
    matutinas = await _repository.loadMatutinas();

    await _authService.initialize();
    currentUser = _authService.currentUser;
    _authSub = _authService.authStateChanges().listen((user) {
      currentUser = user;
      notifyListeners();
    });

    _posSub = audioHandler.positionStream.listen((p) {
      audioPosition = p;
      notifyListeners();
    });
    _durSub = audioHandler.durationStream.listen((d) {
      if (d != null) {
        audioDuration = d;
        notifyListeners();
      }
    });
    _stateSub = audioHandler.playerStateStream.listen((st) {
      isPlaying = st.playing;
      isBuffering = st.processingState == ProcessingState.loading ||
          st.processingState == ProcessingState.buffering;
      if (st.processingState == ProcessingState.completed) {
        isPlaying = false;
        audioPosition = audioDuration;
      }
      notifyListeners();
    });
    try {
      await audioHandler.setVolume(playerVolume);
    } catch (_) {}

    isInitialized = true;
    _safeNotify();

    _splashTimer?.cancel();
    _splashTimer = Timer(const Duration(milliseconds: 2500), () {
      if (splashVisible) dismissSplash();
    });
  }

  void dismissSplash() {
    _splashTimer?.cancel();
    if (!splashVisible) return;
    splashVisible = false;
    _safeNotify();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getString(LeccionConstants.prefTheme) == 'dark';
    final savedSize =
        double.tryParse(prefs.getString(LeccionConstants.prefFontSize) ?? '');
    if (savedSize != null && savedSize >= 0.7 && savedSize <= 1.55) {
      fontScale = savedSize;
    }
  }

  Future<void> toggleTheme() async {
    isDarkMode = !isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      LeccionConstants.prefTheme,
      isDarkMode ? 'dark' : 'light',
    );
  }

  Future<void> increaseFontSize() async {
    if (fontScale < 1.5) {
      fontScale = ((fontScale + 0.1) * 10).round() / 10.0;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(LeccionConstants.prefFontSize, '$fontScale');
    }
  }

  Future<void> decreaseFontSize() async {
    if (fontScale > 0.7) {
      fontScale = ((fontScale - 0.1) * 10).round() / 10.0;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(LeccionConstants.prefFontSize, '$fontScale');
    }
  }

  void _updateWakelock(bool enable) {
    if (kIsWeb) return;
    if (enable) {
      WakelockPlus.enable().catchError((_) {});
    } else {
      WakelockPlus.disable().catchError((_) {});
    }
  }

  Future<void> openHome() async {
    activeSection = AppSection.home;
    currentLesson = null;
    _updateWakelock(false);
    notifyListeners();
  }

  Future<void> openMatutinas() async {
    activeSection = AppSection.matutinas;
    currentLesson = null;
    _updateWakelock(false);
    final now = DateTime.now();
    displayedMonth = DateTime(now.year, now.month);
    await selectMatutinaDate(now);
  }

  void openAbout() {
    activeSection = AppSection.about;
    currentLesson = null;
    _updateWakelock(false);
    notifyListeners();
  }

  Future<void> openLesson(String lessonId) async {
    final found = lessons.where((l) => l.id == lessonId);
    if (found.isEmpty) return;
    final lesson = found.first;
    currentLesson = lesson;
    activeSection = AppSection.lesson;
    inlineSaveStatus.clear();
    await _loadLessonLocalState(lesson);
    _updateWakelock(true);
    notifyListeners();
  }

  Future<void> _loadLessonLocalState(Lesson lesson) async {
    final prefs = await SharedPreferences.getInstance();
    savedResponses.clear();

    for (final s in lesson.sections) {
      if (s.type == LessonSectionType.notes) {
        final id = buildResponseIdentifier(
          lessonTitle: lesson.title,
          isNotes: true,
        );
        savedResponses[id] = prefs.getString(id) ?? '';
      } else {
        for (final q in s.questions) {
          if (q.hasResponse) {
            final id = buildResponseIdentifier(
              lessonTitle: lesson.title,
              dayTitle: s.dayTitle,
              questionText: q.questionText,
            );
            savedResponses[id] = prefs.getString(id) ?? '';
          }
        }
      }
    }

    currentHighlights.clear();
    final hlRaw = prefs.getString('highlights-${lesson.title}');
    if (hlRaw != null && hlRaw.isNotEmpty) {
      try {
        final list = jsonDecode(hlRaw);
        if (list is List) {
          currentHighlights.addAll(
            list
                .whereType<Map>()
                .map((e) => TextHighlight.fromJson(Map<String, dynamic>.from(e))),
          );
        }
      } catch (_) {}
    }
  }

  Future<void> saveLocalResponse(String identifier, String text) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = text.trim();
    if (trimmed.isNotEmpty) {
      await prefs.setString(identifier, text);
      savedResponses[identifier] = text;
      inlineSaveStatus[identifier] = 'saved';
    } else {
      await prefs.remove(identifier);
      savedResponses[identifier] = '';
      inlineSaveStatus[identifier] = 'cleared';
    }
    _safeNotify();

    _statusTimers[identifier]?.cancel();
    _statusTimers[identifier] = Timer(const Duration(seconds: 3), () {
      if (inlineSaveStatus.containsKey(identifier)) {
        inlineSaveStatus.remove(identifier);
        _safeNotify();
      }
    });
  }

  Future<void> clearLocalResponse(String identifier) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(identifier);
    savedResponses[identifier] = '';
    inlineSaveStatus[identifier] = 'cleared';
    _safeNotify();

    _statusTimers[identifier]?.cancel();
    _statusTimers[identifier] = Timer(const Duration(seconds: 3), () {
      if (inlineSaveStatus.containsKey(identifier)) {
        inlineSaveStatus.remove(identifier);
        _safeNotify();
      }
    });
  }

  Future<void> addHighlight({
    required String blockKey,
    required int start,
    required int end,
    required String colorKey,
  }) async {
    if (currentLesson == null || start >= end) return;
    currentHighlights.removeWhere((h) =>
        h.blockKey == blockKey && !(h.end <= start || h.start >= end));
    currentHighlights.add(TextHighlight(
      id: DateTime.now().millisecondsSinceEpoch,
      blockKey: blockKey,
      start: start,
      end: end,
      colorKey: colorKey,
    ));
    await _persistHighlights();
    showToast('Texto resaltado guardado', type: ToastType.success);
    notifyListeners();
  }

  Future<void> eraseHighlights({
    required String blockKey,
    required int start,
    required int end,
  }) async {
    if (currentLesson == null) return;
    final before = currentHighlights.length;
    currentHighlights.removeWhere((h) =>
        h.blockKey == blockKey && !(h.end <= start || h.start >= end));
    if (currentHighlights.length != before) {
      await _persistHighlights();
      showToast('Resaltado eliminado', type: ToastType.info);
      notifyListeners();
    }
  }

  Future<void> _persistHighlights() async {
    if (currentLesson == null) return;
    final prefs = await SharedPreferences.getInstance();
    final key = 'highlights-${currentLesson!.title}';
    await prefs.setString(
      key,
      jsonEncode(currentHighlights.map((e) => e.toJson()).toList()),
    );
  }

  // Auth & Firestore Community
  Future<void> signInWithGoogle() async {
    if (isSigningIn) return;
    isSigningIn = true;
    notifyListeners();
    try {
      final user = await _authService.signInWithGoogle();
      currentUser = user;
      showToast('Sesión iniciada: ${user.displayName}', type: ToastType.success);
    } catch (e) {
      showToast(
        'Error al iniciar sesión con Google: $e',
        type: ToastType.error,
      );
    } finally {
      isSigningIn = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    currentUser = null;
    showToast('Sesión cerrada', type: ToastType.info);
    notifyListeners();
  }

  Future<void> publishCommunityResponse({
    required String identifier,
    required String responseText,
    required String questionTitle,
  }) async {
    if (currentUser == null) {
      showToast('Por favor, inicia sesión para publicar tu respuesta');
      return;
    }
    try {
      final published = await _authService.publishResponse(
        identifier: identifier,
        responseText: responseText,
        questionTitle: questionTitle,
      );
      showToast(
        published
            ? 'Respuesta publicada exitosamente!'
            : 'Respuesta eliminada exitosamente!',
        type: ToastType.success,
      );
    } catch (e) {
      showToast(
        'Error al procesar la respuesta: $e',
        type: ToastType.error,
      );
    }
  }

  Future<List<CommunityResponse>> loadCommunityResponses(String identifier) {
    return _authService.loadResponses(identifier);
  }

  // Calendar & Matutinas
  static String formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatDisplayDate(DateTime dt) {
    const months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    return '${dt.day} de ${months[dt.month - 1]} de ${dt.year}';
  }

  MatutinaEntry? get selectedMatutina => matutinas[formatDateKey(selectedDate)];

  void prevMonth() {
    displayedMonth = DateTime(displayedMonth.year, displayedMonth.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    displayedMonth = DateTime(displayedMonth.year, displayedMonth.month + 1);
    notifyListeners();
  }

  Future<void> selectMatutinaDate(DateTime dt) async {
    selectedDate = DateTime(dt.year, dt.month, dt.day);
    final entry = selectedMatutina;
    if (entry == null) {
      checkingMorningAudio = false;
      checkingEveningAudio = false;
      morningAudioAvailable = false;
      eveningAudioAvailable = false;
      notifyListeners();
      return;
    }

    checkingMorningAudio = true;
    checkingEveningAudio = true;
    morningAudioAvailable = null;
    eveningAudioAvailable = null;
    notifyListeners();

    final dateKey = formatDateKey(selectedDate);
    final matUrl = LeccionConstants.matutinaAudioUrl(dateKey, isMorning: true);
    final vesUrl = LeccionConstants.matutinaAudioUrl(dateKey, isMorning: false);

    final results = await Future.wait([
      audioHandler.checkAudioExists(matUrl),
      audioHandler.checkAudioExists(vesUrl),
    ]);

    if (formatDateKey(selectedDate) != dateKey) return;
    checkingMorningAudio = false;
    checkingEveningAudio = false;
    morningAudioAvailable = results[0];
    eveningAudioAvailable = results[1];
    notifyListeners();
  }

  Future<void> playMatutinaAudio({required bool isMorning}) async {
    final dateKey = formatDateKey(selectedDate);
    final url =
        LeccionConstants.matutinaAudioUrl(dateKey, isMorning: isMorning);
    isPlayerVisible = true;
    isPlayerMorning = isMorning;
    playerTitle = isMorning ? 'Meditación Matutina' : 'Meditación Vespertina';
    playerDateLabel = formatDisplayDate(selectedDate);
    audioPosition = Duration.zero;
    audioDuration = Duration.zero;
    notifyListeners();

    try {
      await audioHandler.playUrl(
        url: url,
        title: playerTitle,
        subtitle: playerDateLabel,
      );
    } catch (_) {
      showToast(
        'No se pudo reproducir el audio de ${isMorning ? 'Matutina' : 'Vespertina'}',
        type: ToastType.error,
      );
    }
  }

  Future<void> toggleAudioPlayPause() async {
    if (isPlaying) {
      await audioHandler.pause();
    } else {
      await audioHandler.play();
    }
  }

  Future<void> seekAudio(Duration pos) => audioHandler.seek(pos);

  Future<void> setAudioVolume(double v) async {
    playerVolume = v.clamp(0.0, 1.0);
    if (playerVolume > 0) _lastNonZeroVolume = playerVolume;
    await audioHandler.setVolume(playerVolume);
    notifyListeners();
  }

  Future<void> toggleMute() async {
    if (playerVolume > 0) {
      _lastNonZeroVolume = playerVolume;
      await setAudioVolume(0);
    } else {
      await setAudioVolume(_lastNonZeroVolume > 0 ? _lastNonZeroVolume : 0.8);
    }
  }

  Future<void> closeAudioPlayer() async {
    await audioHandler.stop();
    isPlayerVisible = false;
    isPlaying = false;
    audioPosition = Duration.zero;
    audioDuration = Duration.zero;
    notifyListeners();
  }

  Future<void> shareCurrentMatutina() async {
    final entry = selectedMatutina;
    if (entry == null) return;
    final dateKey = formatDateKey(selectedDate);
    final formattedDate = formatDisplayDate(selectedDate);
    final matOk = morningAudioAvailable ?? false;
    final vesOk = eveningAudioAvailable ?? false;

    final buf = StringBuffer()
      ..writeln('✨ LUZ PARA EL ALMA ✨\n')
      ..writeln('$formattedDate\n')
      ..writeln('✨ Consagración diaria\n')
      ..writeln('🌄 MAÑANA\n')
      ..writeln('📖 "${entry.morningVerse}\n')
      ..write('📝 "${entry.morningReflection}');

    if (matOk) {
      buf.write('\n\n🔊 ${LeccionConstants.webPlayerBase}Mat_$dateKey');
    }

    buf
      ..write('\n\n🌆 TARDE\n\n')
      ..writeln('📖 "${entry.eveningVerse}\n')
      ..write('📝 "${entry.eveningReflection}');

    if (vesOk) {
      buf.write('\n\n🔊 ${LeccionConstants.webPlayerBase}Ves_$dateKey');
    }

    buf
      ..write('\n\n📚 Año Bíblico\n\n')
      ..writeln('📖 Lectura correspondiente: ${entry.bibleYear}\n')
      ..write('✨ Dios le bendiga 🙏');

    final text = buf.toString();
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, title: 'Luz para el Alma'),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      showToast('Texto copiado al portapapeles!', type: ToastType.success);
    }
  }

  // Mobile Back button flow
  bool handleSystemBackAttempt() {
    if (splashVisible) {
      dismissSplash();
      return false;
    }
    if (activeSection != AppSection.home) {
      openHome();
      return false;
    }
    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!).inMilliseconds < 2200) {
      return true;
    }
    _lastBackPress = now;
    showToast('Presiona atrás otra vez para salir de la aplicación');
    return false;
  }

  void showToast(String message, {ToastType type = ToastType.info}) {
    activeToast = ToastNotice(message: message, type: type);
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 4000), () {
      activeToast = null;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _toastTimer?.cancel();
    _splashTimer?.cancel();
    for (final t in _statusTimers.values) {
      t.cancel();
    }
    _statusTimers.clear();
    _authSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    super.dispose();
  }
}
