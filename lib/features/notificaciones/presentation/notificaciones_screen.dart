import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../data/notificacion_model.dart';
import '../state/notificacion_controller.dart';

class NotificacionesScreen extends StatefulWidget {
  const NotificacionesScreen({super.key});

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificacionController>().fetchNotificaciones(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifCtrl = context.watch<NotificacionController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Text(
              'Notificaciones',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            if (notifCtrl.noLeidas > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${notifCtrl.noLeidas}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (notifCtrl.noLeidas > 0)
            TextButton.icon(
              icon: const Icon(Icons.done_all_rounded, color: Colors.white, size: 18),
              label: const Text('Leer todas', style: TextStyle(color: Colors.white, fontSize: 12)),
              onPressed: () => notifCtrl.marcarTodasLeidas(),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar',
            onPressed: () => notifCtrl.fetchNotificaciones(refresh: true),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => notifCtrl.fetchNotificaciones(refresh: true),
        color: AppColors.forest,
        child: _buildBody(context, notifCtrl),
      ),
    );
  }

  Widget _buildBody(BuildContext context, NotificacionController notifCtrl) {
    if (notifCtrl.isLoading && notifCtrl.notificaciones.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.forest));
    }

    if (notifCtrl.errorMessage != null && notifCtrl.notificaciones.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(notifCtrl.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => notifCtrl.fetchNotificaciones(refresh: true),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (notifCtrl.notificaciones.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.notifications_none_rounded, size: 64, color: AppColors.muted),
              SizedBox(height: 16),
              Text(
                'Sin Notificaciones',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
              ),
              SizedBox(height: 8),
              Text(
                'Estás al día con todas las alertas del sistema y labores agrícolas.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: notifCtrl.notificaciones.length,
      itemBuilder: (context, index) {
        final notif = notifCtrl.notificaciones[index];
        return _buildNotificationCard(context, notif, notifCtrl);
      },
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificacionModel notif,
    NotificacionController notifCtrl,
  ) {
    final (icon, iconColor, bgIcon) = _getNotificationStyle(notif.tipo, notif.prioridad);

    return Dismissible(
      key: Key('notif-${notif.id}'),
      direction: DismissDirection.startToEnd,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: const Color(0xFF16A34A),
        child: const Row(
          children: [
            Icon(Icons.mark_email_read_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text('Marcar Leída', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      onDismissed: (_) => notifCtrl.marcarLeida(notif.id),
      child: GestureDetector(
        onTap: () {
          if (!notif.leida) notifCtrl.marcarLeida(notif.id);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: notif.leida ? Colors.white : const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: notif.leida ? const Color(0xFFE2E8F0) : const Color(0xFFBBF7D0),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x04000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgIcon,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif.titulo,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: notif.leida ? FontWeight.w600 : FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        if (!notif.leida)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF16A34A),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notif.mensaje,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notif.creadoEn ?? '',
                      style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, Color, Color) _getNotificationStyle(String tipo, String prioridad) {
    if (prioridad == 'alta' || tipo == 'alerta') {
      return (Icons.warning_amber_rounded, const Color(0xFFDC2626), const Color(0xFFFEE2E2));
    }
    if (tipo == 'exito' || tipo == 'cosecha') {
      return (Icons.check_circle_outline_rounded, const Color(0xFF16A34A), const Color(0xFFDCFCE7));
    }
    return (Icons.info_outline_rounded, const Color(0xFF0284C7), const Color(0xFFE0F2FE));
  }
}
