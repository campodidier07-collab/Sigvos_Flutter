import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sigvos/core/network/api_client.dart';
import 'package:sigvos/core/storage/token_storage.dart';
import 'package:sigvos/features/actividades/data/actividad_repository.dart';
import 'package:sigvos/features/actividades/state/actividad_controller.dart';
import 'package:sigvos/features/auth/data/auth_repository.dart';
import 'package:sigvos/features/auth/state/auth_controller.dart';
import 'package:sigvos/features/cosechas/data/cosecha_repository.dart';
import 'package:sigvos/features/cosechas/state/cosecha_controller.dart';
import 'package:sigvos/features/cultivos/data/cultivo_repository.dart';
import 'package:sigvos/features/cultivos/state/cultivo_controller.dart';
import 'package:sigvos/features/dashboard/data/dashboard_repository.dart';
import 'package:sigvos/features/dashboard/state/dashboard_controller.dart';
import 'package:sigvos/features/fotografias/data/foto_repository.dart';
import 'package:sigvos/features/fotografias/state/foto_controller.dart';
import 'package:sigvos/features/landing/data/landing_content.dart';
import 'package:sigvos/features/landing/data/landing_repository.dart';
import 'package:sigvos/features/landing/state/landing_controller.dart';
import 'package:sigvos/features/lotes/data/lote_repository.dart';
import 'package:sigvos/features/lotes/state/lote_controller.dart';
import 'package:sigvos/features/notificaciones/data/notificacion_repository.dart';
import 'package:sigvos/features/notificaciones/state/notificacion_controller.dart';
import 'package:sigvos/features/perfil/data/perfil_repository.dart';
import 'package:sigvos/features/perfil/state/perfil_controller.dart';
import 'package:sigvos/features/reportes/data/reporte_repository.dart';
import 'package:sigvos/features/reportes/state/reporte_controller.dart';
import 'package:sigvos/features/usuarios/data/usuario_repository.dart';
import 'package:sigvos/features/usuarios/state/usuario_controller.dart';
import 'package:sigvos/main.dart';

void main() {
  testWidgets('SIGVOS App navigates between Landing, Login and Register', (WidgetTester tester) async {
    final mockHttp = MockClient((request) async {
      return http.Response('{}', 200, headers: {'content-type': 'application/json'});
    });

    final storage = InMemoryTokenStorage();
    late final AuthController authController;
    final apiClient = ApiClient(
      httpClient: mockHttp,
      tokenReader: () => authController.token,
    );

    final authRepo = AuthRepository(apiClient);
    final landingRepo = LandingRepository(apiClient);
    final dashboardRepo = DashboardRepository(apiClient);
    final loteRepo = LoteRepository(apiClient);
    final cultivoRepo = CultivoRepository(apiClient);
    final actividadRepo = ActividadRepository(apiClient);
    final cosechaRepo = CosechaRepository(apiClient);
    final fotoRepo = FotoRepository(apiClient);
    final notificacionRepo = NotificacionRepository(apiClient);
    final usuarioRepo = UsuarioRepository(apiClient);
    final reporteRepo = ReporteRepository(apiClient);
    final perfilRepo = PerfilRepository(apiClient);

    authController = AuthController(repository: authRepo, storage: storage);
    final landingController = LandingController(landingRepo);
    final dashboardController = DashboardController(dashboardRepo);
    final loteController = LoteController(loteRepo);
    final cultivoController = CultivoController(cultivoRepo);
    final actividadController = ActividadController(actividadRepo);
    final cosechaController = CosechaController(cosechaRepo);
    final fotoController = FotoController(fotoRepo);
    final notificacionController = NotificacionController(notificacionRepo);
    final usuarioController = UsuarioController(usuarioRepo);
    final reporteController = ReporteController(reporteRepo);
    final perfilController = PerfilController(perfilRepo);

    await tester.pumpWidget(
      SigvosApp(
        apiClient: apiClient,
        tokenStorage: storage,
        authRepository: authRepo,
        landingRepository: landingRepo,
        dashboardRepository: dashboardRepo,
        loteRepository: loteRepo,
        cultivoRepository: cultivoRepo,
        actividadRepository: actividadRepo,
        cosechaRepository: cosechaRepo,
        fotoRepository: fotoRepo,
        notificacionRepository: notificacionRepo,
        usuarioRepository: usuarioRepo,
        reporteRepository: reporteRepo,
        perfilRepository: perfilRepo,
        authController: authController,
        landingController: landingController,
        dashboardController: dashboardController,
        loteController: loteController,
        cultivoController: cultivoController,
        actividadController: actividadController,
        cosechaController: cosechaController,
        fotoController: fotoController,
        notificacionController: notificacionController,
        usuarioController: usuarioController,
        reporteController: reporteController,
        perfilController: perfilController,
        useGoogleFonts: false,
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('ACCEDER'), findsWidgets);
    expect(find.textContaining('Gestión Inteligente de'), findsOneWidget);

    // Navigate to Login
    await tester.tap(find.text('ACCEDER').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Bienvenido de vuelta'), findsOneWidget);
    expect(find.byKey(const Key('login-email')), findsOneWidget);
    expect(find.byKey(const Key('login-password')), findsOneWidget);

    // Navigate to Register
    final registerLink = find.text('Regístrate como productor');
    await tester.ensureVisible(registerLink);
    await tester.pumpAndSettle();
    await tester.tap(registerLink);
    await tester.pumpAndSettle();

    expect(find.text('Crear Cuenta'), findsOneWidget);
    expect(find.byKey(const Key('register-name')), findsOneWidget);
    expect(find.byKey(const Key('register-email')), findsOneWidget);
  });

  testWidgets('SIGVOS App reacts to landing dynamic configuration', (WidgetTester tester) async {
    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/landing')) {
        return http.Response(
          jsonEncode({
            'announcement': {
              'message': 'Bienvenido a la cosecha de café',
              'level': 'info',
              'active': true,
            },
            'hero': {'slides': []},
            'about': {'stats': []},
            'benefits': {'cards': []},
            'roles': {'profiles': []},
            'cta': {'title': 'Comienza ahora', 'subtitle': '', 'button_text': 'Registrarme'},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{}', 200, headers: {'content-type': 'application/json'});
    });

    final storage = InMemoryTokenStorage();
    late final AuthController authController;
    final apiClient = ApiClient(
      httpClient: mockHttp,
      tokenReader: () => authController.token,
    );

    final authRepo = AuthRepository(apiClient);
    final landingRepo = LandingRepository(apiClient);
    final dashboardRepo = DashboardRepository(apiClient);
    final loteRepo = LoteRepository(apiClient);
    final cultivoRepo = CultivoRepository(apiClient);
    final actividadRepo = ActividadRepository(apiClient);
    final cosechaRepo = CosechaRepository(apiClient);
    final fotoRepo = FotoRepository(apiClient);
    final notificacionRepo = NotificacionRepository(apiClient);
    final usuarioRepo = UsuarioRepository(apiClient);
    final reporteRepo = ReporteRepository(apiClient);
    final perfilRepo = PerfilRepository(apiClient);

    authController = AuthController(repository: authRepo, storage: storage);
    final landingController = LandingController(landingRepo);
    final dashboardController = DashboardController(dashboardRepo);
    final loteController = LoteController(loteRepo);
    final cultivoController = CultivoController(cultivoRepo);
    final actividadController = ActividadController(actividadRepo);
    final cosechaController = CosechaController(cosechaRepo);
    final fotoController = FotoController(fotoRepo);
    final notificacionController = NotificacionController(notificacionRepo);
    final usuarioController = UsuarioController(usuarioRepo);
    final reporteController = ReporteController(reporteRepo);
    final perfilController = PerfilController(perfilRepo);

    // Setup an authenticated admin user
    await authController.bootstrap();

    await tester.pumpWidget(
      SigvosApp(
        apiClient: apiClient,
        tokenStorage: storage,
        authRepository: authRepo,
        landingRepository: landingRepo,
        dashboardRepository: dashboardRepo,
        loteRepository: loteRepo,
        cultivoRepository: cultivoRepo,
        actividadRepository: actividadRepo,
        cosechaRepository: cosechaRepo,
        fotoRepository: fotoRepo,
        notificacionRepository: notificacionRepo,
        usuarioRepository: usuarioRepo,
        reporteRepository: reporteRepo,
        perfilRepository: perfilRepo,
        authController: authController,
        landingController: landingController,
        dashboardController: dashboardController,
        loteController: loteController,
        cultivoController: cultivoController,
        actividadController: actividadController,
        cosechaController: cosechaController,
        fotoController: fotoController,
        notificacionController: notificacionController,
        usuarioController: usuarioController,
        reporteController: reporteController,
        perfilController: perfilController,
        useGoogleFonts: false,
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Update announcement via landingController directly or via Admin action
    await landingController.setAnnouncement(
      message: 'Alerta fitosanitaria: inspección requerida en lote 2',
      level: AnnouncementLevel.warning,
      active: true,
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The announcement banner is now reflected immediately on the Landing Screen
    expect(
      find.text('Alerta fitosanitaria: inspección requerida en lote 2'),
      findsOneWidget,
    );
  });
}
