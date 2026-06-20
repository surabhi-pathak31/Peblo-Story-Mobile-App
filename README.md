# Peblo Story Buddy 🐾✨

A single-screen, kid-friendly Flutter app: Pip the robot narrates a story
snippet via on-device TTS, then reveals a fully **data-driven** quiz when
he's done talking. Built and tuned for mid-range Android phones (~3GB RAM).

---

## Quick setup (Android)

This folder contains `lib/` and `pubspec.yaml` only — no scaffolded
`android/`/`ios/` platform folders (those are auto-generated and not
useful to hand-review). To run it:

```bash
# 1. Create a fresh Flutter project shell
flutter create peblo_story_buddy
cd peblo_story_buddy

# 2. Replace the generated lib/ and pubspec.yaml with the ones from this submission
rm -rf lib
cp -r /path/to/this/submission/lib .
cp /path/to/this/submission/pubspec.yaml .

# 3. Get packages and run
flutter pub get
flutter run   # plug in an Android device/emulator, or pass -d <device-id>
```

Minimum SDK: works on Flutter 3.16+ / Dart 3.0+. No API keys or
backend required — everything runs fully offline using the device's
native TTS engine.

---

## What's where

```
lib/
├── main.dart                     # App entry, theme, Provider wiring
├── theme/app_theme.dart          # Peblo brand colors + rounded "Baloo 2" font
├── models/quiz_model.dart        # Parses the backend-style quiz JSON
├── providers/story_provider.dart # State machine: narration + quiz lifecycle
├── widgets/
│   ├── buddy_character.dart      # Pip — drawn with CustomPaint, no image assets
│   ├── read_me_button.dart       # CTA button, state-aware label/icon
│   ├── story_card.dart           # Story text + "now reading" indicator
│   ├── story_error_banner.dart   # Friendly failure message
│   └── quiz_card.dart            # Data-driven quiz renderer + shake + confetti
└── screens/home_screen.dart      # Composes everything into one screen
```

---

## How each requirement was handled

### 1. Kid-friendly UI
- Pip is drawn entirely with `CustomPaint` (no PNGs/SVGs to decode) —
  cheap to render and instantly themeable (purple body, sunshine antenna,
  expressions that change with mood).
- Rounded "Baloo 2" font, big tappable targets, no tiny text, no modal
  dialogs that interrupt the flow.
- Layout follows the wireframe structure: buddy → story card → big CTA
  button → quiz reveal beneath it.

### 2. Audio & TTS integration
- Uses `flutter_tts` (native Android `TextToSpeech` / iOS
  `AVSpeechSynthesizer` under the hood) — no network dependency, so it
  works offline, which matters for the target audience.
- **States are explicit and modeled as an enum** (`NarrationState`:
  `idle → preparing → speaking → completed`/`error`), not booleans, so
  the UI always renders one unambiguous state.
- **Loading state**: tapping the button immediately shows "Getting
  ready..." with a spinner before speech starts (`preparing`).
- **Failure handling**: if the TTS engine fails to initialize, returns a
  non-success result, or fires its native error callback, the app shows
  a friendly banner ("Pip's voice is shy right now!") with a **Try Again**
  button — it never hangs or crashes. A 20-second watchdog timer also
  guards against the rare case where a device's completion callback never
  fires, so the quiz still gets revealed instead of stalling forever.
- To manually test the failure path: pass `simulatedNetworkFailure: true`
  to `StoryProvider()` in `main.dart`.

### 3. Interactive quiz engine — data-driven
- `QuizModel.fromJson` parses the exact JSON shape given in the brief.
  **The widget never hardcodes option count or text** — `QuizCard`
  renders `quiz.options.map(...)`, so swapping in a 3-option or
  5-option question from a real backend response requires zero UI code
  changes.
- **Wrong answer**: the card does a quick decaying shake
  (`AnimationController` driving a sine-wave `Transform.translate`) plus
  `HapticFeedback.mediumImpact()`. The tapped option turns red/strikethrough
  and is disabled going forward so a child isn't stuck blindly re-tapping
  the same wrong choice — they still get to try the remaining options.
- **Correct answer**: `HapticFeedback.heavyImpact()` fires, a `confetti`
  burst plays from the card, and the card swaps (via `AnimatedSwitcher`)
  into a "Story Star" success state with Pip's happy face and a replay
  button.
- The quiz only appears once narration's `completed` state fires,
  revealed with a smooth fade + slide (`AnimatedSize` + a small
  `TweenAnimationBuilder`), never an abrupt pop-in.

---

## Performance notes (built for ~3GB RAM devices)

- **No image assets** — Pip and all icons are vector shapes / Material
  icons, avoiding bitmap decode cost entirely.
- **`Provider` + `Consumer`** scopes rebuilds to the subtree that
  actually changed, instead of rebuilding the whole screen on every
  state tick.
- **`RepaintBoundary`** wraps the two continuously-animating widgets
  (Pip, the sound-bar indicator) so their repaints don't bleed into
  sibling widgets.
- Animations use cheap primitives (`Transform.translate`, `Transform.scale`,
  `AnimatedContainer`/`AnimatedSize`) rather than expensive filters
  (blur, opacity stacks, large shadow blurs) to stay near 60fps on
  modest GPUs.
- Confetti uses the `confetti` package's lightweight `CustomPainter`
  particle system rather than a Lottie/video asset.

---

## Bonus ideas (not implemented, noted for follow-up)
- Swap `flutter_tts` for a real cloud voice (e.g. ElevenLabs) behind the
  same `NarrationState` machine — the provider already isolates all
  playback logic, so only `_initTts`/`playStory` would need to change to
  call an HTTP endpoint and play the returned audio via `audioplayers`.
- Word-by-word highlight sync during narration (would need per-word
  timing data from a cloud TTS API, which on-device TTS doesn't expose).
