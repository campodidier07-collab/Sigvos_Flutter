import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_routes.dart';
import '../../../shared/widgets/sigvos_bottom_nav.dart';
import '../../../shared/widgets/ui_components.dart';
import '../../admin/presentation/admin_dashboard_screen.dart';
import '../../auth/state/auth_controller.dart';
import '../../notificaciones/state/notificacion_controller.dart';
import '../data/dashboard_model.dart';
import '../state/dashboard_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardController>().loadDashboard(refresh: true).whenComplete(() {
        if (mounted) {
          context.read<NotificacionController>().fetchNotificaciones(refresh: true);
        }
      });
    });
  }

  String _formattedShortDate() {
    const days = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    const months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} de ${months[now.month - 1]}';
  }

  String _formatSyncTime(String? isoTimestamp) {
    final parsed = isoTimestamp != null ? DateTime.tryParse(isoTimestamp)?.toLocal() : null;
    final dt = parsed ?? DateTime.now();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final dashboardCtrl = context.watch<DashboardController>();
    final notifCtrl = context.watch<NotificacionController>();
    final user = auth.user;
    final isAdmin = user?.isAdmin ?? true;
    final userInitials = (user != null && user.initials.isNotEmpty)
        ? user.initials
        : (isAdmin ? 'AD' : 'TR');

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: _buildSigvosSidebarDrawer(context, isAdmin, user?.name, user?.email),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  _buildTopIconButton(
                    icon: Icons.menu_rounded,
                    tooltip: 'Menú principal',
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SIGVOS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E293B),
                            letterSpacing: 0.4,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          isAdmin ? 'Panel Administrador' : 'Panel Trabajador',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildTopIconButton(
                    icon: Icons.search_rounded,
                    tooltip: 'Buscar cultivos, actividades...',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.busqueda),
                  ),
                  const SizedBox(width: 6),
                  _buildNotificationBellButton(context, notifCtrl),
                  const SizedBox(width: 6),
                  _buildUserAvatarButton(
                    context,
                    user?.name,
                    user?.email,
                    isAdmin,
                    userInitials,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: const Color(0xFF10B981),
        onRefresh: () async {
          await Future.wait([
            context.read<DashboardController>().loadDashboard(refresh: true),
            context.read<NotificacionController>().fetchNotificaciones(refresh: true),
          ]);
        },
        child: _buildBody(
          dashboardCtrl,
          isAdmin,
          user?.firstName,
        ),
      ),
      bottomNavigationBar: const SigvosBottomNavBar(currentIndex: 0),
    );
  }

  // ── Botones Superiores Estilo AdminLTE ──────────────────────────────────────

  Widget _buildTopIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFFF8FAFC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: const Color(0xFF64748B)),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationBellButton(BuildContext context, NotificacionController notifCtrl) {
    final unread = notifCtrl.noLeidas;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildTopIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notificaciones',
          onTap: () => _showNotificationsSheet(context, notifCtrl),
        ),
        if (unread > 0)
          Positioned(
            top: -4,
            right: -4,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                  ),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUserAvatarButton(
    BuildContext context,
    String? name,
    String? email,
    bool isAdmin,
    String initials,
  ) {
    return GestureDetector(
      onTap: () => _showUserProfileSheet(context, name, email, isAdmin),
      child: Container(
        width: 36,
        height: 36,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFF059669)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withValues(alpha: 0.35),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }

  // ── Sidebar Drawer Verde Oscuro (#164E3B) idéntico a Laravel AdminLTE ───────

  Widget _buildSigvosSidebarDrawer(
    BuildContext context,
    bool isAdmin,
    String? userName,
    String? userEmail,
  ) {
    return Drawer(
      backgroundColor: const Color(0xFF164E3B),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cabecera Logo SIGVOS con efecto cristal
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(28)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: Color(0xFF34D399),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SIGVOS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            isAdmin ? 'Panel Administrador' : 'Panel Trabajador',
                            style: TextStyle(
                              color: Colors.white.withAlpha(180),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Opciones del menú lateral agrupadas igual que en Laravel
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _buildDrawerItem(
                    icon: Icons.speed_rounded,
                    label: isAdmin ? 'Dashboard' : 'Mi Panel',
                    active: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerSectionHeader(isAdmin ? 'AGRÍCOLA' : 'OPERACIONES'),
                  _buildDrawerItem(
                    icon: Icons.location_on_outlined,
                    label: isAdmin ? 'Lotes' : 'Mis Lotes',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.lotes);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.spa_outlined,
                    label: 'Cultivos',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.cultivos);
                    },
                  ),
                  if (isAdmin)
                    _buildDrawerItem(
                      icon: Icons.person_add_alt_1_outlined,
                      label: 'Asignaciones',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRoutes.asignaciones);
                      },
                    ),
                  _buildDrawerItem(
                    icon: Icons.checklist_rtl_rounded,
                    label: 'Actividades',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.actividades);
                    },
                  ),
                  if (isAdmin)
                    _buildDrawerItem(
                      icon: Icons.shopping_basket_outlined,
                      label: 'Cosecha',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRoutes.cosechas);
                      },
                    ),
                  _buildDrawerItem(
                    icon: Icons.camera_alt_outlined,
                    label: 'Fotografías',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.fotografias);
                    },
                  ),
                  if (isAdmin) ...[
                    _buildDrawerSectionHeader('PLANIFICACIÓN'),
                    _buildDrawerItem(
                      icon: Icons.search_rounded,
                      label: 'Buscador Global',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRoutes.busqueda);
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.calendar_month_outlined,
                      label: 'Calendario',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRoutes.actividades);
                      },
                    ),
                    _buildDrawerSectionHeader('ADMINISTRACIÓN'),
                    _buildDrawerItem(
                      icon: Icons.groups_outlined,
                      label: 'Usuarios',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRoutes.usuarios);
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Reportes',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, AppRoutes.reportes);
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.campaign_outlined,
                      label: 'Configurar Portada',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),

            // Pie de usuario y cierre de sesión
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.white.withAlpha(24)),
                ),
              ),
              child: ListTile(
                dense: true,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.logout_rounded, color: Color(0xFFFCA5A5)),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(
                    color: Color(0xFFFCA5A5),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await context.read<AuthController>().logout();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.landing,
                      (route) => false,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 6),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withAlpha(105),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    bool active = false,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? const Color(0xFF1E6043) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: active ? Colors.white : Colors.white.withAlpha(185),
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? Colors.white : Colors.white.withAlpha(185),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Cuerpo Principal del Dashboard (Móvil Primero SIGVOS) ───────────────

  Widget _buildBody(
    DashboardController ctrl,
    bool isAdmin,
    String? firstName,
  ) {
    if (ctrl.isLoading && ctrl.data == null) {
      return _buildSkeletonDashboard();
    }

    if (ctrl.status == DashboardStatus.error && ctrl.data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Error de Sincronización',
            message: ctrl.errorMessage ?? 'Ocurrió un error al cargar el dashboard.',
            actionLabel: 'Sincronizar ahora',
            onAction: () => ctrl.loadDashboard(refresh: true),
          ),
        ),
      );
    }

    final data = ctrl.data;
    if (data == null) return const SizedBox.shrink();

    final stats = data.estadisticas;
    final syncTime = _formatSyncTime(data.timestamp);
    final greetingName = (firstName != null && firstName.trim().isNotEmpty)
        ? firstName.trim()
        : (isAdmin ? 'Admin' : 'Usuario');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        // ── 1. Hero Ejecutivo Compacto Unificado ───────────────────────────
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF164E3B), Color(0xFF0F3D2E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF164E3B).withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hola, $greetingName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _formattedShortDate(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => ctrl.loadDashboard(refresh: true),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: ctrl.isLoading
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFF34D399),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              ctrl.isLoading ? 'Sync...' : syncTime,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.sync_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(vertical: 14),
                color: Colors.white.withValues(alpha: 0.14),
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildHeroStatCol(
                      value: '${stats.cultivosActivos}',
                      label: 'Cultivos',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    child: _buildHeroStatCol(
                      value: isAdmin
                          ? '${stats.totalTrabajadores ?? 0}'
                          : '${stats.actividadesCompletadas}',
                      label: isAdmin ? 'Productores' : 'Completadas',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    child: _buildHeroStatCol(
                      value: '${stats.actividadesPendientes}',
                      label: 'Pendientes',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── 2. Carrusel Horizontal de Acciones Rápidas ──────────────────────
        const Text(
          'Acciones rápidas',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: isAdmin
                ? [
                    _buildQuickActionTile(
                      icon: Icons.add_circle_outline_rounded,
                      iconBg: const Color(0xFFD1FAE5),
                      iconColor: const Color(0xFF059669),
                      label: 'Cultivo',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.cultivos),
                    ),
                    const SizedBox(width: 10),
                    _buildQuickActionTile(
                      icon: Icons.event_note_rounded,
                      iconBg: const Color(0xFFDBEAFE),
                      iconColor: const Color(0xFF2563EB),
                      label: 'Actividad',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.actividades),
                    ),
                    const SizedBox(width: 10),
                    _buildQuickActionTile(
                      icon: Icons.shopping_basket_outlined,
                      iconBg: const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFD97706),
                      label: 'Cosecha',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.cosechas),
                    ),
                    const SizedBox(width: 10),
                    _buildQuickActionTile(
                      icon: Icons.location_on_rounded,
                      iconBg: const Color(0xFFCFFAFE),
                      iconColor: const Color(0xFF0891B2),
                      label: 'Lote',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.lotes),
                    ),
                    const SizedBox(width: 10),
                    _buildQuickActionTile(
                      icon: Icons.assignment_turned_in_rounded,
                      iconBg: const Color(0xFFE0E7FF),
                      iconColor: const Color(0xFF4F46E5),
                      label: 'Asignar',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.asignaciones),
                    ),
                    const SizedBox(width: 10),
                    _buildQuickActionTile(
                      icon: Icons.bar_chart_rounded,
                      iconBg: const Color(0xFFF3E8FF),
                      iconColor: const Color(0xFF9333EA),
                      label: 'Reportes',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.reportes),
                    ),
                  ]
                : [
                    _buildQuickActionTile(
                      icon: Icons.checklist_rounded,
                      iconBg: const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFD97706),
                      label: 'Labores',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.actividades),
                    ),
                    const SizedBox(width: 10),
                    _buildQuickActionTile(
                      icon: Icons.camera_alt_outlined,
                      iconBg: const Color(0xFFDBEAFE),
                      iconColor: const Color(0xFF2563EB),
                      label: 'Evidencias',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.fotografias),
                    ),
                    const SizedBox(width: 10),
                    _buildQuickActionTile(
                      icon: Icons.location_on_rounded,
                      iconBg: const Color(0xFFD1FAE5),
                      iconColor: const Color(0xFF059669),
                      label: 'Mis Lotes',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.lotes),
                    ),
                  ],
          ),
        ),

        const SizedBox(height: 16),

        // ── 3. Grid Simétrico 2x2 de KPIs (Resumen de la finca) ────────────
        const Text(
          'Resumen de la finca',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final cards = <Widget>[
              _buildLaravelStatCard(
                icon: isAdmin ? Icons.groups_rounded : Icons.task_alt_rounded,
                iconBg: const Color(0xFFDBEAFE),
                iconColor: const Color(0xFF2563EB),
                primaryValue: isAdmin
                    ? '${stats.totalTrabajadores ?? 0}'
                    : '${stats.actividadesCompletadas}',
                secondaryValue: isAdmin ? '/${stats.totalUsuarios ?? 0}' : null,
                label: isAdmin ? 'Productores activos' : 'Labores completadas',
                onTap: () => Navigator.pushNamed(
                  context,
                  isAdmin ? AppRoutes.usuarios : AppRoutes.actividades,
                ),
              ),
              _buildLaravelStatCard(
                icon: Icons.spa_rounded,
                iconBg: const Color(0xFFD1FAE5),
                iconColor: const Color(0xFF059669),
                primaryValue: '${stats.cultivosActivos}',
                label: 'Cultivos activos',
                onTap: () => Navigator.pushNamed(context, AppRoutes.cultivos),
              ),
              _buildLaravelStatCard(
                icon: Icons.task_alt_rounded,
                iconBg: const Color(0xFFFEF3C7),
                iconColor: const Color(0xFFD97706),
                primaryValue: '${stats.actividadesPendientes}',
                label: 'Tareas pendientes',
                onTap: () => Navigator.pushNamed(context, AppRoutes.actividades),
              ),
              _buildLaravelStatCard(
                icon: Icons.location_on_rounded,
                iconBg: const Color(0xFFF3E8FF),
                iconColor: const Color(0xFF9333EA),
                primaryValue: '${stats.totalLotes}',
                label: 'Lotes registrados',
                onTap: () => Navigator.pushNamed(context, AppRoutes.lotes),
              ),
            ];

            if (isWide) {
              return Row(
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: cards[i]),
                  ],
                ],
              );
            }

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 12),
                    Expanded(child: cards[1]),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: cards[2]),
                    const SizedBox(width: 12),
                    Expanded(child: cards[3]),
                  ],
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 16),

        // ── 4. Cultivos Activos ─────────────────────────────────────────────
        _buildCultivosActivosSection(context, data.cosechasProximas),

        const SizedBox(height: 16),

        // ── 5. Actividades Pendientes ───────────────────────────────────────
        _buildActividadesPendientesSection(context, data.actividadesProximas),

        const SizedBox(height: 16),

        // ── 6. Alertas del Sistema ──────────────────────────────────────────
        _buildNotificacionesSection(context, data.notificacionesRecientes),
      ],
    );
  }

  Widget _buildHeroStatCol({
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 82,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(height: 7),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLaravelStatCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String primaryValue,
    String? secondaryValue,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, color: iconColor, size: 19),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: Color(0xFFCBD5E1),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  text: primaryValue,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    height: 1.1,
                  ),
                  children: [
                    if (secondaryValue != null)
                      TextSpan(
                        text: secondaryValue,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Sección 4: Cultivos Activos ─────────────────────────────────────────

  Widget _buildCultivosActivosSection(
    BuildContext context,
    List<DashboardCosecha> cultivos,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.spa_rounded,
                    size: 17,
                    color: Color(0xFF059669),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Cultivos activos',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.cultivos),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF059669),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Ver todos →',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          if (cultivos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Center(
                child: Text(
                  'No hay cultivos activos en este momento.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
              ),
            )
          else
            ...cultivos.take(5).map((c) {
              final codigo = c.codigo ?? c.cultivo.split(' ').first;
              Color statusColor;
              Color statusBg;
              switch (c.estado.toLowerCase()) {
                case 'desarrollo':
                case 'en_desarrollo':
                case 'creciendo':
                  statusColor = const Color(0xFFD97706);
                  statusBg = const Color(0xFFFEF3C7);
                  break;
                case 'maduro':
                case 'cosechado':
                case 'produccion':
                  statusColor = const Color(0xFF059669);
                  statusBg = const Color(0xFFD1FAE5);
                  break;
                default:
                  statusColor = const Color(0xFF2563EB);
                  statusBg = const Color(0xFFDBEAFE);
              }

              final diasTexto = c.diasRestantes != null ? ' (+${c.diasRestantes}d)' : '';

              return InkWell(
                onTap: () => Navigator.pushNamed(context, AppRoutes.cultivos),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFF1F5F9)),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.eco_outlined,
                          size: 18,
                          color: Color(0xFF059669),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: RichText(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    text: TextSpan(
                                      text: codigo,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF059669),
                                      ),
                                      children: [
                                        TextSpan(
                                          text:
                                              ' • ${c.variedad.isNotEmpty ? c.variedad : c.cultivo}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    c.estado.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 12,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    c.lote,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${c.fechaCosechaEstimada ?? 'Sin fecha'}$diasTexto',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  // ── Sección 5: Actividades Pendientes ───────────────────────────────────────

  Widget _buildActividadesPendientesSection(
    BuildContext context,
    List<DashboardActividad> actividades,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.checklist_rounded,
                    size: 17,
                    color: Color(0xFFD97706),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Actividades pendientes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.actividades),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF059669),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Gestionar →',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          if (actividades.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Column(
                children: [
                  Icon(Icons.done_all_rounded, color: Color(0xFF059669), size: 28),
                  SizedBox(height: 8),
                  Text(
                    'No hay labores pendientes programadas.',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Column(
                children: actividades.take(5).map((act) {
                  Color prioBg;
                  Color prioText;
                  Color dotColor;
                  switch (act.prioridad.toLowerCase()) {
                    case 'alta':
                    case 'urgente':
                      prioBg = const Color(0xFFFEE2E2);
                      prioText = const Color(0xFFDC2626);
                      dotColor = const Color(0xFFDC2626);
                      break;
                    case 'baja':
                      prioBg = const Color(0xFFDBEAFE);
                      prioText = const Color(0xFF2563EB);
                      dotColor = const Color(0xFF2563EB);
                      break;
                    default:
                      prioBg = const Color(0xFFFEF3C7);
                      prioText = const Color(0xFFD97706);
                      dotColor = const Color(0xFFF59E0B);
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.actividades),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 9,
                                height: 9,
                                margin: const EdgeInsets.only(top: 5),
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            act.nombre,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: prioBg,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            act.prioridad.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: prioText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Lote: ${act.lote} • ${act.cultivo}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 11.5,
                                          color: Color(0xFF64748B),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          act.fechaProgramada ?? 'Sin fecha',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                        if (act.esVencida) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFDC2626),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.access_time_rounded,
                                                  size: 10,
                                                  color: Colors.white,
                                                ),
                                                SizedBox(width: 3),
                                                Text(
                                                  'Atrasada',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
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
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // ── Sección 6: Alertas del Sistema ─────────────────────────────────────────

  Widget _buildNotificacionesSection(
    BuildContext context,
    List<DashboardNotificacion> notificaciones,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.notifications_active_outlined,
                    size: 17,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Alertas del sistema',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.notificaciones),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF059669),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Ver centro →',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: notificaciones.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF059669),
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'No tienes alertas pendientes por atender.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: notificaciones.take(3).map((notif) {
                      final isWarning = notif.tipo.toLowerCase().contains('alert') ||
                          notif.tipo.toLowerCase().contains('fertiliz') ||
                          notif.tipo.toLowerCase().contains('vencid');
                      final accentColor = isWarning
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF3B82F6);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.notificaciones),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(10),
                                bottomRight: Radius.circular(10),
                                topLeft: Radius.circular(4),
                                bottomLeft: Radius.circular(4),
                              ),
                              border: Border(
                                left: BorderSide(color: accentColor, width: 4),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    isWarning
                                        ? Icons.warning_amber_rounded
                                        : Icons.info_rounded,
                                    color: accentColor,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              notif.titulo,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF1E293B),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            notif.creadoEn != null && notif.creadoEn!.length >= 10
                                                ? notif.creadoEn!.substring(0, 10)
                                                : 'Reciente',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        notif.mensaje,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  // ── Dropdown Modal de Notificaciones Estilo Laravel (.notif-dropdown) ──────

  void _showNotificationsSheet(BuildContext context, NotificacionController notifCtrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final unread = notifCtrl.noLeidas;
        final recent = notifCtrl.notificaciones.take(5).toList();

        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.78,
          ),
          child: Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header verde degradado (.notif-header)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF064E3B), Color(0xFF065F46), Color(0xFF047857)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.notifications_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          const Text(
                            'Notificaciones',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          if (unread > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(50),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withAlpha(75)),
                              ),
                              child: Text(
                                '$unread nuevas',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (unread > 0)
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.white.withAlpha(30),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            notifCtrl.marcarTodasLeidas();
                            Navigator.pop(ctx);
                          },
                          icon: const Icon(Icons.done_all_rounded, size: 14),
                          label: const Text(
                            'Leer todas',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ),
                if (recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0FDF4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 28),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '¡Todo al día!',
                          style: TextStyle(
                            color: Color(0xFF1E293B),
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'No tienes notificaciones pendientes.',
                          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                        ),
                      ],
                    ),
                  )
                else
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: recent
                            .map((n) => ListTile(
                                  tileColor: n.leida ? Colors.white : const Color(0xFFF0FDF4),
                                  leading: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.notifications_active_outlined,
                                      color: Color(0xFF3B82F6),
                                      size: 18,
                                    ),
                                  ),
                                  title: Text(
                                    n.titulo,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  subtitle: Text(
                                    n.mensaje,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  ),
                                  trailing: !n.leida
                                      ? Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF10B981),
                                            shape: BoxShape.circle,
                                          ),
                                        )
                                      : null,
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    Navigator.pushNamed(context, AppRoutes.notificaciones);
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, AppRoutes.notificaciones);
                  },
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 15, color: Color(0xFF059669)),
                  label: const Text(
                    'Ver todas las notificaciones',
                    style: TextStyle(
                      color: Color(0xFF059669),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Dropdown Modal de Usuario Estilo Laravel (.user-dropdown-menu) ─────────

  void _showUserProfileSheet(
    BuildContext context,
    String? name,
    String? email,
    bool isAdmin,
  ) {
    final initial = (name != null && name.trim().isNotEmpty)
        ? name.trim()[0].toUpperCase()
        : 'A';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Cabecera verde degradada (.user-dropdown-header)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF064E3B), Color(0xFF065F46), Color(0xFF047857)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF34D399)],
                        ),
                        border: Border.all(color: Colors.white.withAlpha(65), width: 3),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      name ?? 'Administrador General',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email ?? '',
                      style: TextStyle(
                        color: Colors.white.withAlpha(170),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withAlpha(50)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4ADE80),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAdmin ? 'Administrador' : 'Trabajador',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      leading: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          color: Color(0xFF059669),
                          size: 18,
                        ),
                      ),
                      title: const Text(
                        'Mi Perfil',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                      subtitle: const Text(
                        'Ver y editar tu cuenta',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.pushNamed(context, AppRoutes.perfil);
                      },
                    ),
                    if (isAdmin)
                      ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        leading: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(
                            Icons.campaign_outlined,
                            color: Color(0xFF2563EB),
                            size: 18,
                          ),
                        ),
                        title: const Text(
                          'Configurar Portada de Inicio',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                        ),
                        subtitle: const Text(
                          'Avisos en vivo y portada Hero',
                          style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                          );
                        },
                      ),
                    const Divider(height: 8, color: Color(0xFFF1F5F9)),
                    ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      leading: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFEF4444),
                          size: 18,
                        ),
                      ),
                      title: const Text(
                        'Cerrar sesión',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                      subtitle: const Text(
                        'Salir del sistema',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                      ),
                      onTap: () async {
                        Navigator.pop(ctx);
                        await context.read<AuthController>().logout();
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
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSkeletonDashboard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: const [
        SigvosShimmerCard(height: 145, borderRadius: 20),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: SigvosShimmerCard(height: 84, borderRadius: 16)),
            SizedBox(width: 10),
            Expanded(child: SigvosShimmerCard(height: 84, borderRadius: 16)),
            SizedBox(width: 10),
            Expanded(child: SigvosShimmerCard(height: 84, borderRadius: 16)),
            SizedBox(width: 10),
            Expanded(child: SigvosShimmerCard(height: 84, borderRadius: 16)),
          ],
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: SigvosShimmerCard(height: 96, borderRadius: 16)),
            SizedBox(width: 12),
            Expanded(child: SigvosShimmerCard(height: 96, borderRadius: 16)),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: SigvosShimmerCard(height: 96, borderRadius: 16)),
            SizedBox(width: 12),
            Expanded(child: SigvosShimmerCard(height: 96, borderRadius: 16)),
          ],
        ),
        SizedBox(height: 16),
        SigvosShimmerCard(height: 180, borderRadius: 18),
      ],
    );
  }
}
