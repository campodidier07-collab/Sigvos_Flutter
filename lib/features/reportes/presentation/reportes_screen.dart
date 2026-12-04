import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sigvos_bottom_nav.dart';
import '../../../shared/widgets/ui_components.dart';
import '../data/reporte_model.dart';
import '../state/reporte_controller.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReporteController>().fetchReportes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final repCtrl = context.watch<ReporteController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Analíticas & Rendimiento',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar analíticas',
            onPressed: () => repCtrl.fetchReportes(refresh: true),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => repCtrl.fetchReportes(refresh: true),
        color: AppColors.forest,
        child: _buildBody(context, repCtrl),
      ),
      bottomNavigationBar: const SigvosBottomNavBar(currentIndex: 4),
    );
  }

  Widget _buildBody(BuildContext context, ReporteController repCtrl) {
    if (repCtrl.isLoading && repCtrl.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SigvosShimmerCard(height: 200, borderRadius: 16),
          SizedBox(height: 16),
          SigvosShimmerCard(height: 160, borderRadius: 16),
          SizedBox(height: 16),
          SigvosShimmerCard(height: 160, borderRadius: 16),
        ],
      );
    }

    if (repCtrl.errorMessage != null && repCtrl.data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SigvosEmptyState(
            icon: Icons.analytics_outlined,
            title: 'Error al generar métricas',
            message: repCtrl.errorMessage!,
            actionLabel: 'Reintentar',
            onAction: () => repCtrl.fetchReportes(refresh: true),
          ),
        ),
      );
    }

    final data = repCtrl.data;
    if (data == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── 1. KPIs Ejecutivos ──────────────────────────────────────────────
        _buildExecutiveKpis(data.resumen),
        const SizedBox(height: 20),

        // ── 2. Rendimiento por Variedad (Barras) ────────────────────────────
        _buildVariedadPerformanceCard(data.rendimientoPorVariedad),
        const SizedBox(height: 20),

        // ── 3. Cumplimiento de Labores (30 días) ────────────────────────────
        _buildLaboresComplianceCard(data.labores30Dias),
        const SizedBox(height: 20),

        // ── 4. Estado de los Cultivos ───────────────────────────────────────
        _buildCultivosEstadoCard(data.cultivosPorEstado),
        const SizedBox(height: 20),

        // ── 5. Ocupación de Suelos & Hectáreas ──────────────────────────────
        _buildSueloOcupacionCard(data.sueloLotes),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildExecutiveKpis(ReporteResumen resumen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Métricas Principales de la Finca',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildKpiTile(
                title: 'Total Cosechado',
                value: '${resumen.totalKgCosechados.toStringAsFixed(1)} Kg',
                subtitle: 'Rendimiento general',
                icon: Icons.scale_rounded,
                color: const Color(0xFF16A34A),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKpiTile(
                title: 'Cumplimiento',
                value: '${resumen.tasaCumplimientoLabores.toStringAsFixed(1)}%',
                subtitle: 'Labores ejecutadas',
                icon: Icons.task_alt_rounded,
                color: const Color(0xFF0284C7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildKpiTile(
                title: 'Uso de Suelo',
                value: '${resumen.porcentajeUsoSuelo.toStringAsFixed(1)}%',
                subtitle: 'Hectáreas cultivadas',
                icon: Icons.landscape_rounded,
                color: const Color(0xFFD97706),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKpiTile(
                title: 'Ciclos de Cultivo',
                value: '${resumen.totalCultivosHistoricos}',
                subtitle: 'Registrados en total',
                icon: Icons.eco_rounded,
                color: const Color(0xFF7C3AED),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiTile({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x04000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  Widget _buildVariedadPerformanceCard(List<RendimientoVariedad> variedades) {
    final maxKg = variedades.isNotEmpty
        ? variedades.map((v) => v.totalKg).reduce((a, b) => a > b ? a : b)
        : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.leaderboard_rounded, color: Color(0xFF16A34A), size: 20),
              SizedBox(width: 8),
              Text(
                'Rendimiento por Variedad (Kg)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (variedades.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('Sin cosechas registradas aún para graficar.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              ),
            )
          else
            ...variedades.map((v) {
              final ratio = maxKg > 0 ? (v.totalKg / maxKg).clamp(0.0, 1.0) : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(v.variedad, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        Text('${v.totalKg.toStringAsFixed(1)} Kg',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22C55E)),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildLaboresComplianceCard(LaboresResumen labores) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_turned_in_rounded, color: Color(0xFF0284C7), size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Labores Agrícolas (Últimos 30 Días)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${labores.tasaCumplimiento.toStringAsFixed(1)}% Éxito',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildLaborStatusColumn(
                  title: 'Completadas',
                  count: labores.completadas,
                  color: const Color(0xFF16A34A),
                ),
              ),
              Expanded(
                child: _buildLaborStatusColumn(
                  title: 'Pendientes',
                  count: labores.pendientes,
                  color: const Color(0xFFD97706),
                ),
              ),
              Expanded(
                child: _buildLaborStatusColumn(
                  title: 'Canceladas',
                  count: labores.canceladas,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLaborStatusColumn({required String title, required int count, required Color color}) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
      ],
    );
  }

  Widget _buildCultivosEstadoCard(Map<String, int> estados) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.pie_chart_rounded, color: Color(0xFFD97706), size: 20),
              SizedBox(width: 8),
              Text(
                'Distribución de Ciclos de Cultivo',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _buildStatusPill('Sembrado', estados['sembrado'] ?? 0, const Color(0xFF3B82F6))),
              const SizedBox(width: 8),
              Expanded(child: _buildStatusPill('Creciendo', estados['creciendo'] ?? 0, const Color(0xFF10B981))),
              const SizedBox(width: 8),
              Expanded(child: _buildStatusPill('Cosechado', estados['cosechado'] ?? 0, const Color(0xFFD97706))),
              const SizedBox(width: 8),
              Expanded(child: _buildStatusPill('Perdido', estados['perdido'] ?? 0, const Color(0xFFEF4444))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        children: [
          Text('$count', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSueloOcupacionCard(SueloLotesResumen suelo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.terrain_rounded, color: Color(0xFF0F766E), size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Aprovechamiento de Suelo',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ),
              Text(
                '${suelo.porcentajeUso.toStringAsFixed(1)}% ocupado',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F766E)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (suelo.porcentajeUso / 100.0).clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0D9488)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${suelo.hectareasEnUso.toStringAsFixed(1)} Ha en producción',
                style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
              ),
              Text(
                '${suelo.hectareasTotales.toStringAsFixed(1)} Ha totales (${suelo.totalLotes} lotes)',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
