import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sigvos/core/network/api_client.dart';
import 'package:sigvos/core/services/shorebird_service.dart';
import 'package:sigvos/core/storage/token_storage.dart';
import 'package:sigvos/core/theme/app_theme.dart';
import 'package:sigvos/features/auth/data/auth_repository.dart';
import 'package:sigvos/features/auth/state/auth_controller.dart';
import 'package:sigvos/features/dashboard/data/dashboard_repository.dart';
import 'package:sigvos/features/dashboard/presentation/dashboard_screen.dart';
import 'package:sigvos/features/dashboard/state/dashboard_controller.dart';
import 'package:sigvos/features/notificaciones/data/notificacion_repository.dart';
import 'package:sigvos/features/notificaciones/state/notificacion_controller.dart';

Future<void> _pumpAuthenticatedDashboard(
  WidgetTester tester, {
  required Size viewportSize,
  required bool emptyLists,
}) async {
  tester.view.physicalSize = viewportSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final mockHttp = MockClient((request) async {
    final path = request.url.path;
    if (path.endsWith('/auth/me')) {
      return http.Response(
        jsonEncode({
          'user': {
            'id': 1,
            'name': 'Sergio Admin',
            'email': 'sergio@correo.com',
            'role': 'administrador',
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.endsWith('/dashboard')) {
      return http.Response(
        jsonEncode({
          'estadisticas': {
            'total_lotes': 2,
            'cultivos_activos': 2,
            'actividades_pendientes': 3,
            'actividades_completadas': 1,
            'total_usuarios': 5,
            'total_trabajadores': 3,
          },
          'actividades_proximas': emptyLists
              ? []
              : [
                  {
                    'id': 2,
                    'nombre': 'Poda fitosanitaria de formación',
                    'tipo': 'Poda',
                    'fecha_programada': '2026-08-14',
                    'es_hoy': false,
                    'es_vencida': true,
                    'estado': 'pendiente',
                    'prioridad': 'alta',
                    'cultivo': 'CULT-260811-0208',
                    'lote': 'Lote A',
                    'asignado_a': 'Trabajador',
                  },
                  {
                    'id': 3,
                    'nombre': 'Fertilización foliar nitrogenada',
                    'tipo': 'Fertilización',
                    'fecha_programada': '2026-08-20',
                    'es_hoy': false,
                    'es_vencida': false,
                    'estado': 'pendiente',
                    'prioridad': 'media',
                    'cultivo': 'CULT-260811-0208',
                    'lote': 'Lote B',
                    'asignado_a': 'Didier',
                  },
                ],
          'cosechas_proximas': emptyLists
              ? []
              : [
                  {
                    'id': 3,
                    'codigo': 'CULT-261111-2827',
                    'cultivo': 'CULT-261111-2827 (Maíz Blanco)',
                    'lote': 'Lote A',
                    'variedad': 'Maíz Blanco',
                    'tipo_cultivo': 'Maíz',
                    'estado': 'sembrado',
                    'fecha_cosecha_estimada': '2027-03-06',
                    'dias_restantes': 93,
                  },
                  {
                    'id': 2,
                    'codigo': 'CULT-261025-0150',
                    'cultivo': 'CULT-261025-0150 (Dominico Hartón)',
                    'lote': 'Lote B',
                    'variedad': 'Dominico Hartón',
                    'tipo_cultivo': 'Plátano',
                    'estado': 'desarrollo',
                    'fecha_cosecha_estimada': '2027-03-25',
                    'dias_restantes': 112,
                  },
                ],
          'notificaciones_recientes': emptyLists
              ? []
              : [
                  {
                    'id': 13,
                    'titulo': 'Alerta: Fertilización vencida',
                    'mensaje': 'El cultivo CULT-261025-0150 (Lote B) requiere revisión.',
                    'tipo': 'fertilizacion',
                    'creado_en': '2026-12-03T14:32:39+00:00',
                  },
                ],
          'timestamp': '2026-12-03T15:23:00+00:00',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.endsWith('/notificaciones')) {
      return http.Response(
        jsonEncode({
          'no_leidas': emptyLists ? 0 : 6,
          'data': [],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    return http.Response('{}', 200, headers: {'content-type': 'application/json'});
  });

  final storage = InMemoryTokenStorage();
  await storage.write('test-token');
  late final AuthController authController;
  final apiClient = ApiClient(
    httpClient: mockHttp,
    tokenReader: () => authController.token,
  );

  final authRepo = AuthRepository(apiClient);
  final dashboardRepo = DashboardRepository(apiClient);
  final notificacionRepo = NotificacionRepository(apiClient);

  authController = AuthController(repository: authRepo, storage: storage);
  await authController.bootstrap();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(value: authController),
        ChangeNotifierProvider<DashboardController>.value(
          value: DashboardController(dashboardRepo),
        ),
        ChangeNotifierProvider<NotificacionController>.value(
          value: NotificacionController(notificacionRepo),
        ),
        ChangeNotifierProvider<ShorebirdService>.value(
          value: ShorebirdService(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(useGoogleFonts: false),
        home: const DashboardScreen(),
      ),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Dashboard renders cleanly at mobile 390x844 without overflows', (tester) async {
    await _pumpAuthenticatedDashboard(
      tester,
      viewportSize: const Size(390, 844),
      emptyLists: false,
    );

    expect(find.text('Hola, Sergio'), findsOneWidget);
    expect(find.text('Acciones rápidas'), findsOneWidget);
    expect(find.text('Resumen de la finca'), findsOneWidget);
    expect(find.text('Productores activos'), findsOneWidget);
    expect(find.text('Cultivos activos'), findsWidgets);
    expect(find.text('Lotes registrados'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard renders cleanly at desktop 1024x900 without overflows', (tester) async {
    await _pumpAuthenticatedDashboard(
      tester,
      viewportSize: const Size(1024, 900),
      emptyLists: false,
    );

    expect(find.text('Hola, Sergio'), findsOneWidget);
    expect(find.text('Resumen de la finca'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard renders empty states cleanly at 390x844', (tester) async {
    await _pumpAuthenticatedDashboard(
      tester,
      viewportSize: const Size(390, 844),
      emptyLists: true,
    );

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('No hay cultivos activos en este momento.'), findsOneWidget);
    expect(find.text('No hay labores pendientes programadas.'), findsOneWidget);
    expect(find.text('No tienes alertas pendientes por atender.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
