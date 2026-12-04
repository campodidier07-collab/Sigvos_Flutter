import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/ui_components.dart';
import '../data/cosecha_model.dart';
import '../state/cosecha_controller.dart';

class CosechasScreen extends StatefulWidget {
  const CosechasScreen({super.key});

  @override
  State<CosechasScreen> createState() => _CosechasScreenState();
}

class _CosechasScreenState extends State<CosechasScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CosechaController>().fetchCosechas();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cosechaCtrl = context.watch<CosechaController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Cosechas & Rendimiento',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar',
            onPressed: () => cosechaCtrl.fetchCosechas(refresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Registrar Cosecha',
            onPressed: () => _showRegistrarCosechaModal(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => cosechaCtrl.fetchCosechas(refresh: true),
        color: AppColors.forest,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Barra de Búsqueda ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar por variedad o lote...',
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              cosechaCtrl.setBusqueda('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: borderSideNone,
                    ),
                  ),
                  onSubmitted: (val) => cosechaCtrl.setBusqueda(val),
                ),
              ),
            ),

            // ── Resumen de Rendimiento (KPIs) ──────────────────────────────
            if (cosechaCtrl.resumen != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: _buildKpiRow(cosechaCtrl.resumen!),
                ),
              ),

            // ── Cultivos Listos para Cosecha ────────────────────────────────
            if (cosechaCtrl.cultivosListos.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: _buildCultivosListosCard(context, cosechaCtrl.cultivosListos),
                ),
              ),

            // ── Cabecera de Listado Histórico ──────────────────────────────
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'Historial de Cosechas Realizadas',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ),

            // ── Lista de Cosechas ───────────────────────────────────────────
            if (cosechaCtrl.isLoading && cosechaCtrl.cosechas.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const SigvosShimmerCard(height: 100),
                    childCount: 3,
                  ),
                ),
              )
            else if (cosechaCtrl.errorMessage != null && cosechaCtrl.cosechas.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: SigvosEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Error al sincronizar cosechas',
                      message: cosechaCtrl.errorMessage!,
                      actionLabel: 'Reintentar',
                      onAction: () => cosechaCtrl.fetchCosechas(refresh: true),
                    ),
                  ),
                ),
              )
            else if (cosechaCtrl.cosechas.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: SigvosEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'No hay cosechas registradas',
                      message: 'Las cosechas que registres aparecerán aquí con sus métricas de rendimiento y kilos obtenidos.',
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final cosecha = cosechaCtrl.cosechas[index];
                      return _buildCosechaCard(cosecha);
                    },
                    childCount: cosechaCtrl.cosechas.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva Cosecha'),
        onPressed: () => _showRegistrarCosechaModal(context),
      ),
    );
  }

  static const BorderSide borderSideNone = BorderSide.none;

  Widget _buildKpiRow(CosechasResumen resumen) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            title: 'Kg Totales',
            value: '${resumen.totalKgCosechados.toStringAsFixed(1)} kg',
            icon: Icons.scale_rounded,
            color: const Color(0xFF16A34A),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            title: 'Cosechas',
            value: '${resumen.totalCosechas}',
            icon: Icons.done_all_rounded,
            color: const Color(0xFF0284C7),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            title: 'Pendientes',
            value: '${resumen.cultivosPendientes}',
            icon: Icons.alarm_rounded,
            color: const Color(0xFFD97706),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildCultivosListosCard(BuildContext context, List<CultivoListo> listos) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.agriculture_rounded, color: Color(0xFFB45309), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${listos.length} Cultivo(s) Listo(s) para Cosechar',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...listos.map((c) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${c.variedad} (${c.codigo})',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          Text(
                            'Ubicación: ${c.loteNombre} • Est: ${c.fechaCosechaEstimada ?? 'No definida'}',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF78350F)),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        minimumSize: const Size(0, 30),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _showRegistrarCosechaModal(context, cultivoPreseleccionado: c),
                      child: const Text('Cosechar', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCosechaCard(CosechaModel cosecha) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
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
                      cosecha.variedad,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${cosecha.codigo} • ${cosecha.tipoCultivo}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: Text(
                  '${cosecha.cantidadCosechadaKg.toStringAsFixed(1)} Kg',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFF1F5F9)),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 14, color: Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text(
                '${cosecha.loteNombre} (${cosecha.loteAreaHa} Ha)',
                style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
              ),
              const Spacer(),
              const Icon(Icons.speed_rounded, size: 14, color: Color(0xFF0284C7)),
              const SizedBox(width: 4),
              Text(
                'Rend: ${cosecha.rendimientoKgHa.toStringAsFixed(1)} Kg/Ha',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0284C7)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text(
                'Cosechado: ${cosecha.fechaCosechaReal ?? 'Sin fecha'}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
              ),
            ],
          ),
          if (cosecha.observaciones != null && cosecha.observaciones!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Obs: ${cosecha.observaciones}',
                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showRegistrarCosechaModal(BuildContext context, {CultivoListo? cultivoPreseleccionado}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _RegistrarCosechaModal(
        cultivoPreseleccionado: cultivoPreseleccionado,
      ),
    );
  }
}

class _RegistrarCosechaModal extends StatefulWidget {
  const _RegistrarCosechaModal({this.cultivoPreseleccionado});

  final CultivoListo? cultivoPreseleccionado;

  @override
  State<_RegistrarCosechaModal> createState() => _RegistrarCosechaModalState();
}

class _RegistrarCosechaModalState extends State<_RegistrarCosechaModal> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  final _fechaController = TextEditingController();
  final _observacionesController = TextEditingController();

  int? _selectedCultivoId;
  String _estadoLote = 'disponible';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedCultivoId = widget.cultivoPreseleccionado?.id;
    final now = DateTime.now();
    _fechaController.text = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _fechaController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCultivoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe seleccionar el cultivo a cosechar')),
      );
      return;
    }

    setState(() => _submitting = true);

    final cosechaCtrl = context.read<CosechaController>();
    final cantKg = double.tryParse(_cantidadController.text.replaceAll(',', '.')) ?? 0.0;

    final success = await cosechaCtrl.registrarCosecha(
      idCultivo: _selectedCultivoId!,
      fechaCosechaReal: _fechaController.text,
      cantidadKg: cantKg,
      estadoSiguienteLote: _estadoLote,
      observaciones: _observacionesController.text.isNotEmpty ? _observacionesController.text : null,
    );

    setState(() => _submitting = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF16A34A),
            content: Text('¡Cosecha registrada con éxito! El lote ha sido actualizado.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text(cosechaCtrl.errorMessage ?? 'Error al registrar cosecha'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cosechaCtrl = context.watch<CosechaController>();
    final listos = cosechaCtrl.cultivosListos;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.agriculture_rounded, color: AppColors.forest, size: 24),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Registrar Nueva Cosecha',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Selector de Cultivo
              const Text('Cultivo a cosechar *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _selectedCultivoId,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                hint: const Text('Seleccione cultivo...'),
                items: listos.map((c) {
                  return DropdownMenuItem<int>(
                    value: c.id,
                    child: Text('${c.variedad} (${c.codigo}) - ${c.loteNombre}', overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                validator: (val) => val == null ? 'Seleccione un cultivo' : null,
                onChanged: (val) => setState(() => _selectedCultivoId = val),
              ),
              const SizedBox(height: 14),

              // Cantidad en Kg
              const Text('Cantidad Cosechada (Kg) *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _cantidadController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Ej. 2500.5',
                  suffixText: 'Kg',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Ingrese la cantidad cosechada';
                  final num = double.tryParse(val.replaceAll(',', '.'));
                  if (num == null || num <= 0) return 'Ingrese un valor numérico válido mayor a 0';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Fecha Real de Cosecha
              const Text('Fecha de Cosecha *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _fechaController,
                readOnly: true,
                decoration: InputDecoration(
                  suffixIcon: const Icon(Icons.calendar_today_rounded, size: 20),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    _fechaController.text =
                        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                  }
                },
              ),
              const SizedBox(height: 14),

              // Estado siguiente del lote
              const Text('Estado posterior del Lote *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _estadoLote,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: const [
                  DropdownMenuItem(value: 'disponible', child: Text('Disponible (Liberar lote)')),
                  DropdownMenuItem(value: 'mantenimiento', child: Text('Mantenimiento (Tratamiento de suelo)')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _estadoLote = val);
                },
              ),
              const SizedBox(height: 14),

              // Observaciones
              const Text('Observaciones / Notas de Calidad', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _observacionesController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Ej. Excelente calibre, humedad óptima...',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),

              // Botón Guardar
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Confirmar Registro de Cosecha', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
