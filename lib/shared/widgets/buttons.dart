import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Green pill CTA with glow, as used on the web hero/navbar ("Acceder").
class PillButton extends StatefulWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PillVariant.primary,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillVariant variant;
  final bool dense;

  @override
  State<PillButton> createState() => _PillButtonState();
}

enum PillVariant { primary, glass }

class _PillButtonState extends State<PillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.variant == PillVariant.primary;
    final textStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontSize: widget.dense ? 13 : 15,
          letterSpacing: widget.dense ? .8 : .2,
        );

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: widget.dense ? 18 : 26,
        vertical: widget.dense ? 11 : 16,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.label, style: textStyle),
          if (widget.icon != null) ...[
            const SizedBox(width: 8),
            Icon(widget.icon, size: widget.dense ? 16 : 18, color: Colors.white),
          ],
        ],
      ),
    );

    final radius = BorderRadius.circular(999);
    Widget body = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTap: widget.onPressed,
        onHighlightChanged: (v) => setState(() => _pressed = v),
        child: content,
      ),
    );

    body = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: isPrimary ? AppColors.primary : Colors.white.withValues(alpha: .1),
        border: isPrimary
            ? null
            : Border.all(color: Colors.white.withValues(alpha: .35)),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: .45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: body,
    );

    if (!isPrimary) {
      body = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: body,
        ),
      );
    }

    return AnimatedScale(
      scale: _pressed ? .96 : 1,
      duration: const Duration(milliseconds: 120),
      child: body,
    );
  }
}

/// Full-width primary action for forms, with an inline loading state.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: .28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: loading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                )
              : Row(
                  key: const ValueKey('label'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
        ),
      ),
    );
  }
}
