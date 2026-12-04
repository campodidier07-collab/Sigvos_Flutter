import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_routes.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/actividades/data/actividad_repository.dart';
import 'features/actividades/presentation/actividades_screen.dart';
import 'features/actividades/state/actividad_controller.dart';
import 'features/asignaciones/data/asignacion_repository.dart';
import 'features/asignaciones/presentation/asignaciones_screen.dart';
import 'features/asignaciones/state/asignacion_controller.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_gate.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/auth/state/auth_controller.dart';
import 'features/busqueda/data/busqueda_repository.dart';
import 'features/busqueda/presentation/busqueda_screen.dart';
import 'features/busqueda/state/busqueda_controller.dart';
import 'features/cosechas/data/cosecha_repository.dart';
import 'features/cosechas/presentation/cosechas_screen.dart';
import 'features/cosechas/state/cosecha_controller.dart';
import 'features/cultivos/data/cultivo_repository.dart';
import 'features/cultivos/presentation/cultivos_screen.dart';
import 'features/cultivos/state/cultivo_controller.dart';
import 'features/dashboard/data/dashboard_repository.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/dashboard/state/dashboard_controller.dart';
import 'features/fotografias/data/foto_repository.dart';
import 'features/fotografias/presentation/galeria_screen.dart';
import 'features/fotografias/state/foto_controller.dart';
import 'features/landing/data/landing_repository.dart';
import 'features/landing/presentation/landing_screen.dart';
import 'features/landing/state/landing_controller.dart';
import 'features/lotes/data/lote_repository.dart';
import 'features/lotes/presentation/lotes_screen.dart';
import 'features/lotes/state/lote_controller.dart';
import 'features/notificaciones/data/notificacion_repository.dart';
import 'features/notificaciones/presentation/notificaciones_screen.dart';
import 'features/notificaciones/state/notificacion_controller.dart';
import 'features/perfil/data/perfil_repository.dart';
import 'features/perfil/presentation/perfil_screen.dart';
import 'features/perfil/state/perfil_controller.dart';
import 'core/services/shorebird_service.dart';
import 'features/reportes/data/reporte_repository.dart';
import 'features/reportes/presentation/reportes_screen.dart';
import 'features/reportes/state/reporte_controller.dart';
import 'features/usuarios/data/usuario_repository.dart';
import 'features/usuarios/presentation/usuarios_screen.dart';
import 'features/usuarios/state/usuario_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final shorebirdService = ShorebirdService();
  await shorebirdService.init();

  final tokenStorage = SecureTokenStorage();
  late final ApiClient apiClient;
  late final AuthController authController;

  apiClient = ApiClient(
    tokenReader: () => authController.token,
    onUnauthorized: () => authController.handleUnauthorized(),
  );

  final authRepository = AuthRepository(apiClient);
  final landingRepository = LandingRepository(apiClient);
  final dashboardRepository = DashboardRepository(apiClient);
  final loteRepository = LoteRepository(apiClient);
  final cultivoRepository = CultivoRepository(apiClient);
  final actividadRepository = ActividadRepository(apiClient);
  final cosechaRepository = CosechaRepository(apiClient);
  final fotoRepository = FotoRepository(apiClient);
  final notificacionRepository = NotificacionRepository(apiClient);
  final usuarioRepository = UsuarioRepository(apiClient);
  final reporteRepository = ReporteRepository(apiClient);
  final perfilRepository = PerfilRepository(apiClient);
  final asignacionRepository = AsignacionRepository(apiClient);
  final busquedaRepository = BusquedaRepository(apiClient);

  authController = AuthController(
    repository: authRepository,
    storage: tokenStorage,
  );

  final landingController = LandingController(landingRepository);
  final dashboardController = DashboardController(dashboardRepository);
  final loteController = LoteController(loteRepository);
  final cultivoController = CultivoController(cultivoRepository);
  final actividadController = ActividadController(actividadRepository);
  final cosechaController = CosechaController(cosechaRepository);
  final fotoController = FotoController(fotoRepository);
  final notificacionController = NotificacionController(notificacionRepository);
  final usuarioController = UsuarioController(usuarioRepository);
  final reporteController = ReporteController(reporteRepository);
  final perfilController = PerfilController(perfilRepository);
  final asignacionController = AsignacionController(asignacionRepository);
  final busquedaController = BusquedaController(busquedaRepository);

  // Intentar restaurar sesión persistida (Sanctum bearer token)
  await authController.bootstrap();

  runApp(
    SigvosApp(
      apiClient: apiClient,
      tokenStorage: tokenStorage,
      authRepository: authRepository,
      landingRepository: landingRepository,
      dashboardRepository: dashboardRepository,
      loteRepository: loteRepository,
      cultivoRepository: cultivoRepository,
      actividadRepository: actividadRepository,
      cosechaRepository: cosechaRepository,
      fotoRepository: fotoRepository,
      notificacionRepository: notificacionRepository,
      usuarioRepository: usuarioRepository,
      reporteRepository: reporteRepository,
      perfilRepository: perfilRepository,
      asignacionRepository: asignacionRepository,
      busquedaRepository: busquedaRepository,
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
      asignacionController: asignacionController,
      busquedaController: busquedaController,
      shorebirdService: shorebirdService,
    ),
  );
}

class SigvosApp extends StatelessWidget {
  const SigvosApp({
    super.key,
    required this.apiClient,
    required this.tokenStorage,
    required this.authRepository,
    required this.landingRepository,
    required this.dashboardRepository,
    required this.loteRepository,
    required this.cultivoRepository,
    required this.actividadRepository,
    required this.cosechaRepository,
    required this.fotoRepository,
    required this.notificacionRepository,
    required this.usuarioRepository,
    required this.reporteRepository,
    required this.perfilRepository,
    required this.authController,
    required this.landingController,
    required this.dashboardController,
    required this.loteController,
    required this.cultivoController,
    required this.actividadController,
    required this.cosechaController,
    required this.fotoController,
    required this.notificacionController,
    required this.usuarioController,
    required this.reporteController,
    required this.perfilController,
    this.asignacionRepository,
    this.busquedaRepository,
    this.asignacionController,
    this.busquedaController,
    this.shorebirdService,
    this.useGoogleFonts = true,
  });

  final ApiClient apiClient;
  final TokenStorage tokenStorage;
  final AuthRepository authRepository;
  final LandingRepository landingRepository;
  final DashboardRepository dashboardRepository;
  final LoteRepository loteRepository;
  final CultivoRepository cultivoRepository;
  final ActividadRepository actividadRepository;
  final CosechaRepository cosechaRepository;
  final FotoRepository fotoRepository;
  final NotificacionRepository notificacionRepository;
  final UsuarioRepository usuarioRepository;
  final ReporteRepository reporteRepository;
  final PerfilRepository perfilRepository;
  final AsignacionRepository? asignacionRepository;
  final BusquedaRepository? busquedaRepository;
  final AuthController authController;
  final LandingController landingController;
  final DashboardController dashboardController;
  final LoteController loteController;
  final CultivoController cultivoController;
  final ActividadController actividadController;
  final CosechaController cosechaController;
  final FotoController fotoController;
  final NotificacionController notificacionController;
  final UsuarioController usuarioController;
  final ReporteController reporteController;
  final PerfilController perfilController;
  final AsignacionController? asignacionController;
  final BusquedaController? busquedaController;
  final ShorebirdService? shorebirdService;
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    final resolvedAsignacionRepo = asignacionRepository ?? AsignacionRepository(apiClient);
    final resolvedBusquedaRepo = busquedaRepository ?? BusquedaRepository(apiClient);
    final resolvedAsignacionCtrl = asignacionController ?? AsignacionController(resolvedAsignacionRepo);
    final resolvedBusquedaCtrl = busquedaController ?? BusquedaController(resolvedBusquedaRepo);

    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<TokenStorage>.value(value: tokenStorage),
        Provider<AuthRepository>.value(value: authRepository),
        Provider<LandingRepository>.value(value: landingRepository),
        Provider<DashboardRepository>.value(value: dashboardRepository),
        Provider<LoteRepository>.value(value: loteRepository),
        Provider<CultivoRepository>.value(value: cultivoRepository),
        Provider<ActividadRepository>.value(value: actividadRepository),
        Provider<CosechaRepository>.value(value: cosechaRepository),
        Provider<FotoRepository>.value(value: fotoRepository),
        Provider<NotificacionRepository>.value(value: notificacionRepository),
        Provider<UsuarioRepository>.value(value: usuarioRepository),
        Provider<ReporteRepository>.value(value: reporteRepository),
        Provider<PerfilRepository>.value(value: perfilRepository),
        Provider<AsignacionRepository>.value(value: resolvedAsignacionRepo),
        Provider<BusquedaRepository>.value(value: resolvedBusquedaRepo),
        ChangeNotifierProvider<AuthController>.value(value: authController),
        ChangeNotifierProvider<LandingController>.value(value: landingController),
        ChangeNotifierProvider<DashboardController>.value(value: dashboardController),
        ChangeNotifierProvider<LoteController>.value(value: loteController),
        ChangeNotifierProvider<CultivoController>.value(value: cultivoController),
        ChangeNotifierProvider<ActividadController>.value(value: actividadController),
        ChangeNotifierProvider<CosechaController>.value(value: cosechaController),
        ChangeNotifierProvider<FotoController>.value(value: fotoController),
        ChangeNotifierProvider<NotificacionController>.value(value: notificacionController),
        ChangeNotifierProvider<UsuarioController>.value(value: usuarioController),
        ChangeNotifierProvider<ReporteController>.value(value: reporteController),
        ChangeNotifierProvider<PerfilController>.value(value: perfilController),
        ChangeNotifierProvider<AsignacionController>.value(value: resolvedAsignacionCtrl),
        ChangeNotifierProvider<BusquedaController>.value(value: resolvedBusquedaCtrl),
        ChangeNotifierProvider<ShorebirdService>.value(value: shorebirdService ?? ShorebirdService()),
      ],
      child: MaterialApp(
        title: 'SIGVOS - Gestión Inteligente de Cultivos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(useGoogleFonts: useGoogleFonts),
        initialRoute: AppRoutes.landing,
        routes: {
          AppRoutes.landing: (_) => const LandingScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.admin: (_) => const AdminRouteGuard(),
          AppRoutes.dashboard: (_) => const DashboardScreen(),
          AppRoutes.lotes: (_) => const LotesScreen(),
          AppRoutes.cultivos: (_) => const CultivosScreen(),
          AppRoutes.actividades: (_) => const ActividadesScreen(),
          AppRoutes.cosechas: (_) => const CosechasScreen(),
          AppRoutes.fotografias: (_) => const GaleriaScreen(),
          AppRoutes.notificaciones: (_) => const NotificacionesScreen(),
          AppRoutes.usuarios: (_) => const UsuariosScreen(),
          AppRoutes.reportes: (_) => const ReportesScreen(),
          AppRoutes.perfil: (_) => const PerfilScreen(),
          AppRoutes.asignaciones: (_) => const AsignacionesScreen(),
          AppRoutes.busqueda: (_) => const BusquedaScreen(),
        },
      ),
    );
  }
}
