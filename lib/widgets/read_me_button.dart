import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../providers/story_provider.dart';
import '../theme/app_theme.dart';

/// The prominent CTA. Squashes on press (cheap Transform.scale, no
/// shadows/blurs animating) and swaps its icon/label based on
/// [NarrationState] so the child always has clear, friendly feedback.
class ReadMeButton extends StatefulWidget {
  final NarrationState state;
  final VoidCallback onPressed;

  const ReadMeButton({super.key, required this.state, required this.onPressed});

  @override
  State<ReadMeButton> createState() => _ReadMeButtonState();
}

class _ReadMeButtonState extends State<ReadMeButton> {
  bool _pressed = false;

  bool get _busy => widget.state == NarrationState.preparing ||
      widget.state == NarrationState.speaking;

  String get _label {
    switch (widget.state) {
      case NarrationState.preparing:
        return "Getting ready...";
      case NarrationState.speaking:
        return "Pip is talking...";
      case NarrationState.completed:
        return "Read Again!";
      case NarrationState.error:
        return "Try Again";
      case NarrationState.idle:
        return "Read Me a Story";
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        if (_busy) return;
        setState(() => _pressed = true);
        HapticFeedback.selectionClick();
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: _busy ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          decoration: BoxDecoration(
            color: _busy ? PebloColors.sunYellow.withOpacity(0.75) : PebloColors.sunYellow,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: PebloColors.purpleDark.withOpacity(0.35),
                offset: const Offset(0, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_busy)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    valueColor: AlwaysStoppedAnimation(PebloColors.purpleDark),
                  ),
                )
              else
                Icon(
                  widget.state == NarrationState.error
                      ? Icons.refresh_rounded
                      : Icons.volume_up_rounded,
                  color: PebloColors.purpleDark,
                  size: 24,
                ),
              const SizedBox(width: 10),
              Text(
                _label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: PebloColors.purpleDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
