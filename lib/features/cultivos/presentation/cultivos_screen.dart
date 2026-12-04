import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sigvos_bottom_nav.dart';
import '../../../shared/widgets/ui_components.dart';
import '../../fotografias/presentation/galeria_screen.dart';
import '../data/cultivo_model.dart';
import '../state/cultivo_controller.dart';

class CultivosScreen extends StatefulWidget {
  const CultivosScreen({super.key});

  @override
  State<CultivosScreen> createState() => _CultivosScreenState();
}

class _CultivosScreenState extends State<CultivosScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CultivoController>().fetchCultivos();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cultivoCtrl = context.watch<CultivoController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Cultivos & Siembras',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar',
            onPressed: () => cultivoCtrl.fetchCultivos(refresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Nueva Siembra',
            onPressed: () => _showCreateSiembraModal(context),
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
                hintText: 'Buscar por código o variedad...',
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          cultivoCtrl.setBusqueda('');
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
              onSubmitted: (val) => cultivoCtrl.setBusqueda(val),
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
                  _buildFilterChip('todos', 'Todos', cultivoCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('sembrado', 'Sembrados (Activos)', cultivoCtrl),
                  const SizedBox(width: 8),
                  _buildFilterChip('cosechado', 'Cosechados', cultivoCtrl),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // ── Listado de Cultivos ───────────────────────────────────────────
          Expanded(
            child: _buildListContent(cultivoCtrl),
          ),
        ],
      ),
      bottomNavigationBar: const SigvosBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildFilterChip(String key, String label, CultivoController ctrl) {
    final isSelected = ctrl.estadoFiltro == key;
    return ChoiceChip(
      label: Text(label),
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

  Widget _buildListContent(CultivoController ctrl) {
    if (ctrl.isLoading && ctrl.cultivos.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const SigvosShimmerCard(height: 110),
      );
    }

    if (ctrl.status == CultivoStatus.error && ctrl.cultivos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Error al cargar cultivos',
            message: ctrl.errorMessage ?? 'No fue posible sincronizar el catálogo de cultivos.',
            actionLabel: 'Reintentar',
            onAction: () => ctrl.fetchCultivos(refresh: true),
          ),
        ),
      );
    }

    if (ctrl.cultivos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.eco_outlined,
            title: 'Sin cultivos registrados',
            message: 'No se encontraron cultivos sembrados ni cosechados con este criterio.',
            actionLabel: 'Sembrar Cultivo',
            onAction: () => _showCreateSiembraModal(context),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ctrl.fetchCultivos(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ctrl.cultivos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final cultivo = ctrl.cultivos[index];
          return _buildCultivoCard(cultivo);
        },
      ),
    );
  }

  Widget _buildCultivoCard(CultivoItem cultivo) {
    final isSembrado = cultivo.estaSembrado;

    return SigvosCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSembrado ? const Color(0xFFEFF6FF) : AppColors.mintSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isSembrado ? Icons.eco_rounded : Icons.agriculture_rounded,
                  color: isSembrado ? const Color(0xFF2563EB) : AppColors.primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cultivo.variedadNombre ?? 'Cultivo Agrícola',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${cultivo.codigo} • ${cultivo.loteNombre ?? 'Sin lote'}',
                      style: const TextStyle(fontSize: 12, color: AppColors.body),
                    ),
                  ],
                ),
              ),
              SigvosBadge(
                label: isSembrado ? 'Sembrado' : 'Cosechado',
                color: isSembrado ? const Color(0xFF2563EB) : const Color(0xFF059669),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.muted),
                onSelected: (val) {
                  if (val == 'eliminar') {
                    _confirmDeleteCultivo(context, cultivo);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'eliminar', child: Text('Eliminar Cultivo')),
                ],
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          Row(
            children: [
              const Icon(Icons.event_available_rounded, size: 14, color: AppColors.muted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Siembra: ${cultivo.fechaSiembra ?? 'N/A'}',
                  style: const TextStyle(fontSize: 12, color: AppColors.body),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryDark,
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 15),
                label: const Text('Evidencias', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => GaleriaScreen(idCultivo: cultivo.id)),
                  );
                },
              ),
              if (isSembrado)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    backgroundColor: AppColors.mintBg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                  label: const Text('Finalizar Cosecha', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  onPressed: () => _showFinalizarModal(context, cultivo),
                )
              else if (cultivo.cantidadCosechadaKg != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Cosechado: ${cultivo.cantidadCosechadaKg} kg',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCreateSiembraModal(BuildContext context) async {
    final ctrl = context.read<CultivoController>();
    final lotes = await ctrl.getLotesDisponibles();
    final tipos = await ctrl.getTiposCultivo();

    if (!context.mounted) return;

    if (lotes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay lotes disponibles para sembrar actualmente')),
      );
      return;
    }

    int? selectedLoteId = (lotes.first['id'] as num).toInt();
    int? selectedVariedadId;

    // Obtener la primera variedad si existe
    for (final tipo in tipos) {
      final variedades = tipo['variedades'] as List<dynamic>?;
      if (variedades != null && variedades.isNotEmpty) {
        selectedVariedadId = (variedades.first['id'] as num).toInt();
        break;
      }
    }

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Registrar Nueva Siembra',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: selectedLoteId,
                    decoration: const InputDecoration(labelText: 'Lote Disponible', border: OutlineInputBorder()),
                    items: lotes.map((lote) {
                      return DropdownMenuItem<int>(
                        value: (lote['id'] as num).toInt(),
                        child: Text('${lote['identificador']} - ${lote['nombre']} (${lote['area_ha']} ha)'),
                      );
                    }).toList(),
                    onChanged: (val) => setModalState(() => selectedLoteId = val),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedVariedadId,
                    decoration: const InputDecoration(labelText: 'Variedad a Sembrar', border: OutlineInputBorder()),
                    items: tipos.expand((tipo) {
                      final vars = tipo['variedades'] as List<dynamic>? ?? [];
                      return vars.map((v) => DropdownMenuItem<int>(
                            value: (v['id'] as num).toInt(),
                            child: Text('${v['nombre']} (${tipo['nombre']})'),
                          ));
                    }).toList(),
                    onChanged: (val) => setModalState(() => selectedVariedadId = val),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: fechaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Fecha de Siembra (AAAA-MM-DD)',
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
                      if (selectedLoteId != null && selectedVariedadId != null) {
                        Navigator.pop(ctx);
                        final ok = await ctrl.createCultivo(
                          idLote: selectedLoteId!,
                          idVariedad: selectedVariedadId!,
                          fechaSiembra: fechaCtrl.text,
                        );
                        if (mounted && ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Siembra registrada con éxito')),
                          );
                        }
                      }
                    },
                    child: const Text('Iniciar Siembra', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showFinalizarModal(BuildContext context, CultivoItem cultivo) {
    final cantidadCtrl = TextEditingController();
    final fechaCtrl = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Finalizar Cosecha: ${cultivo.codigo}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: fechaCtrl,
                decoration: const InputDecoration(labelText: 'Fecha de Cosecha Real (AAAA-MM-DD)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cantidadCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Cantidad Cosechada (Kg)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () async {
                final kg = double.tryParse(cantidadCtrl.text);
                if (kg != null && kg >= 0) {
                  Navigator.pop(ctx);
                  final ok = await context.read<CultivoController>().finalizarCultivo(
                        idCultivo: cultivo.id,
                        fechaCosechaReal: fechaCtrl.text,
                        cantidadKg: kg,
                      );
                  if (mounted && ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cosecha finalizada y registrada correctamente')),
                    );
                  }
                }
              },
              child: const Text('Registrar Cosecha'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteCultivo(BuildContext context, CultivoItem cultivo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Eliminar Cultivo ${cultivo.codigo}'),
        content: const Text(
          'Esta acción eliminará el registro del cultivo y liberará el lote si se encontraba ocupado. ¿Deseas continuar?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await context.read<CultivoController>().deleteCultivo(cultivo.id);
              if (mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(ok ? 'Cultivo eliminado' : 'Error al eliminar el cultivo'),
                  ),
                );
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
