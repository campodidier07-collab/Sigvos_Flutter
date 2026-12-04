import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/ui_components.dart';
import '../state/busqueda_controller.dart';

class BusquedaScreen extends StatefulWidget {
  const BusquedaScreen({super.key});

  @override
  State<BusquedaScreen> createState() => _BusquedaScreenState();
}

class _BusquedaScreenState extends State<BusquedaScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BusquedaController>().ejecutarBusqueda();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<BusquedaController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Búsqueda Global (HU DP-9)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_off_rounded),
            tooltip: 'Limpiar filtros',
            onPressed: () {
              _searchCtrl.clear();
              ctrl.limpiarFiltros();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Buscar por código, cultivo, variedad, labor o lote...',
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.primaryDark),
                      onPressed: () => ctrl.ejecutarBusqueda(q: _searchCtrl.text),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (val) => ctrl.ejecutarBusqueda(q: val),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildTipoChip('todos', 'Todo (${ctrl.totalResultados})', ctrl),
                      const SizedBox(width: 8),
                      _buildTipoChip('cultivos', 'Cultivos (${ctrl.cultivos.length})', ctrl),
                      const SizedBox(width: 8),
                      _buildTipoChip('actividades', 'Labores (${ctrl.actividades.length})', ctrl),
                      const SizedBox(width: 8),
                      _buildTipoChip('lotes', 'Lotes (${ctrl.lotes.length})', ctrl),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: _buildResults(ctrl),
          ),
        ],
      ),
    );
  }

  Widget _buildTipoChip(String key, String label, BusquedaController ctrl) {
    final selected = ctrl.tipo == key;
    return ChoiceChip(
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? Colors.white : AppColors.body,
      ),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: const Color(0xFFF1F5F9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? AppColors.primary : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      showCheckmark: false,
      onSelected: (_) => ctrl.ejecutarBusqueda(tipo: key, q: _searchCtrl.text),
    );
  }

  Widget _buildResults(BusquedaController ctrl) {
    if (ctrl.isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const SigvosShimmerCard(height: 90),
      );
    }

    if (ctrl.totalResultados == 0) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.manage_search_rounded,
            title: 'Sin resultados para esta búsqueda',
            message: 'Intenta con otro código, variedad, nombre de lote o descripción de labor.',
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (ctrl.cultivos.isNotEmpty && (ctrl.tipo == 'todos' || ctrl.tipo == 'cultivos')) ...[
          _buildSectionHeader('Cultivos (${ctrl.cultivos.length})', Icons.eco_rounded),
          const SizedBox(height: 8),
          ...ctrl.cultivos.map((c) {
            final lote = c['lote'] as Map<String, dynamic>?;
            final variedad = c['variedad'] as Map<String, dynamic>?;
            return SigvosCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.pushNamed(context, AppRoutes.cultivos),
              child: Row(
                children: [
                  const Icon(Icons.eco_rounded, color: Color(0xFF2563EB)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${c['codigo']} • ${variedad?['nombre'] ?? 'Variedad'}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.ink),
                        ),
                        Text(
                          'Lote: ${lote?['identificador'] ?? ''} - ${lote?['nombre'] ?? 'Sin lote'} • Siembra: ${c['fecha_siembra'] ?? 'N/A'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  SigvosBadge(
                    label: '${c['estado'] ?? 'sembrado'}',
                    color: const Color(0xFF2563EB),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
        if (ctrl.actividades.isNotEmpty && (ctrl.tipo == 'todos' || ctrl.tipo == 'actividades')) ...[
          _buildSectionHeader('Labores Agrícolas (${ctrl.actividades.length})', Icons.handyman_rounded),
          const SizedBox(height: 8),
          ...ctrl.actividades.map((a) {
            final tipoAct = a['tipo_actividad'] as Map<String, dynamic>?;
            final cultivo = a['cultivo'] as Map<String, dynamic>?;
            return SigvosCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.pushNamed(context, AppRoutes.actividades),
              child: Row(
                children: [
                  const Icon(Icons.handyman_rounded, color: AppColors.primaryDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${tipoAct?['nombre'] ?? 'Labor'}: ${a['descripcion'] ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.ink),
                        ),
                        Text(
                          'Cultivo: ${cultivo?['codigo'] ?? '—'} • Fecha: ${a['fecha_programada'] ?? 'N/A'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  SigvosBadge(
                    label: '${a['estado'] ?? 'pendiente'}',
                    color: a['estado'] == 'completada' ? const Color(0xFF10B981) : const Color(0xFFD97706),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
        if (ctrl.lotes.isNotEmpty && (ctrl.tipo == 'todos' || ctrl.tipo == 'lotes')) ...[
          _buildSectionHeader('Lotes Agrícolas (${ctrl.lotes.length})', Icons.grid_view_rounded),
          const SizedBox(height: 8),
          ...ctrl.lotes.map((l) {
            return SigvosCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.pushNamed(context, AppRoutes.lotes),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.mintSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${l['identificador'] ?? 'L'}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l['nombre'] ?? 'Lote'} (${l['area_ha']} ha)',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.ink),
                        ),
                        Text(
                          '${l['ubicacion'] ?? ''}',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  SigvosBadge(
                    label: '${l['estado'] ?? 'disponible'}',
                    color: const Color(0xFF10B981),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryDark),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.ink),
        ),
      ],
    );
  }
}

