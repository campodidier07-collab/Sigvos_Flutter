import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sigvos_bottom_nav.dart';
import '../../../shared/widgets/ui_components.dart';
import '../data/actividad_model.dart';
import '../state/actividad_controller.dart';

class ActividadesScreen extends StatefulWidget {
  const ActividadesScreen({super.key});

  @override
  State<ActividadesScreen> createState() => _ActividadesScreenState();
}

class _ActividadesScreenState extends State<ActividadesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ActividadController>().fetchActividades();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actCtrl = context.watch<ActividadController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Labores & Actividades',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: 'Ver Calendario',
            onPressed: () => _showCalendarioModal(context),
          ),
          IconButton(
            icon: const Icon(Icons.playlist_add_check_rounded),
            tooltip: 'Registrar Labor Realizada',
            onPressed: () => _showRegistrarRealizadaModal(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar',
            onPressed: () => actCtrl.fetchActividades(refresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Programar Labor',
            onPressed: () => _showCreateActividadModal(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // ── Barra de Búsqueda ─────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por labor o cultivo...',
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          actCtrl.setBusqueda('');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (val) => actCtrl.setBusqueda(val),
            ),
          ),

          // ── Filtros por Estado ───────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip('todos', 'Todas', actCtrl.conteos['total'] ?? 0, actCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('pendiente', 'Pendientes', actCtrl.conteos['pendientes'] ?? 0, actCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('completada', 'Completadas', actCtrl.conteos['completadas'] ?? 0, actCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('cancelada', 'Canceladas', actCtrl.conteos['canceladas'] ?? 0, actCtrl),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // ── Listado de Actividades ────────────────────────────────────────
          Expanded(
            child: _buildListContent(actCtrl),
          ),
        ],
      ),
      bottomNavigationBar: const SigvosBottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildFilterChip(String key, String label, int count, ActividadController ctrl) {
    final isSelected = ctrl.estadoFiltro == key;
    return ChoiceChip(
      label: Text('$label ($count)'),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? Colors.white : AppColors.body,
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: const Color(0xFFF1F5F9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      showCheckmark: false,
      onSelected: (_) => ctrl.setFiltroEstado(key),
    );
  }

  Widget _buildListContent(ActividadController ctrl) {
    if (ctrl.isLoading && ctrl.actividades.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const SigvosShimmerCard(height: 120),
      );
    }

    if (ctrl.status == ActividadStatus.error && ctrl.actividades.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Error al cargar actividades',
            message: ctrl.errorMessage ?? 'No fue posible sincronizar el listado de labores.',
            actionLabel: 'Reintentar',
            onAction: () => ctrl.fetchActividades(refresh: true),
          ),
        ),
      );
    }

    if (ctrl.actividades.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.assignment_turned_in_outlined,
            title: 'No hay actividades registradas',
            message: 'No existen labores asignadas en esta categoría o filtro.',
            actionLabel: 'Nueva Labor',
            onAction: () => _showCreateActividadModal(context),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ctrl.fetchActividades(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ctrl.actividades.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final act = ctrl.actividades[index];
          return _buildActividadCard(act);
        },
      ),
    );
  }

  Widget _buildActividadCard(ActividadModel act) {
    final isPendiente = act.estaPendiente;

    return SigvosCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isPendiente ? const Color(0xFFFEF3C7) : AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isPendiente ? Icons.handyman_rounded : Icons.check_circle_rounded,
                  color: isPendiente ? const Color(0xFFB45309) : AppColors.primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      act.tipoActividadNombre ?? 'Labor de Campo',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      act.descripcion,
                      style: const TextStyle(fontSize: 13, color: AppColors.body),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${act.loteNombre ?? 'Sin lote'} • Cultivo: ${act.cultivoCodigo ?? 'General'}',
                      style: const TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              SigvosBadge(
                label: isPendiente ? 'Pendiente' : 'Completada',
                color: isPendiente ? const Color(0xFFB45309) : const Color(0xFF059669),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.event_rounded, size: 14, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text(
                    act.fechaProgramada ?? 'Sin fecha',
                    style: const TextStyle(fontSize: 12, color: AppColors.body),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person_pin_circle_outlined, size: 14, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text(
                    act.asignadoANombre ?? 'Sin asignar',
                    style: const TextStyle(fontSize: 12, color: AppColors.body),
                  ),
                ],
              ),
            ],
          ),
          if (isPendiente) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _cancelarActividad(act.id),
                  child: const Text('Cancelar', style: TextStyle(fontSize: 12, color: AppColors.danger)),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.done_all_rounded, size: 16),
                  label: const Text('Completar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  onPressed: () => _completarActividad(act.id),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _completarActividad(int id) async {
    final ok = await context.read<ActividadController>().completarActividad(id);
    if (mounted && ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Labor completada y registrada exitosamente')),
      );
    }
  }

  void _cancelarActividad(int id) async {
    final ok = await context.read<ActividadController>().cancelarActividad(id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Labor cancelada y notificada' : 'Error al cancelar la labor'),
        ),
      );
    }
  }

  void _showCalendarioModal(BuildContext context) async {
    final ctrl = context.read<ActividadController>();
    await ctrl.fetchCalendario();
    if (!context.mounted) return;
    final eventos = ctrl.eventosCalendario;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Calendario de Eventos Agrícolas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
            ),
            const SizedBox(height: 12),
            if (eventos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No hay eventos en el calendario actualmente.')),
              )
            else
              ...eventos.map((ev) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_note_rounded, color: AppColors.primaryDark),
                    title: Text(ev.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('Fecha: ${ev.fecha} • Estado: ${ev.estado}'),
                  )),
          ],
        ),
      ),
    );
  }

  void _showRegistrarRealizadaModal(BuildContext context) async {
    final ctrl = context.read<ActividadController>();
    final cultivos = await ctrl.getCultivosActivos();
    final tipos = await ctrl.getTiposActividad();

    if (!context.mounted) return;

    if (cultivos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay cultivos activos disponibles')),
      );
      return;
    }

    int? selectedCultivoId = (cultivos.first['id'] as num).toInt();
    int? selectedTipoId = tipos.isNotEmpty ? (tipos.first['id'] as num).toInt() : null;
    final descCtrl = TextEditingController();
    final obsCtrl = TextEditingController();
    final fechaCtrl = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Registrar Labor Realizada en Campo',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: selectedCultivoId,
                  decoration: const InputDecoration(labelText: 'Cultivo', border: OutlineInputBorder()),
                  items: cultivos
                      .map((c) => DropdownMenuItem<int>(
                            value: (c['id'] as num).toInt(),
                            child: Text('${c['codigo']} (${c['lote']} - ${c['variedad']})'),
                          ))
                      .toList(),
                  onChanged: (val) => setModalState(() => selectedCultivoId = val),
                ),
                const SizedBox(height: 12),
                if (tipos.isNotEmpty)
                  DropdownButtonFormField<int>(
                    initialValue: selectedTipoId,
                    decoration: const InputDecoration(labelText: 'Tipo de Labor', border: OutlineInputBorder()),
                    items: tipos
                        .map((t) => DropdownMenuItem<int>(
                              value: (t['id'] as num).toInt(),
                              child: Text('${t['nombre']}'),
                            ))
                        .toList(),
                    onChanged: (val) => setModalState(() => selectedTipoId = val),
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Descripción de la labor realizada',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: obsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Observaciones adicionales (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: fechaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Fecha Realizada (AAAA-MM-DD)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (selectedCultivoId != null && selectedTipoId != null && descCtrl.text.trim().isNotEmpty) {
                      Navigator.pop(ctx);
                      final ok = await ctrl.registrarRealizada(
                        idCultivo: selectedCultivoId!,
                        idTipoActividad: selectedTipoId!,
                        fechaRealizada: fechaCtrl.text.trim(),
                        descripcion: descCtrl.text.trim(),
                        observaciones: obsCtrl.text.trim().isEmpty ? null : obsCtrl.text.trim(),
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(ok ? 'Labor realizada registrada con éxito' : 'Error al registrar labor'),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Registrar Labor Realizada', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCreateActividadModal(BuildContext context) async {
    final ctrl = context.read<ActividadController>();
    final cultivos = await ctrl.getCultivosActivos();
    final tipos = await ctrl.getTiposActividad();
    final trabajadores = await ctrl.getTrabajadores();

    if (!context.mounted) return;

    if (cultivos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay cultivos activos disponibles para asignar actividades')),
      );
      return;
    }

    int? selectedCultivoId = (cultivos.first['id'] as num).toInt();
    int? selectedTipoId = tipos.isNotEmpty ? (tipos.first['id'] as num).toInt() : null;
    int? selectedTrabajadorId = trabajadores.isNotEmpty ? (trabajadores.first['id'] as num).toInt() : null;

    final descCtrl = TextEditingController();
    final fechaCtrl = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Programar Labor Agrícola',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: selectedCultivoId,
                      decoration: const InputDecoration(labelText: 'Cultivo Destino', border: OutlineInputBorder()),
                      items: cultivos.map((c) {
                        return DropdownMenuItem<int>(
                          value: (c['id'] as num).toInt(),
                          child: Text('${c['codigo']} (${c['lote']} - ${c['variedad']})'),
                        );
                      }).toList(),
                      onChanged: (val) => setModalState(() => selectedCultivoId = val),
                    ),
                    const SizedBox(height: 12),
                    if (tipos.isNotEmpty)
                      DropdownButtonFormField<int>(
                        initialValue: selectedTipoId,
                        decoration: const InputDecoration(labelText: 'Tipo de Labor', border: OutlineInputBorder()),
                        items: tipos.map((t) {
                          return DropdownMenuItem<int>(
                            value: (t['id'] as num).toInt(),
                            child: Text('${t['nombre']}'),
                          );
                        }).toList(),
                        onChanged: (val) => setModalState(() => selectedTipoId = val),
                      ),
                    const SizedBox(height: 12),
                    if (trabajadores.isNotEmpty)
                      DropdownButtonFormField<int>(
                        initialValue: selectedTrabajadorId,
                        decoration: const InputDecoration(labelText: 'Asignar a', border: OutlineInputBorder()),
                        items: trabajadores.map((u) {
                          return DropdownMenuItem<int>(
                            value: (u['id'] as num).toInt(),
                            child: Text('${u['nombre']}'),
                          );
                        }).toList(),
                        onChanged: (val) => setModalState(() => selectedTrabajadorId = val),
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Descripción detallada de la labor',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: fechaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Fecha Programada (AAAA-MM-DD)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        if (selectedCultivoId != null && selectedTipoId != null && descCtrl.text.trim().isNotEmpty) {
                          Navigator.pop(ctx);
                          final ok = await ctrl.createActividad(
                            idCultivo: selectedCultivoId!,
                            idTipoActividad: selectedTipoId!,
                            fechaProgramada: fechaCtrl.text,
                            descripcion: descCtrl.text,
                            asignadoA: selectedTrabajadorId,
                          );
                          if (mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Labor programada exitosamente')),
                            );
                          }
                        }
                      },
                      child: const Text('Guardar Labor', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
