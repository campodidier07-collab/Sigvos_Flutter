import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/sigvos_logo.dart';

typedef NavItem = ({String label, VoidCallback onTap});

/// Top bar overlaid on the hero: transparent at the top, forest-green
/// with blur once the user scrolls (same behaviour as the web navbar).
class LandingNavBar extends StatelessWidget {
  const LandingNavBar({
    super.key,
    required this.solid,
    required this.items,
    required this.onAccess,
  });

  static const double height = 68;

  final bool solid;
  final List<NavItem> items;
  final VoidCallback onAccess;

  void _openMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.forest,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final t = Theme.of(sheetContext).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in items)
                  ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    title: Text(
                      item.label.toUpperCase(),
                      style: t.labelLarge?.copyWith(color: Colors.white, letterSpacing: 1),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.mint),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      item.onTap();
                    },
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      onAccess();
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('ACCEDER'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final wide = MediaQuery.sizeOf(context).width >= 860;
    final t = Theme.of(context).textTheme;

    final bar = AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(top: topPadding),
      decoration: BoxDecoration(
        color: solid ? AppColors.forest.withValues(alpha: .94) : Colors.transparent,
        boxShadow: solid
            ? [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 16)]
            : null,
      ),
      child: SizedBox(
        height: height,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const SigvosLogo(size: 38),
                  const Spacer(),
                  if (wide)
                    for (final item in items)
                      TextButton(
                        onPressed: item.onTap,
                        style: TextButton.styleFrom(foregroundColor: Colors.white),
                        child: Text(
                          item.label.toUpperCase(),
                          style: t.labelMedium?.copyWith(color: Colors.white, letterSpacing: .6),
                        ),
                      ),
                  const SizedBox(width: 8),
                  PillButton(
                    label: 'ACCEDER',
                    icon: Icons.arrow_forward_rounded,
                    dense: true,
                    onPressed: onAccess,
                  ),
                  if (!wide)
                    IconButton(
                      tooltip: 'Menú',
                      onPressed: () => _openMenu(context),
                      icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (!solid) return bar;
    return ClipRect(
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), child: bar),
    );
  }
}
