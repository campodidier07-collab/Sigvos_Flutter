import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../landing/presentation/landing_screen.dart';
import '../state/auth_controller.dart';
import 'login_screen.dart';

/// Routes between public screens and protected admin views based on session state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return switch (auth.status) {
      AuthStatus.unknown => const Scaffold(
          backgroundColor: AppColors.forest,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.mint),
          ),
        ),
      AuthStatus.authenticated => const DashboardScreen(),
      AuthStatus.unauthenticated => const LandingScreen(),
    };
  }
}

/// Protects the `/admin` route.
class AdminRouteGuard extends StatelessWidget {
  const AdminRouteGuard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (auth.status == AuthStatus.authenticated) {
      return const DashboardScreen();
    }
    return const LoginScreen();
  }
}
