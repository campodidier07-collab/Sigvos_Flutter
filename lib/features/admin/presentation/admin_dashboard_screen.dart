import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/sigvos_logo.dart';
import '../../auth/state/auth_controller.dart';
import '../../dashboard/state/dashboard_controller.dart';
import '../../landing/data/landing_content.dart';
import '../../landing/state/landing_controller.dart';
import '../../lotes/state/lote_controller.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _announcementText = TextEditingController();
  final _heroTitle = TextEditingController();
  final _heroHighlight = TextEditingController();
  final _heroSubtitle = TextEditingController();

  AnnouncementLevel _announcementLevel = AnnouncementLevel.info;
  bool _announcementActive = true;
  bool _savingAnnouncement = false;
  bool _savingHero = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initValues();
      context.read<DashboardController>().loadDashboard();
      context.read<LoteController>().fetchLotes();
    });
  }

  void _initValues() {
    final landing = context.read<LandingController>().content;
    if (landing.announcement != null) {
      _announcementText.text = landing.announcement!.message;
      _announcementLevel = landing.announcement!.level;
      _announcementActive = true;
    } else {
      _announcementText.text = 'Temporada de siembra 2026 activa. Revisa la asignación de insumos.';
      _announcementActive = false;
    }

    if (landing.hero.slides.isNotEmpty) {
      final s = landing.hero.slides.first;
      _heroTitle.text = s.title;
      _heroHighlight.text = s.highlight;
      _heroSubtitle.text = s.subtitle;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _announcementText.dispose();
    _heroTitle.dispose();
    _heroHighlight.dispose();
    _heroSubtitle.dispose();
    super.dispose();
  }

  Future<void> _saveAnnouncement() async {
    setState(() => _savingAnnouncement = true);
    await context.read<LandingController>().setAnnouncement(
          message: _announcementText.text.trim(),
          level: _announcementLevel,
          active: _announcementActive,
        );
    if (!mounted) return;
    setState(() => _savingAnnouncement = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle_rounded, color: AppColors.mint),
            SizedBox(width: 8),
            Text('Aviso actualizado y reflejado en la página de inicio.'),
          ],
        ),
        backgroundColor: AppColors.forest,
      ),
    );
  }

  Future<void> _saveHero() async {
    setState(() => _savingHero = true);
    await context.read<LandingController>().updateHeroHeadline(
          title: _heroTitle.text.trim(),
          highlight: _heroHighlight.text.trim(),
          subtitle: _heroSubtitle.text.trim(),
        );
    if (!mounted) return;
    setState(() => _savingHero = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle_rounded, color: AppColors.mint),
            SizedBox(width: 8),
            Text('Portada principal actualizada con éxito.'),
          ],
        ),
        backgroundColor: AppColors.forest,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final auth = context.watch<AuthController>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const SigvosLogo(size: 30),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.mint),
            icon: const Icon(Icons.remove_red_eye_rounded, size: 18),
            label: const Text('Ver Inicio'),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.landing);
            },
          ),
          IconButton(
            tooltip: 'Cerrar Sesión',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.landing,
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Greeting & Role Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .04),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.mintSoft,
                        child: Text(
                          user?.initials ?? 'AD',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  user?.name ?? 'Administrador General',
                                  style: t.titleLarge,
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.mintSoft,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    'ADMIN',
                                    style: t.labelSmall?.copyWith(color: AppColors.primaryDark),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.email ?? 'admin@sigvos.com',
                              style: t.bodyMedium?.copyWith(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Metrics grid
                Text('Métricas del Agronegocio', style: t.titleMedium),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, c) {
                    final dashData = context.watch<DashboardController>().data;
                    final loteCtrl = context.watch<LoteController>();
                    final totalArea = loteCtrl.lotes.fold<double>(0, (sum, l) => sum + l.areaHa);
                    final cols = c.maxWidth >= 700 ? 4 : 2;
                    final w = (c.maxWidth - (12 * (cols - 1))) / cols;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _MetricCard(
                          width: w,
                          icon: Icons.grid_view_rounded,
                          title: 'Lotes Activos',
                          value: '${dashData?.estadisticas.totalLotes ?? loteCtrl.lotes.length}',
                          color: AppColors.primary,
                        ),
                        _MetricCard(
                          width: w,
                          icon: Icons.landscape_rounded,
                          title: 'Hectáreas',
                          value: '${totalArea.toStringAsFixed(1)} Ha',
                          color: const Color(0xFF2B7A55),
                        ),
                        _MetricCard(
                          width: w,
                          icon: Icons.assignment_turned_in_rounded,
                          title: 'Labores Pendientes',
                          value: '${dashData?.estadisticas.actividadesPendientes ?? 0}',
                          color: const Color(0xFF0284C7),
                        ),
                        _MetricCard(
                          width: w,
                          icon: Icons.eco_rounded,
                          title: 'Cultivos Activos',
                          value: '${dashData?.estadisticas.cultivosActivos ?? 0}',
                          color: const Color(0xFFEAB308),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Action section 1: Control of Landing Announcement
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.mintSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.campaign_rounded, color: AppColors.primaryDark),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Aviso en Vivo (Página de Inicio)', style: t.titleMedium),
                                Text(
                                  'Publica comunicados o alertas visibles para todos los visitantes y trabajadores.',
                                  style: t.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _announcementActive,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => setState(() => _announcementActive = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Nivel del Anuncio', style: t.labelMedium),
                      const SizedBox(height: 8),
                      SegmentedButton<AnnouncementLevel>(
                        segments: const [
                          ButtonSegment(
                            value: AnnouncementLevel.info,
                            label: Text('Informativo'),
                            icon: Icon(Icons.info_outline_rounded),
                          ),
                          ButtonSegment(
                            value: AnnouncementLevel.warning,
                            label: Text('Alerta'),
                            icon: Icon(Icons.warning_amber_rounded),
                          ),
                          ButtonSegment(
                            value: AnnouncementLevel.success,
                            label: Text('Éxito'),
                            icon: Icon(Icons.check_circle_outline_rounded),
                          ),
                        ],
                        selected: {_announcementLevel},
                        onSelectionChanged: (set) {
                          setState(() => _announcementLevel = set.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      Text('Mensaje del Aviso', style: t.labelMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _announcementText,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Escribe el aviso que se mostrará en la parte superior del inicio...',
                        ),
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SubmitButton(
                          label: 'Publicar Aviso en el Inicio',
                          loading: _savingAnnouncement,
                          onPressed: _saveAnnouncement,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Action section 2: Control of Hero Presentation
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.mintSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.edit_note_rounded, color: AppColors.primaryDark),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Portada Principal (Hero)', style: t.titleMedium),
                                Text(
                                  'Personaliza el titular que define la propuesta de valor de SIGVOS.',
                                  style: t.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Título Base', style: t.labelMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _heroTitle,
                        decoration: const InputDecoration(
                          hintText: 'Ej: Gestión Inteligente de',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text('Palabra Destacada (en Verde)', style: t.labelMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _heroHighlight,
                        decoration: const InputDecoration(
                          hintText: 'Ej: Cultivos',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text('Subtítulo Descriptivo', style: t.labelMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _heroSubtitle,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Descripción breve que acompaña al titular...',
                        ),
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SubmitButton(
                          label: 'Guardar Portada y Reflejar',
                          loading: _savingHero,
                          onPressed: _saveHero,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Action section 3: Quick Lot Management Overview
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Lotes y Cultivos en Seguimiento', style: t.titleMedium),
                          Wrap(
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.assignment_ind_rounded, size: 18),
                                label: const Text('Asignar Lotes'),
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.asignaciones),
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.grid_view_rounded, size: 18),
                                label: const Text('Gestionar Lotes'),
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.lotes),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final lotes = context.watch<LoteController>().lotes;
                          if (lotes.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('Cargando lotes agrícolas registrados...'),
                            );
                          }
                          return Column(
                            children: [
                              for (int i = 0; i < lotes.take(5).length; i++) ...[
                                if (i > 0) const Divider(height: 16),
                                _CropLotTile(
                                  name: '${lotes[i].identificador} - ${lotes[i].nombre}',
                                  crop: lotes[i].cultivoActivo?.variedad ?? 'Sin cultivo activo',
                                  stage: '${lotes[i].areaHa} ha • ${lotes[i].ubicacion}',
                                  health: lotes[i].estado == 'ocupado' ? 'Óptimo' : lotes[i].estado.toUpperCase(),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  final double width;
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: .14),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 12),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _CropLotTile extends StatelessWidget {
  const _CropLotTile({
    required this.name,
    required this.crop,
    required this.stage,
    required this.health,
  });

  final String name;
  final String crop;
  final String stage;
  final String health;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.mintBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.grass_rounded, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleSmall),
                Text('$crop • $stage', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: health == 'Óptimo' ? AppColors.mintSoft : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              health,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: health == 'Óptimo' ? AppColors.primaryDark : const Color(0xFF92400E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
