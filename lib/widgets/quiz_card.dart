import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import '../models/quiz_model.dart';
import '../providers/story_provider.dart';
import '../theme/app_theme.dart';

/// Renders a quiz purely from [QuizModel] — the option list is produced
/// with a single `.map()` over `quiz.options`, so a backend payload with
/// 3, 4, 5+ options (or completely different text) renders correctly
/// with zero changes to this widget.
class QuizCard extends StatefulWidget {
  final QuizModel quiz;
  final QuizState state;
  final String? selectedOption;
  final Set<String> ruledOut;
  final int shakeTick;
  final ValueChanged<String> onSelect;
  final VoidCallback onReplay;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.state,
    required this.selectedOption,
    required this.ruledOut,
    required this.shakeTick,
    required this.onSelect,
    required this.onReplay,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> with SingleTickerProviderStateMixin {
  late final AnimationController _shake;
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    if (widget.state == QuizState.correct) _confetti.play();
  }

  @override
  void didUpdateWidget(QuizCard old) {
    super.didUpdateWidget(old);

    if (old.shakeTick != widget.shakeTick) {
      HapticFeedback.mediumImpact();
      _shake.forward(from: 0);
    }

    if (old.state != QuizState.correct && widget.state == QuizState.correct) {
      HapticFeedback.heavyImpact();
      _confetti.play();
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCorrect = widget.state == QuizState.correct;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: PebloColors.purpleDark.withOpacity(0.18),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: isCorrect ? _buildSuccess() : _buildQuestion(),
          ),
        ),
        // Confetti bursts upward from the top-center of the card.
        ConfettiWidget(
          confettiController: _confetti,
          blastDirection: -1.5708, // straight up
          blastDirectionality: BlastDirectionality.explosive,
          numberOfParticles: 18,
          maxBlastForce: 18,
          minBlastForce: 8,
          gravity: 0.25,
          emissionFrequency: 0.0,
          colors: const [
            PebloColors.sunYellow,
            PebloColors.teal,
            PebloColors.coral,
            PebloColors.purple,
          ],
        ),
      ],
    );
  }

  Widget _buildQuestion() {
    return AnimatedBuilder(
      key: const ValueKey('question'),
      animation: _shake,
      builder: (context, child) {
        // Decaying sine wave shake — quick, juicy, but settles fast.
        final t = _shake.value;
        final dx = t == 0 ? 0.0 : (1 - t) * 10 * _sin4(t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Text("🧠", style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.quiz.question,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: PebloColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // --- Fully data-driven option rendering ---
          ...widget.quiz.options.map((option) => _OptionTile(
                key: ValueKey(option),
                label: option,
                isRuledOut: widget.ruledOut.contains(option),
                onTap: () => widget.onSelect(option),
              )),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      key: const ValueKey('success'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text("🎉", style: TextStyle(fontSize: 40)),
        const SizedBox(height: 6),
        const Text(
          "Yay! You're a Story Star!",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: PebloColors.teal,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Pip's gear was ${widget.quiz.answer.toLowerCase()} — nicely done!",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: PebloColors.ink),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: widget.onReplay,
          icon: const Icon(Icons.replay_rounded, color: PebloColors.purple),
          label: const Text(
            "Hear another story",
            style: TextStyle(color: PebloColors.purple, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  double _sin4(double t) {
    // 4 oscillations across the shake duration — quick, juicy wiggle
    // that settles fast (decaying amplitude via the (1 - t) factor above).
    return math.sin(t * 4 * 2 * math.pi);
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final bool isRuledOut;
  final VoidCallback onTap;

  const _OptionTile({
    super.key,
    required this.label,
    required this.isRuledOut,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg = isRuledOut
        ? PebloColors.coral.withOpacity(0.12)
        : PebloColors.purple.withOpacity(0.08);
    final Color border = isRuledOut ? PebloColors.coral : PebloColors.purple.withOpacity(0.35);
    final Color textColor = isRuledOut ? PebloColors.coral : PebloColors.ink;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: isRuledOut ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    decoration: isRuledOut ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              if (isRuledOut) const Icon(Icons.close_rounded, color: PebloColors.coral, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
