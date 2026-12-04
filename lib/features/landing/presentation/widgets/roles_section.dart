import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/landing_content.dart';
import '../landing_icons.dart';

/// "Roles Especializados" — white cards with decorative corner.
class RolesView extends StatelessWidget {
  const RolesView({super.key, required this.section});

  final CardsSection section;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 64),
          child: Column(
            children: [
              Text(
                section.title,
                textAlign: TextAlign.center,
                style: t.headlineLarge?.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: Text(
                  section.subtitle,
                  textAlign: TextAlign.center,
                  style: t.bodyLarge,
                ),
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, c) {
                  final columns = c.maxWidth >= 700 ? 2 : 1;
                  const gap = 20.0;
                  final itemWidth = (c.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (var i = 0; i < section.items.length; i++)
                        SizedBox(
                          width: itemWidth,
                          child: _RoleCard(item: section.items[i], accentIndex: i),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.item, required this.accentIndex});

  final FeatureItem item;
  final int accentIndex;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final accent = accentIndex.isEven ? AppColors.primary : const Color(0xFF55B98A);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: .06),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: AppColors.mintBg,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: .35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(landingIcon(item.icon), color: Colors.white, size: 26),
                ),
                const SizedBox(height: 24),
                Text(item.title, style: t.titleLarge),
                const SizedBox(height: 12),
                Text(item.description, style: t.bodyMedium?.copyWith(fontSize: 14.5)),
                if (item.bullets.isNotEmpty) const SizedBox(height: 18),
                for (final b in item.bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            b,
                            style: t.bodyMedium?.copyWith(color: AppColors.ink.withValues(alpha: .8)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
