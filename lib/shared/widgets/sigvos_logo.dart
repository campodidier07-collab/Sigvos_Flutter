import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// SIGVOS brand mark: rounded tile with a sprout + two-tone wordmark.
class SigvosLogo extends StatelessWidget {
  const SigvosLogo({
    super.key,
    this.size = 40,
    this.onDark = true,
    this.showWordmark = true,
    this.glass = false,
  });

  final double size;

  /// Wordmark color: white on dark backgrounds, ink on light ones.
  final bool onDark;
  final bool showWordmark;

  /// Translucent tile (used over photos in the auth header).
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: glass ? Colors.white.withValues(alpha: .16) : Colors.white,
        borderRadius: BorderRadius.circular(size * .28),
        border: glass ? Border.all(color: Colors.white.withValues(alpha: .25)) : null,
        boxShadow: glass
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * .22),
        child: Image.asset(
          'assets/images/sigvos_icon.png',
          width: size * .78,
          height: size * .78,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Container(
            width: size * .6,
            height: size * .6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(Icons.eco_rounded, color: Colors.white, size: size * .36),
          ),
        ),
      ),
    );

    if (!showWordmark) return tile;

    final style = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: size * .55,
          fontWeight: FontWeight.w800,
          letterSpacing: -.5,
          color: onDark ? Colors.white : AppColors.ink,
        );

    return Semantics(
      label: 'SIGVOS',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tile,
          SizedBox(width: size * .25),
          ExcludeSemantics(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: 'SIG', style: style),
                TextSpan(text: 'VOS', style: style?.copyWith(color: AppColors.mint)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
