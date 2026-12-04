import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/state/auth_controller.dart';
import '../data/landing_content.dart';
import '../state/landing_controller.dart';
import 'widgets/about_section.dart';
import 'widgets/benefits_section.dart';
import 'widgets/hero_carousel.dart';
import 'widgets/landing_footer.dart';
import 'widgets/landing_nav_bar.dart';
import 'widgets/roles_section.dart';

/// Public home page.
///
/// It reflects in real time the actions and configurations made by the
/// administrator (announcements, hero headlines, sections) and allows
/// quick administrative actions when an admin is authenticated.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key, this.autoplay = true});

  final bool autoplay;

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

enum _Section { inicio, plataforma, roles, beneficios }

class _LandingScreenState extends State<LandingScreen> {
  final _scroll = ScrollController();
  final _solidNav = ValueNotifier<bool>(false);
  final _keys = {for (final s in _Section.values) s: GlobalKey()};

  bool _announcementDismissed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LandingController>().load();
    });
  }

  void _onScroll() {
    final threshold = MediaQuery.sizeOf(context).height * .55;
    _solidNav.value = _scroll.offset > threshold;
  }

  void _scrollTo(_Section section) {
    if (section == _Section.inicio) {
      _scroll.animateTo(0, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
      return;
    }
    final ctx = _keys[section]!.currentContext;
    final box = ctx?.findRenderObject() as RenderBox?;
    if (box == null || !_scroll.hasClients) return;
    final navHeight = LandingNavBar.height + MediaQuery.paddingOf(context).top;
    final target = (_scroll.offset + box.localToGlobal(Offset.zero).dy - navHeight)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
  }

  void _goLogin() => Navigator.pushNamed(context, AppRoutes.login);
  void _goRegister() => Navigator.pushNamed(context, AppRoutes.register);
  void _goAdmin() => Navigator.pushNamed(context, AppRoutes.admin);

  void _openQuickAdminEdit() {
    final controller = context.read<LandingController>();
    final content = controller.content;
    final textCtrl = TextEditingController(text: content.announcement?.message ?? '');
    var level = content.announcement?.level ?? AnnouncementLevel.info;
    var active = content.announcement != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.admin_panel_settings_rounded, color: AppColors.primaryDark),
                              SizedBox(width: 8),
                              Text('Acción Rápida de Administrador', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.pop(sheetCtx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Mostrar aviso en la interfaz'),
                          Switch(
                            value: active,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => setSheetState(() => active = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<AnnouncementLevel>(
                        segments: const [
                          ButtonSegment(value: AnnouncementLevel.info, label: Text('Info')),
                          ButtonSegment(value: AnnouncementLevel.warning, label: Text('Alerta')),
                          ButtonSegment(value: AnnouncementLevel.success, label: Text('Éxito')),
                        ],
                        selected: {level},
                        onSelectionChanged: (s) => setSheetState(() => level = s.first),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: textCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Mensaje del aviso que se refleja en la página de inicio...',
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          controller.setAnnouncement(
                            message: textCtrl.text.trim(),
                            level: level,
                            active: active,
                          );
                          Navigator.pop(sheetCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Aviso actualizado y reflejado inmediatamente.'),
                              backgroundColor: AppColors.forest,
                            ),
                          );
                        },
                        child: const Text('Aplicar y Reflejar en Inicio'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    _solidNav.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final landingState = context.watch<LandingController>();
    final auth = context.watch<AuthController>();
    final content = landingState.content;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _buildPage(content, auth.user != null, auth.user?.isAdmin ?? false),
        floatingActionButton: (auth.user != null)
            ? FloatingActionButton.extended(
                backgroundColor: AppColors.forest,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.tune_rounded, color: AppColors.mint),
                label: const Text('Acciones Admin'),
                onPressed: _openQuickAdminEdit,
              )
            : null,
      ),
    );
  }

  Widget _buildPage(LandingContent content, bool isAuthenticated, bool isAdmin) {
    final media = MediaQuery.of(context);
    final navInset = LandingNavBar.height;
    final heroHeight = (media.size.height).clamp(560.0, 900.0);

    final navItems = <NavItem>[
      (label: 'Inicio', onTap: () => _scrollTo(_Section.inicio)),
      (label: 'Desarrollador', onTap: () => _scrollTo(_Section.plataforma)),
      (label: 'Roles', onTap: () => _scrollTo(_Section.roles)),
      (label: 'Beneficios', onTap: () => _scrollTo(_Section.beneficios)),
    ];
    final announcement = _announcementDismissed ? null : content.announcement;

    return Stack(
      key: const ValueKey('landing-page'),
      children: [
        RefreshIndicator(
          color: AppColors.primary,
          edgeOffset: navInset + media.padding.top,
          onRefresh: () => context.read<LandingController>().load(forceRefresh: true),
          child: SingleChildScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                HeroCarousel(
                  key: _keys[_Section.inicio],
                  hero: content.hero,
                  height: heroHeight,
                  topInset: navInset,
                  autoplay: widget.autoplay,
                  onPrimary: isAuthenticated ? _goAdmin : _goRegister,
                  onSecondary: () => _scrollTo(_Section.plataforma),
                ),
                KeyedSubtree(
                  key: _keys[_Section.plataforma],
                  child: AboutView(about: content.about),
                ),
                KeyedSubtree(
                  key: _keys[_Section.roles],
                  child: RolesView(section: content.roles),
                ),
                KeyedSubtree(
                  key: _keys[_Section.beneficios],
                  child: BenefitsView(
                    section: content.benefits,
                    onCta: isAuthenticated ? _goAdmin : _goRegister,
                  ),
                ),
                LandingFooter(
                  contact: content.contact,
                  links: [
                    (label: 'Inicio', onTap: () => _scrollTo(_Section.inicio)),
                    (label: 'Plataforma', onTap: () => _scrollTo(_Section.plataforma)),
                    (label: 'Roles', onTap: () => _scrollTo(_Section.roles)),
                    (label: 'Beneficios', onTap: () => _scrollTo(_Section.beneficios)),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Column(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: _solidNav,
                builder: (context, solid, _) => LandingNavBar(
                  solid: solid,
                  items: navItems,
                  onAccess: isAuthenticated ? _goAdmin : _goLogin,
                ),
              ),
              if (announcement != null)
                _AnnouncementBanner(
                  announcement: announcement,
                  onClose: () => setState(() => _announcementDismissed = true),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Notice published by the administrator (e.g. maintenance, new season).
class _AnnouncementBanner extends StatelessWidget {
  const _AnnouncementBanner({required this.announcement, required this.onClose});

  final Announcement announcement;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (announcement.level) {
      AnnouncementLevel.success => (AppColors.mintSoft, AppColors.primaryDark, Icons.check_circle_rounded),
      AnnouncementLevel.warning => (const Color(0xFFFFF7E6), const Color(0xFF9A5B00), Icons.warning_amber_rounded),
      AnnouncementLevel.info => (Colors.white, AppColors.forest, Icons.campaign_rounded),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        color: bg,
        elevation: 6,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          child: Row(
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  announcement.message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg, fontWeight: FontWeight.w500),
                ),
              ),
              IconButton(
                tooltip: 'Cerrar aviso',
                visualDensity: VisualDensity.compact,
                onPressed: onClose,
                icon: Icon(Icons.close_rounded, color: fg, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
