import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sigvos_bottom_nav.dart';
import '../../../shared/widgets/ui_components.dart';
import '../../auth/state/auth_controller.dart';
import '../data/lote_model.dart';
import '../state/lote_controller.dart';

class LotesScreen extends StatefulWidget {
  const LotesScreen({super.key});

  @override
  State<LotesScreen> createState() => _LotesScreenState();
}

class _LotesScreenState extends State<LotesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LoteController>().fetchLotes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loteCtrl = context.watch<LoteController>();
    final auth = context.watch<AuthController>();
    final isAdmin = auth.user?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Lotes Agrícolas',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar',
            onPressed: () => loteCtrl.fetchLotes(refresh: true),
          ),
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded),
              tooltip: 'Nuevo Lote',
              onPressed: () => _showCreateLoteModal(context),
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
                hintText: 'Buscar por nombre, letra o ubicación...',
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          loteCtrl.setBusqueda('');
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
              onSubmitted: (val) => loteCtrl.setBusqueda(val),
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
                  _buildFilterChip('todos', 'Todos', loteCtrl.conteoEstados['total'] ?? 0, loteCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('disponible', 'Disponibles', loteCtrl.conteoEstados['disponible'] ?? 0, loteCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('ocupado', 'Ocupados', loteCtrl.conteoEstados['ocupado'] ?? 0, loteCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('en_descanso', 'En Descanso', loteCtrl.conteoEstados['en_descanso'] ?? 0, loteCtrl),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // ── Listado de Lotes ──────────────────────────────────────────────
          Expanded(
            child: _buildListContent(loteCtrl),
          ),
        ],
      ),
      bottomNavigationBar: const SigvosBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildFilterChip(String key, String label, int count, LoteController ctrl) {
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

  Widget _buildListContent(LoteController ctrl) {
    if (ctrl.isLoading && ctrl.lotes.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const SigvosShimmerCard(height: 110),
      );
    }

    if (ctrl.status == LoteStatus.error && ctrl.lotes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Error al sincronizar lotes',
            message: ctrl.errorMessage ?? 'No fue posible obtener los lotes agrícolas.',
            actionLabel: 'Reintentar',
            onAction: () => ctrl.fetchLotes(refresh: true),
          ),
        ),
      );
    }

    if (ctrl.lotes.isEmpty) {
      final isAdmin = context.watch<AuthController>().user?.isAdmin ?? false;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.grid_off_rounded,
            title: 'No hay lotes en esta categoría',
            message: 'No se encontraron lotes agrícolas que coincidan con la búsqueda o filtro seleccionado.',
            actionLabel: isAdmin ? 'Crear Nuevo Lote' : null,
            onAction: isAdmin ? () => _showCreateLoteModal(context) : null,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ctrl.fetchLotes(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ctrl.lotes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final lote = ctrl.lotes[index];
          return _buildLoteCard(lote);
        },
      ),
    );
  }

  Widget _buildLoteCard(LoteModel lote) {
    Color estadoColor;
    String estadoText;

    switch (lote.estado) {
      case 'disponible':
        estadoColor = const Color(0xFF10B981);
        estadoText = 'Disponible';
        break;
      case 'ocupado':
        estadoColor = const Color(0xFF3B82F6);
        estadoText = 'Ocupado';
        break;
      case 'en_descanso':
        estadoColor = const Color(0xFFF59E0B);
        estadoText = 'En Descanso';
        break;
      default:
        estadoColor = AppColors.muted;
        estadoText = lote.estado;
    }

    final isAdmin = context.watch<AuthController>().user?.isAdmin ?? false;

    return SigvosCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      onTap: () => _showLoteDetalleModal(context, lote, isAdmin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Identificador tipo insignia
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  lote.identificador,
                  style: const TextStyle(
                    fontSize: 18,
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
                      lote.nombre,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: AppColors.muted),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            lote.ubicacion,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: AppColors.body),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SigvosBadge(
                label: estadoText,
                color: estadoColor,
              ),
              if (isAdmin) ...[
                const SizedBox(width: 4),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.muted),
                  onSelected: (val) {
                    if (val == 'editar') {
                      _showEditLoteModal(context, lote);
                    } else if (val == 'eliminar') {
                      _confirmDeleteLote(context, lote);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'editar', child: Text('Editar Lote')),
                    PopupMenuItem(value: 'eliminar', child: Text('Eliminar / Desactivar')),
                  ],
                ),
              ],
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.aspect_ratio_rounded, size: 16, color: AppColors.muted),
                  const SizedBox(width: 6),
                  Text(
                    '${lote.areaHa} ha',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.ink),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              if (lote.cultivoActivo != null)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.eco_rounded, size: 13, color: Color(0xFF2563EB)),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            lote.cultivoActivo!.variedad,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Text('Sin cultivo sembrado', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }

  void _showCreateLoteModal(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final idCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final ubiCtrl = TextEditingController();
    final areaCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Registrar Nuevo Lote',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: idCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Letra / Identificador (ej. A, B, C)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del Lote (ej. Lote El Cedro)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: ubiCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Ubicación (ej. Sector Norte)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: areaCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Área en Hectáreas (ej. 2.5)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Requerido';
                      final num = double.tryParse(v);
                      if (num == null || num <= 0) return 'Ingrese un valor numérico válido';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      if (formKey.currentState?.validate() ?? false) {
                        Navigator.pop(ctx);
                        final ok = await context.read<LoteController>().createLote(
                              identificador: idCtrl.text,
                              nombre: nameCtrl.text,
                              ubicacion: ubiCtrl.text,
                              areaHa: double.parse(areaCtrl.text),
                            );
                        if (mounted && ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Lote creado exitosamente')),
                          );
                        }
                      }
                    },
                    child: const Text('Guardar Lote', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditLoteModal(BuildContext context, LoteModel lote) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: lote.nombre);
    final ubiCtrl = TextEditingController(text: lote.ubicacion);
    final areaCtrl = TextEditingController(text: lote.areaHa.toString());
    String selectedEstado = lote.estado;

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
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Editar Lote ${lote.identificador}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Lote',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: ubiCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: areaCtrl,
                        enabled: lote.cultivoActivo == null,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Área en Hectáreas',
                          helperText: lote.cultivoActivo != null
                              ? 'El área no puede modificarse con cultivo activo'
                              : null,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedEstado,
                        decoration: const InputDecoration(
                          labelText: 'Estado del Lote',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'disponible', child: Text('Disponible')),
                          DropdownMenuItem(value: 'ocupado', child: Text('Ocupado')),
                          DropdownMenuItem(value: 'en_descanso', child: Text('En Descanso')),
                        ],
                        onChanged: (val) {
                          if (val != null) setModalState(() => selectedEstado = val);
                        },
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          if (formKey.currentState?.validate() ?? false) {
                            Navigator.pop(ctx);
                            final ok = await this.context.read<LoteController>().updateLote(
                                  lote.id,
                                  identificador: lote.identificador,
                                  nombre: nameCtrl.text.trim(),
                                  ubicacion: ubiCtrl.text.trim(),
                                  areaHa: double.tryParse(areaCtrl.text) ?? lote.areaHa,
                                  estado: selectedEstado,
                                );
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Lote actualizado exitosamente'
                                        : (this.context.read<LoteController>().errorMessage ?? 'Error al actualizar'),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Guardar Cambios', style: TextStyle(fontWeight: FontWeight.bold)),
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

  void _confirmDeleteLote(BuildContext context, LoteModel lote) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Eliminar / Desactivar Lote ${lote.identificador}'),
        content: const Text(
          'Si el lote tiene historial de cultivos pasados se pondrá en descanso; de lo contrario se eliminará definitivamente. ¿Deseas continuar?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await context.read<LoteController>().deleteLote(lote.id);
              if (mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'Operación realizada sobre el lote'
                          : (this.context.read<LoteController>().errorMessage ?? 'No se pudo eliminar el lote'),
                    ),
                  ),
                );
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showLoteDetalleModal(BuildContext context, LoteModel lote, bool isAdmin) async {
    final detalle = await context.read<LoteController>().getLoteDetalle(lote.id);
    if (!context.mounted || detalle == null) return;
    final historial = detalle['historial_cambios'] as List<dynamic>? ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.85,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Lote ${lote.identificador} — ${lote.nombre}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
            ),
            const SizedBox(height: 6),
            Text('Ubicación: ${lote.ubicacion} • Área: ${lote.areaHa} ha'),
            const Divider(height: 24),
            const Text(
              'Historial de Auditoría',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.ink),
            ),
            const SizedBox(height: 8),
            if (historial.isEmpty)
              const Text('Sin cambios de auditoría registrados.', style: TextStyle(color: AppColors.muted))
            else
              ...historial.map((h) {
                final item = h as Map<String, dynamic>;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_rounded, size: 18, color: AppColors.primaryDark),
                  title: Text('${item['accion'] ?? 'Edición'} (${item['usuario'] ?? 'Sistema'})'),
                  subtitle: Text('${item['fecha'] ?? ''}'),
                );
              }),
          ],
        ),
      ),
    );
  }
}
