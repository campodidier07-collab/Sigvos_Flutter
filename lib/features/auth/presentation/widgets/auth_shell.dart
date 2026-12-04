import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/patterns.dart';
import '../../../../shared/widgets/sigvos_logo.dart';

typedef AuthHighlight = ({IconData icon, String title, String subtitle});

/// Shared layout of the login/register pages.
///
/// * Phones: photo header with the brand pitch + overlapping white form card.
/// * Tablets/web (≥ 900 px): the two-pane card used by the Laravel web app.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.headline,
    required this.highlight,
    required this.description,
    required this.highlights,
    required this.child,
  });

  final String headline;
  final String highlight;
  final String description;
  final List<AuthHighlight> highlights;

  /// Form content (title, fields, actions).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.mintBg,
        body: CustomPaint(
          painter: DotPatternPainter(color: AppColors.primary.withValues(alpha: .12)),
          child: LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 900 ? _wide(context) : _narrow(context),
          ),
        ),
      ),
    );
  }

  Widget _narrow(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            child: _BrandPanel(
              padding: EdgeInsets.fromLTRB(24, top + 16, 24, 72),
              headline: headline,
              highlight: highlight,
              description: description,
              highlights: highlights,
              compact: true,
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _FormCard(child: child),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wide(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.forest.withValues(alpha: .12),
                  blurRadius: 50,
                  offset: const Offset(0, 24),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _BrandPanel(
                      padding: const EdgeInsets.all(40),
                      headline: headline,
                      highlight: highlight,
                      description: description,
                      highlights: highlights,
                    ),
                  ),
                  Expanded(child: _FormCard(flat: true, child: child)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({
    required this.padding,
    required this.headline,
    required this.highlight,
    required this.description,
    required this.highlights,
    this.compact = false,
  });

  final EdgeInsets padding;
  final String headline;
  final String highlight;
  final String description;
  final List<AuthHighlight> highlights;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final canPop = Navigator.of(context).canPop();

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/images/auth_field.jpg', fit: BoxFit.cover),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xD9133524), Color(0xB31B4A30), Color(0xF00E2619)],
              ),
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SigvosLogo(size: 38, glass: true),
                  const Spacer(),
                  if (compact && canPop)
                    _GlassIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Volver al inicio',
                      onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    ),
                ],
              ),
              SizedBox(height: compact ? 28 : 40),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: '$headline '),
                  TextSpan(text: highlight, style: const TextStyle(color: AppColors.mint)),
                ]),
                style: t.headlineLarge?.copyWith(color: Colors.white, fontSize: compact ? 28 : 34),
              ),
              const SizedBox(height: 14),
              Text(
                description,
                style: t.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: .85), fontSize: 15),
              ),
              SizedBox(height: compact ? 22 : 36),
              Row(
                children: [
                  for (var i = 0; i < highlights.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _GlassStat(item: highlights[i])),
                  ],
                ],
              ),
              if (!compact) ...[
                const Spacer(),
                const SizedBox(height: 32),
                const _SecureNote(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassStat extends StatelessWidget {
  const _GlassStat({required this.item});

  final AuthHighlight item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: .22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(item.icon, color: AppColors.mint, size: 22),
              const SizedBox(height: 10),
              Text(item.title, style: t.titleSmall?.copyWith(color: Colors.white)),
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(color: Colors.white.withValues(alpha: .7), height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecureNote extends StatelessWidget {
  const _SecureNote({this.onLight = false});

  final bool onLight;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: onLight ? AppColors.mintBg : Colors.black.withValues(alpha: .22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: onLight ? AppColors.mintSoft : Colors.white.withValues(alpha: .1),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_rounded, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Conexión segura y cifrada. Tus datos agrícolas están protegidos.',
              style: t.bodySmall?.copyWith(
                color: onLight ? AppColors.body : Colors.white.withValues(alpha: .85),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.child, this.flat = false});

  final Widget child;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: flat ? null : BorderRadius.circular(24),
        boxShadow: flat
            ? null
            : [
                BoxShadow(
                  color: AppColors.forest.withValues(alpha: .1),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(color: AppColors.mintBg, shape: BoxShape.circle),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: flat ? 44 : 22, vertical: flat ? 44 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                child,
                if (!flat) ...[
                  const SizedBox(height: 20),
                  const _SecureNote(onLight: true),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: .14),
        shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: .25))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

/// Title block at the top of a form card.
class AuthFormHeader extends StatelessWidget {
  const AuthFormHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: t.headlineMedium),
        const SizedBox(height: 6),
        Text(subtitle, style: t.bodyMedium),
        const SizedBox(height: 28),
      ],
    );
  }
}

/// "o" divider used between the submit button and the secondary links.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('o', style: Theme.of(context).textTheme.bodySmall),
          ),
          const Expanded(child: Divider(color: AppColors.border)),
        ],
      ),
    );
  }
}

/// "← Volver al inicio" link.
class BackHomeLink extends StatelessWidget {
  const BackHomeLink({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: TextButton(
        onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
        style: TextButton.styleFrom(foregroundColor: AppColors.body),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(color: AppColors.inputFill, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.body),
            ),
            const SizedBox(width: 10),
            Text('Volver al inicio', style: t.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Inline red alert for non-field errors (network, throttling, 5xx).
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withValues(alpha: .25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
