import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/smart_image.dart';
import '../../data/landing_content.dart';
import '../landing_icons.dart';

/// "Innovación agrícola — Transformamos el campo con tecnología".
class AboutView extends StatelessWidget {
  const AboutView({super.key, required this.about});

  final AboutSection about;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 860;

    final image = _ImageCard(about: about);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          about.eyebrow.toUpperCase(),
          style: t.labelSmall?.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: about.title),
            if (about.highlight.isNotEmpty)
              TextSpan(
                text: ' ${about.highlight}',
                style: const TextStyle(color: AppColors.primary),
              ),
          ]),
          style: t.headlineLarge?.copyWith(fontSize: wide ? 40 : 30),
        ),
        const SizedBox(height: 16),
        Text(about.description, style: t.bodyLarge?.copyWith(fontSize: 15.5)),
        const SizedBox(height: 24),
        for (final f in about.features) ...[
          _FeatureRow(item: f),
          const SizedBox(height: 18),
        ],
      ],
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.mintBg, Colors.white],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -30,
            left: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withValues(alpha: .15), width: 2),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 40),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: image),
                          const SizedBox(width: 56),
                          Expanded(child: text),
                        ],
                      )
                    : Column(children: [image, const SizedBox(height: 40), text]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageCard extends StatelessWidget {
  const _ImageCard({required this.about});

  final AboutSection about;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -14,
            bottom: -14,
            width: 160,
            height: 160,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.forest.withValues(alpha: .18),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SmartImage(asset: about.imageAsset, url: about.imageUrl),
              ),
            ),
          ),
          Positioned(
            left: -8,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.mintSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.eco_rounded, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Agro sostenible',
                          style: Theme.of(context).textTheme.titleSmall),
                      Text('Del campo a los datos',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.item});

  final FeatureItem item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.mintSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(landingIcon(item.icon), color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: t.titleMedium),
              const SizedBox(height: 4),
              Text(item.description, style: t.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
