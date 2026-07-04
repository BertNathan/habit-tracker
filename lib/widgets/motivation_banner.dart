import 'package:flutter/material.dart';

class MotivationBanner extends StatelessWidget {
  final double progressPercent;
  final int totalCount;

  const MotivationBanner({
    super.key,
    required this.progressPercent,
    required this.totalCount,
  });

  String? _getMotivationText() {
    if (totalCount == 0) return null;
    if (progressPercent < 0.3) {
      return 'Ayo semangat, mulai dari satu habit dulu!';
    } else if (progressPercent <= 0.7) {
      return 'Tinggal sedikit lagi, kamu pasti bisa!';
    } else if (progressPercent < 1.0) {
      return 'Hampir sempurna, terus tingkatkan!';
    } else {
      return 'Hebat, semua habit hari ini selesai!';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (totalCount == 0) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final motivationText = _getMotivationText();
    final hasBadge = progressPercent >= 0.7;
    final isPerfect = progressPercent == 1.0;
    final badgeLabel = isPerfect ? '🎉 Perfect Day!' : '🏅 Good Job!';
    
    // Choose colors for the badge
    final gradient = isPerfect
        ? const LinearGradient(
            colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)], // Beautiful amber gradient
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : LinearGradient(
            colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final shadowColor = isPerfect 
        ? const Color(0xFFF59E0B).withAlpha(80)
        : theme.colorScheme.primary.withAlpha(80);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Badge Achievement with AnimatedOpacity and AnimatedSize for premium transitions
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: AnimatedOpacity(
            opacity: hasBadge ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: hasBadge
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: shadowColor,
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Text(
                        badgeLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 14,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ),
        
        // Motivation Text
        if (motivationText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            alignment: Alignment.center,
            child: Text(
              motivationText,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
                letterSpacing: 0.2,
              ),
            ),
          ),
      ],
    );
  }
}
