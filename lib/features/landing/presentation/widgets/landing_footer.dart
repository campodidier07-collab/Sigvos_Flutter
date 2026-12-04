import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/sigvos_logo.dart';
import '../../data/landing_content.dart';

/// Footer link entry: label + scroll target callback.
typedef FooterLink = ({String label, VoidCallback onTap});

class LandingFooter extends StatelessWidget {
  const LandingFooter({super.key, required this.contact, required this.links});

  final ContactInfo contact;
  final List<FooterLink> links;

  static const _socialIcons = <String, IconData>{
    'facebook': Icons.facebook_rounded,
    'instagram': Icons.camera_alt_outlined,
    'whatsapp': Icons.chat_rounded,
  };

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final heading = t.labelSmall?.copyWith(color: Colors.white, letterSpacing: 1.2);
    final linkStyle = t.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: .62));
    final wide = MediaQuery.sizeOf(context).width >= 760;

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SigvosLogo(size: 34),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(contact.tagline, style: linkStyle?.copyWith(color: const Color(0xFF8FB5A3))),
        ),
        if (contact.socials.isNotEmpty) ...[
          const SizedBox(height: 22),
          Row(
            children: [
              for (final e in contact.socials.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Tooltip(
                    message: e.key,
                    child: InkResponse(
                      onTap: () => _open(context, Uri.parse(e.value)),
                      radius: 24,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .06),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _socialIcons[e.key] ?? Icons.link_rounded,
                          size: 18,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );

    final explore = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('EXPLORAR', style: heading),
        const SizedBox(height: 16),
        for (final l in links)
          InkWell(
            onTap: l.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(l.label, style: linkStyle),
            ),
          ),
      ],
    );

    final contactCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('CONTACTO', style: heading),
        const SizedBox(height: 16),
        InkWell(
          onTap: () => _open(context, Uri(scheme: 'mailto', path: contact.email)),
          child: _ContactRow(icon: Icons.mail_rounded, text: contact.email, style: linkStyle),
        ),
        if (contact.phone != null) ...[
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _open(context, Uri(scheme: 'tel', path: contact.phone)),
            child: _ContactRow(icon: Icons.phone_rounded, text: contact.phone!, style: linkStyle),
          ),
        ],
        const SizedBox(height: 12),
        _ContactRow(icon: Icons.location_on_rounded, text: contact.address, style: linkStyle),
      ],
    );

    return Container(
      color: AppColors.footer,
      width: double.infinity,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: brand),
                        Expanded(child: explore),
                        Expanded(child: contactCol),
                      ],
                    )
                  else ...[
                    brand,
                    const SizedBox(height: 36),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: explore),
                        const SizedBox(width: 16),
                        Expanded(child: contactCol),
                      ],
                    ),
                  ],
                  const SizedBox(height: 36),
                  Divider(color: Colors.white.withValues(alpha: .08), height: 1),
                  const SizedBox(height: 22),
                  Center(
                    child: Text(
                      '© ${DateTime.now().year} SIGVOS. Todos los derechos reservados.',
                      textAlign: TextAlign.center,
                      style: t.bodySmall?.copyWith(color: const Color(0xFF6B8A7C)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text, this.style});

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}
