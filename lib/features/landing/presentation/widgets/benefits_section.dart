import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/patterns.dart';
import '../../data/landing_content.dart';
import '../landing_icons.dart';

/// Dark "Beneficios" band with "+" pattern and a closing CTA.
class BenefitsView extends StatelessWidget {
  const BenefitsView({super.key, required this.section, required this.onCta});

  final CardsSection section;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.forest, AppColors.forestDeep],
        ),
      ),
      child: CustomPaint(
        painter: PlusPatternPainter(color: Colors.white.withValues(alpha: .07)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 64),
              child: Column(
                children: [
                  if (section.eyebrow != null) ...[
                    Text(
                      section.eyebrow!.toUpperCase(),
                      style: t.labelSmall?.copyWith(color: AppColors.mint),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    section.title,
                    textAlign: TextAlign.center,
                    style: t.headlineLarge?.copyWith(color: Colors.white, fontSize: 32),
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: Text(
                      section.subtitle,
                      textAlign: TextAlign.center,
                      style: t.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: .7)),
                    ),
                  ),
                  const SizedBox(height: 36),
                  LayoutBuilder(
                    builder: (context, c) {
                      final columns = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 520 ? 2 : 1);
                      const gap = 16.0;
                      final w = (c.maxWidth - gap * (columns - 1)) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final item in section.items)
                            SizedBox(width: w, child: _BenefitCard(item: item)),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  _CtaCard(onCta: onCta),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({required this.item});

  final FeatureItem item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.forestCard.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(landingIcon(item.icon), color: AppColors.mint, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: t.titleMedium?.copyWith(color: Colors.white)),
                const SizedBox(height: 6),
                Text(
                  item.description,
                  style: t.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: .62)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CtaCard extends StatelessWidget {
  const _CtaCard({required this.onCta});

  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: .3),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '¿Listo para transformar tu finca?',
            textAlign: TextAlign.center,
            style: t.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea tu cuenta de productor y empieza a gestionar tus cultivos hoy.',
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: .85)),
          ),
          const SizedBox(height: 20),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onCta,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Crear mi cuenta',
                      style: t.labelLarge?.copyWith(color: AppColors.primaryDark),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.primaryDark),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
