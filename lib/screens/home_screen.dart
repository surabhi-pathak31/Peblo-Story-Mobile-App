import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/buddy_character.dart';
import '../widgets/read_me_button.dart';
import '../widgets/story_card.dart';
import '../widgets/story_error_banner.dart';
import '../widgets/quiz_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  BuddyMood _moodFor(StoryProvider p) {
    if (p.quizState == QuizState.correct) return BuddyMood.happy;
    if (p.narrationState == NarrationState.speaking) return BuddyMood.talking;
    if (p.narrationState == NarrationState.error) return BuddyMood.sad;
    if (p.quizState == QuizState.active) return BuddyMood.thinking;
    return BuddyMood.idle;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [PebloColors.skyTop, PebloColors.skyBottom],
          ),
        ),
        child: SafeArea(
          child: Consumer<StoryProvider>(
            builder: (context, story, _) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _Header(),
                    const SizedBox(height: 8),
                    BuddyCharacter(mood: _moodFor(story), size: 140),
                    const SizedBox(height: 18),
                    StoryCard(text: story.storyText, state: story.narrationState),
                    const SizedBox(height: 18),
                    ReadMeButton(
                      state: story.narrationState,
                      onPressed: story.narrationState == NarrationState.error
                          ? story.retry
                          : story.playStory,
                    ),
                    if (story.narrationState == NarrationState.error) ...[
                      const SizedBox(height: 16),
                      StoryErrorBanner(message: story.errorMessage),
                    ],
                    // --- Quiz reveal: smooth animated entrance, only after
                    // narration completes. Purely data-driven inside. ---
                    AnimatedSize(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutCubic,
                      child: story.quizState == QuizState.hidden
                          ? const SizedBox(width: double.infinity, height: 0)
                          : Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: AnimatedSlideIn(
                                child: QuizCard(
                                  quiz: story.quiz,
                                  state: story.quizState,
                                  selectedOption: story.selectedOption,
                                  ruledOut: story.ruledOut,
                                  shakeTick: story.shakeTick,
                                  onSelect: story.selectOption,
                                  onReplay: story.resetForReplay,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("✨", style: TextStyle(fontSize: 22)),
        const SizedBox(width: 6),
        Text(
          "Story Time with Pip",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            shadows: [
              Shadow(color: PebloColors.purpleDark.withOpacity(0.4), offset: const Offset(0, 2)),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const Text("✨", style: TextStyle(fontSize: 22)),
      ],
    );
  }
}

/// Fades + slides a freshly-mounted child up into place. Built with
/// TweenAnimationBuilder (no extra controller bookkeeping needed) so the
/// quiz reveal feels alive rather than just popping in.
class AnimatedSlideIn extends StatelessWidget {
  final Widget child;
  const AnimatedSlideIn({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * 24), child: child),
        );
      },
      child: child,
    );
  }
}
