import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/ui_components.dart';
import '../state/asignacion_controller.dart';

class AsignacionesScreen extends StatefulWidget {
  const AsignacionesScreen({super.key});

  @override
  State<AsignacionesScreen> createState() => _AsignacionesScreenState();
}

class _AsignacionesScreenState extends State<AsignacionesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AsignacionController>().fetchAsignaciones();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AsignacionController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Asignación de Lotes',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar',
            onPressed: () => ctrl.fetchAsignaciones(refresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.add_link_rounded),
            tooltip: 'Asignar Lote',
            onPressed: () => _showAsignarModal(context),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.mint,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.engineering_rounded, size: 18), text: 'Trabajadores'),
            Tab(icon: Icon(Icons.history_rounded, size: 18), text: 'Historial'),
          ],
        ),
      ),
      body: _buildBody(ctrl),
    );
  }

  Widget _buildBody(AsignacionController ctrl) {
    if (ctrl.isLoading && ctrl.trabajadores.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const SigvosShimmerCard(height: 130),
      );
    }

    if (ctrl.status == AsignacionStatus.error && ctrl.trabajadores.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Error al cargar asignaciones',
            message: ctrl.errorMessage ?? 'No fue posible sincronizar las asignaciones.',
            actionLabel: 'Reintentar',
            onAction: () => ctrl.fetchAsignaciones(refresh: true),
          ),
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildTrabajadoresTab(ctrl),
        _buildHistorialTab(ctrl),
      ],
    );
  }

  Widget _buildTrabajadoresTab(AsignacionController ctrl) {
    if (ctrl.trabajadores.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.people_outline_rounded,
            title: 'Sin trabajadores activos',
            message: 'Registra trabajadores activos para asignarles lotes agrícolas.',
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ctrl.fetchAsignaciones(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ctrl.trabajadores.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final t = ctrl.trabajadores[index];
          return _buildTrabajadorCard(t, ctrl);
        },
      ),
    );
  }

  Widget _buildTrabajadorCard(Map<String, dynamic> t, AsignacionController ctrl) {
    final idUsuario = (t['id'] as num).toInt();
    final nombre = t['nombre'] as String? ?? 'Trabajador';
    final email = t['email'] as String? ?? '';
    final lotesAsignados = (t['lotes_asignados'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final actividadesPendientes = (t['actividades_pendientes'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final completadasCount = (t['actividades_completadas_count'] as num?)?.toInt() ?? 0;

    return SigvosCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.mintSoft,
                child: Text(
                  nombre.isNotEmpty ? nombre[0].toUpperCase() : 'T',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      email,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.mintBg,
                  foregroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Asignar Lote', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () => _showAsignarModal(context, preselectedUserId: idUsuario),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          Row(
            children: [
              SigvosBadge(
                label: '${lotesAsignados.length} Lotes activos',
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              SigvosBadge(
                label: '${actividadesPendientes.length} Pendientes',
                color: const Color(0xFFD97706),
              ),
              const SizedBox(width: 8),
              SigvosBadge(
                label: '$completadasCount Completadas',
                color: const Color(0xFF2563EB),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (lotesAsignados.isEmpty)
            const Text(
              'No tiene lotes asignados actualmente.',
              style: TextStyle(fontSize: 12, color: AppColors.muted, fontStyle: FontStyle.italic),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: lotesAsignados.map((l) {
                final idLote = (l['id'] as num).toInt();
                final ident = l['identificador'] as String? ?? '';
                final loteNombre = l['nombre'] as String? ?? '';
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.grid_view_rounded, size: 14, color: AppColors.primaryDark),
                      const SizedBox(width: 6),
                      Text(
                        'Lote $ident • $loteNombre',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _showReasignarModal(context, idLote, ident, idUsuario, nombre),
                        child: const Tooltip(
                          message: 'Reasignar lote',
                          child: Icon(Icons.swap_horiz_rounded, size: 16, color: Color(0xFF2563EB)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => _confirmDesactivar(context, idUsuario, idLote, ident, nombre),
                        child: const Tooltip(
                          message: 'Desactivar asignación',
                          child: Icon(Icons.close_rounded, size: 16, color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildHistorialTab(AsignacionController ctrl) {
    if (ctrl.historial.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.history_rounded,
            title: 'Sin historial de asignaciones',
            message: 'Los movimientos de asignación y desactivación de lotes aparecerán aquí.',
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ctrl.fetchAsignaciones(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ctrl.historial.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = ctrl.historial[index];
          final activo = item['activo'] == true;
          final trab = item['trabajador'] as Map<String, dynamic>?;
          final lote = item['lote'] as Map<String, dynamic>?;
          final fecha = item['creado_en'] as String? ?? '';

          return SigvosCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  activo ? Icons.link_rounded : Icons.link_off_rounded,
                  color: activo ? AppColors.primary : AppColors.muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lote ${lote?['identificador'] ?? ''} - ${lote?['nombre'] ?? ''} → ${trab?['nombre'] ?? 'Trabajador'}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Asignado por: ${item['asignado_por'] ?? 'Admin'} • ${fecha.length >= 10 ? fecha.substring(0, 10) : fecha}',
                        style: const TextStyle(fontSize: 11, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                SigvosBadge(
                  label: activo ? 'Activa' : 'Histórica',
                  color: activo ? const Color(0xFF10B981) : AppColors.muted,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmDesactivar(
    BuildContext context,
    int idUsuario,
    int idLote,
    String loteIdent,
    String trabajadorNombre,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final ctrl = context.read<AsignacionController>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Desactivar Lote $loteIdent'),
        content: Text(
          '¿Deseas desactivar la asignación del Lote $loteIdent para $trabajadorNombre? Se conservará el registro en el historial.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final ok = await ctrl.desactivarLote(idUsuario: idUsuario, idLote: idLote);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Asignación desactivada conservando el historial.'
                : (ctrl.errorMessage ?? 'No se pudo desactivar la asignación.'),
          ),
        ),
      );
    }
  }

  void _showAsignarModal(BuildContext context, {int? preselectedUserId}) {
    final ctrl = context.read<AsignacionController>();
    if (ctrl.trabajadores.isEmpty || ctrl.lotes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Se requieren trabajadores y lotes activos para asignar.')),
      );
      return;
    }

    int selectedUserId = preselectedUserId ?? (ctrl.trabajadores.first['id'] as num).toInt();
    int selectedLoteId = (ctrl.lotes.first['id'] as num).toInt();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Asignar Lote a Trabajador',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: selectedUserId,
                    decoration: const InputDecoration(labelText: 'Trabajador', border: OutlineInputBorder()),
                    items: ctrl.trabajadores.map((t) {
                      return DropdownMenuItem<int>(
                        value: (t['id'] as num).toInt(),
                        child: Text('${t['nombre']} (${t['email']})'),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedUserId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedLoteId,
                    decoration: const InputDecoration(labelText: 'Lote Agrícola', border: OutlineInputBorder()),
                    items: ctrl.lotes.map((l) {
                      return DropdownMenuItem<int>(
                        value: (l['id'] as num).toInt(),
                        child: Text('Lote ${l['identificador']} - ${l['nombre']} (${l['area_ha']} ha)'),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedLoteId = v);
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      Navigator.pop(ctx);
                      final ok = await ctrl.asignarLote(
                        idUsuario: selectedUserId,
                        idLote: selectedLoteId,
                      );
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Lote asignado exitosamente.'
                                : (ctrl.errorMessage ?? 'Error al asignar lote.'),
                          ),
                        ),
                      );
                    },
                    child: const Text('Confirmar Asignación', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showReasignarModal(
    BuildContext context,
    int idLote,
    String loteIdent,
    int idUsuarioAnterior,
    String nombreAnterior,
  ) {
    final ctrl = context.read<AsignacionController>();
    final otrosTrabajadores = ctrl.trabajadores
        .where((t) => (t['id'] as num).toInt() != idUsuarioAnterior)
        .toList();

    if (otrosTrabajadores.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay otros trabajadores activos para reasignar este lote.')),
      );
      return;
    }

    int selectedNuevoId = (otrosTrabajadores.first['id'] as num).toInt();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dCtx, setModalState) {
            return AlertDialog(
              title: Text('Reasignar Lote $loteIdent'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trabajador actual: $nombreAnterior',
                    style: const TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: selectedNuevoId,
                    decoration: const InputDecoration(
                      labelText: 'Nuevo Trabajador',
                      border: OutlineInputBorder(),
                    ),
                    items: otrosTrabajadores.map((t) {
                      return DropdownMenuItem<int>(
                        value: (t['id'] as num).toInt(),
                        child: Text('${t['nombre']}'),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedNuevoId = v);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(ctx);
                    final ok = await ctrl.reasignarLote(
                      idLote: idLote,
                      idUsuarioAnterior: idUsuarioAnterior,
                      idUsuarioNuevo: selectedNuevoId,
                    );
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Lote $loteIdent reasignado correctamente.'
                              : (ctrl.errorMessage ?? 'Error al reasignar lote.'),
                        ),
                      ),
                    );
                  },
                  child: const Text('Reasignar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

