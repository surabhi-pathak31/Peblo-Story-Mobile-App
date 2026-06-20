import 'package:flutter/material.dart';
import '../providers/story_provider.dart';
import '../theme/app_theme.dart';

/// Displays the narrative text. While Pip is speaking, the card border
/// gently pulses gold so a child can visually track "this is what's
/// being read" without needing word-by-word highlighting (kept simple
/// and cheap on purpose for low-end devices).
class StoryCard extends StatelessWidget {
  final String text;
  final NarrationState state;

  const StoryCard({super.key, required this.text, required this.state});

  @override
  Widget build(BuildContext context) {
    final isSpeaking = state == NarrationState.speaking;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PebloColors.cream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSpeaking ? PebloColors.sunYellow : Colors.transparent,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: PebloColors.purpleDark.withOpacity(0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isSpeaking) ...[
            const _SoundBars(),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 17,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: PebloColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three tiny animated bars — a cheap "now playing" indicator.
class _SoundBars extends StatefulWidget {
  const _SoundBars();

  @override
  State<_SoundBars> createState() => _SoundBarsState();
}

class _SoundBarsState extends State<_SoundBars> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return SizedBox(
            width: 18,
            height: 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(3, (i) {
                final phase = (_c.value + i * 0.33) % 1.0;
                final height = 6 + 14 * (0.5 + 0.5 * (phase < 0.5 ? phase * 2 : 2 - phase * 2));
                return Container(
                  width: 4,
                  height: height,
                  decoration: BoxDecoration(
                    color: PebloColors.purple,
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
