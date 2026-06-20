import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';

/// Lifecycle of the narration. Kept explicit (rather than booleans)
/// so the UI can render one unambiguous state at a time.
enum NarrationState { idle, preparing, speaking, completed, error }

/// Lifecycle of the quiz, independent from narration so the renderer
/// stays dumb and purely reactive to provider state.
enum QuizState { hidden, active, correct }

/// Drives the whole screen: TTS playback + the data-driven quiz.
///
/// Kept as a single ChangeNotifier (rather than scattered setState calls)
/// so widgets can use Provider's Consumer/Selector to rebuild only the
/// small parts of the tree that actually changed — important for staying
/// smooth on ~3GB RAM Android devices.
class StoryProvider extends ChangeNotifier {
  StoryProvider({this.simulatedNetworkFailure = false}) {
    _initTts();
  }

  // ---- Story content (would come from backend in production) ----
  final String storyText =
      "Once upon a time, a clever little robot named Pip lost his shiny "
      "blue gear in the Whispering Woods...";

  final QuizModel quiz = QuizModel.fromJson(const {
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue",
  });

  /// Set true only for manual testing of the failure/retry path.
  final bool simulatedNetworkFailure;

  final FlutterTts _tts = FlutterTts();
  bool _ttsReady = false;
  Timer? _watchdog;

  NarrationState _narrationState = NarrationState.idle;
  NarrationState get narrationState => _narrationState;

  QuizState _quizState = QuizState.hidden;
  QuizState get quizState => _quizState;

  String? _selectedOption;
  String? get selectedOption => _selectedOption;

  /// Options the child has already tried and gotten wrong — they stay
  /// visible but disabled, gently narrowing the choices for a child
  /// instead of letting them get stuck guessing randomly forever.
  final Set<String> _ruledOut = {};
  Set<String> get ruledOut => _ruledOut;

  /// Bumped every time a wrong answer is tapped, purely so the quiz card
  /// widget can trigger a fresh shake animation even if the same option
  /// is re-tapped.
  int _shakeTick = 0;
  int get shakeTick => _shakeTick;

  String get errorMessage =>
      "Hmm, Pip's voice is shy right now! Check your connection and let's try again.";

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage("en-US");
      await _tts.setSpeechRate(0.42); // slower, gentle pace for kids
      await _tts.setPitch(1.08); // slightly bright/friendly pitch
      await _tts.setVolume(1.0);

      _tts.setCompletionHandler(() {
        _watchdog?.cancel();
        _narrationState = NarrationState.completed;
        _quizState = QuizState.active;
        notifyListeners();
      });

      _tts.setErrorHandler((msg) {
        _watchdog?.cancel();
        _narrationState = NarrationState.error;
        notifyListeners();
      });

      _tts.setCancelHandler(() {
        _watchdog?.cancel();
      });

      _ttsReady = true;
    } catch (_) {
      // Engine failed to initialise (no TTS data installed, etc.)
      _ttsReady = false;
    }
  }

  /// Triggered by the "Read Me a Story" button.
  Future<void> playStory() async {
    // Reset quiz each time narration restarts, so retries feel clean.
    _quizState = QuizState.hidden;
    _selectedOption = null;
    _ruledOut.clear();
    _narrationState = NarrationState.preparing;
    notifyListeners();

    // Small staged delay so the "preparing" state is visible — mirrors
    // real network/audio-engine warm-up latency and avoids an abrupt jump.
    await Future.delayed(const Duration(milliseconds: 450));

    if (simulatedNetworkFailure || !_ttsReady) {
      _narrationState = NarrationState.error;
      notifyListeners();
      return;
    }

    try {
      _narrationState = NarrationState.speaking;
      notifyListeners();

      // Safety net: if the platform completion callback never fires
      // (seen on some OEM Android skins), don't let the UI hang forever —
      // fall back to revealing the quiz after a generous timeout.
      _watchdog = Timer(const Duration(seconds: 20), () {
        if (_narrationState == NarrationState.speaking) {
          _narrationState = NarrationState.completed;
          _quizState = QuizState.active;
          notifyListeners();
        }
      });

      final result = await _tts.speak(storyText);
      if (result != 1) {
        // flutter_tts returns 1 on success handing off to the engine.
        _watchdog?.cancel();
        _narrationState = NarrationState.error;
        notifyListeners();
      }
    } catch (_) {
      _watchdog?.cancel();
      _narrationState = NarrationState.error;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    await _tts.stop();
    await playStory();
  }

  /// Called when a child taps an answer option.
  void selectOption(String option) {
    if (_quizState != QuizState.active) return;
    if (_ruledOut.contains(option)) return; // already tried, ignore

    _selectedOption = option;

    if (quiz.isCorrect(option)) {
      _quizState = QuizState.correct;
    } else {
      _ruledOut.add(option);
      _shakeTick++;
    }
    notifyListeners();
  }

  /// Lets the child play through the same story again from a clean state.
  void resetForReplay() {
    _narrationState = NarrationState.idle;
    _quizState = QuizState.hidden;
    _selectedOption = null;
    _ruledOut.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _tts.stop();
    super.dispose();
  }
}
