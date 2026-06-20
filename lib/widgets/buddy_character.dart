import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum BuddyMood { idle, thinking, talking, happy, sad }

/// Pip the robot buddy, drawn entirely with vector shapes via CustomPaint.
///
/// Deliberately asset-free: no PNG/SVG decode cost, tiny widget tree, and
/// cheap to repaint — important on ~3GB RAM devices where image decoding
/// and large widget trees are the usual jank sources.
class BuddyCharacter extends StatefulWidget {
  final BuddyMood mood;
  final double size;

  const BuddyCharacter({super.key, required this.mood, this.size = 150});

  @override
  State<BuddyCharacter> createState() => _BuddyCharacterState();
}

class _BuddyCharacterState extends State<BuddyCharacter>
    with TickerProviderStateMixin {
  late final AnimationController _bob; // gentle idle float
  late final AnimationController _talk; // fast mouth/antenna wiggle while speaking
  late final AnimationController _bounce; // one-shot happy bounce

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _talk = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );

    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _syncWithMood();
  }

  @override
  void didUpdateWidget(BuddyCharacter old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) _syncWithMood();
  }

  void _syncWithMood() {
    if (widget.mood == BuddyMood.talking) {
      _talk.repeat(reverse: true);
    } else {
      _talk.stop();
      _talk.value = 0;
    }
    if (widget.mood == BuddyMood.happy) {
      _bounce.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    _talk.dispose();
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_bob, _talk, _bounce]),
        builder: (context, _) {
          final floatOffset = widget.mood == BuddyMood.sad
              ? 0.0
              : (Curves.easeInOut.transform(_bob.value) - 0.5) * 10;
          final bounceOffset =
              -Curves.elasticOut.transform(_bounce.value) * 14 * (1 - _bounce.value);

          return Transform.translate(
            offset: Offset(0, floatOffset + bounceOffset),
            child: CustomPaint(
              size: Size(widget.size, widget.size),
              painter: _BuddyPainter(
                mood: widget.mood,
                talkPhase: _talk.value,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BuddyPainter extends CustomPainter {
  final BuddyMood mood;
  final double talkPhase;

  _BuddyPainter({required this.mood, required this.talkPhase});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2 + h * 0.04);

    // ---- Antenna ----
    final antennaTop = Offset(w / 2, center.dy - h * 0.42);
    canvas.drawLine(
      Offset(w / 2, center.dy - h * 0.30),
      antennaTop,
      Paint()
        ..color = PebloColors.purpleDark
        ..strokeWidth = w * 0.025,
    );
    canvas.drawCircle(
      antennaTop,
      w * 0.045,
      Paint()..color = mood == BuddyMood.talking
          ? PebloColors.sunYellow
          : PebloColors.coral.withOpacity(mood == BuddyMood.sad ? 0.5 : 1),
    );

    // ---- Head (rounded square) ----
    final headRect = Rect.fromCenter(center: center, width: w * 0.78, height: h * 0.7);
    final headRRect = RRect.fromRectAndRadius(headRect, Radius.circular(w * 0.22));
    canvas.drawRRect(
      headRRect,
      Paint()..color = PebloColors.purple,
    );
    // subtle inner highlight for a glossy, friendly look
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        headRect.deflate(w * 0.04),
        Radius.circular(w * 0.18),
      ),
      Paint()..color = Colors.white.withOpacity(0.06),
    );

    // ---- Eyes ----
    final eyeY = center.dy - h * 0.06;
    final eyeDx = w * 0.16;
    final isSad = mood == BuddyMood.sad;
    final isHappy = mood == BuddyMood.happy;
    final eyeRadius = w * (isHappy ? 0.085 : 0.07);

    for (final dx in [-eyeDx, eyeDx]) {
      final eyeCenter = Offset(center.dx + dx, eyeY);
      if (isSad) {
        // droopy arc eyes for the gentle "let's try again" moment
        final path = Path()
          ..moveTo(eyeCenter.dx - eyeRadius, eyeCenter.dy + eyeRadius * 0.3)
          ..quadraticBezierTo(
            eyeCenter.dx,
            eyeCenter.dy - eyeRadius * 0.6,
            eyeCenter.dx + eyeRadius,
            eyeCenter.dy + eyeRadius * 0.3,
          );
        canvas.drawPath(
          path,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.03
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawCircle(eyeCenter, eyeRadius, Paint()..color = Colors.white);
        // happy eyes get a little upward "sparkle" curve instead of a flat pupil
        canvas.drawCircle(
          isHappy ? Offset(eyeCenter.dx, eyeCenter.dy + eyeRadius * 0.15) : eyeCenter,
          eyeRadius * (isHappy ? 0.45 : 0.5),
          Paint()..color = PebloColors.purpleDark,
        );
      }
    }

    // ---- Mouth ----
    final mouthCenter = Offset(center.dx, center.dy + h * 0.16);
    final mouthPaint = Paint()..color = PebloColors.sunYellow;
    if (isSad) {
      final path = Path()
        ..moveTo(mouthCenter.dx - w * 0.10, mouthCenter.dy + h * 0.02)
        ..quadraticBezierTo(
          mouthCenter.dx,
          mouthCenter.dy - h * 0.03,
          mouthCenter.dx + w * 0.10,
          mouthCenter.dy + h * 0.02,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withOpacity(0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.025
          ..strokeCap = StrokeCap.round,
      );
    } else if (isHappy) {
      final rect = Rect.fromCenter(
        center: mouthCenter,
        width: w * 0.26,
        height: h * 0.16,
      );
      canvas.drawArc(rect, 0, 3.1416, true, mouthPaint);
    } else if (mood == BuddyMood.talking) {
      // mouth height oscillates with talkPhase for a simple lip-sync feel
      final mouthH = h * (0.05 + 0.06 * talkPhase);
      canvas.drawOval(
        Rect.fromCenter(center: mouthCenter, width: w * 0.18, height: mouthH),
        mouthPaint,
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: mouthCenter, width: w * 0.16, height: h * 0.045),
          Radius.circular(w * 0.03),
        ),
        mouthPaint,
      );
    }

    // ---- Cheeks (only when happy — a small joyful touch) ----
    if (isHappy) {
      final cheekPaint = Paint()..color = PebloColors.coral.withOpacity(0.55);
      canvas.drawCircle(Offset(center.dx - w * 0.27, center.dy + h * 0.06), w * 0.045, cheekPaint);
      canvas.drawCircle(Offset(center.dx + w * 0.27, center.dy + h * 0.06), w * 0.045, cheekPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BuddyPainter old) =>
      old.mood != mood || old.talkPhase != talkPhase;
}
