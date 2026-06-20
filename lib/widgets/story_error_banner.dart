import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Shown instead of crashing/hanging when narration fails. Kid-friendly
/// tone, never says "Error" — frames it as Pip needing a little help.
class StoryErrorBanner extends StatelessWidget {
  final String message;

  const StoryErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PebloColors.coral.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PebloColors.coral, width: 2),
      ),
      child: Row(
        children: [
          const Text("😅", style: TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: PebloColors.purpleDark,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
