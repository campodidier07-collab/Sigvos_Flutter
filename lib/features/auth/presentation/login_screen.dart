import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons.dart';
import '../state/auth_controller.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/forgot_password_sheet.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _remember = true;
  bool _submitting = false;
  ApiException? _error;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      await context.read<AuthController>().login(
            email: _email.text,
            password: _password.text,
            remember: _remember,
          );
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.admin,
          (route) => false,
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _clearFieldError(String field) {
    if (_error?.fieldError(field) != null) setState(() => _error = null);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final error = _error;
    final hasFieldErrors = error != null && error.fieldErrors.isNotEmpty;

    return AuthShell(
      headline: 'El centro de control de tu',
      highlight: 'agronegocio',
      description:
          'Accede a tus datos, gestiona labores de campo y monitorea la rentabilidad de cada lote en tiempo real.',
      highlights: const [
        (icon: Icons.show_chart_rounded, title: 'Productividad', subtitle: 'Métricas exactas de cosecha'),
        (icon: Icons.spa_outlined, title: 'Trazabilidad', subtitle: 'Historial completo del lote'),
      ],
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthFormHeader(
                title: 'Bienvenido de vuelta',
                subtitle: 'Ingresa tus credenciales para acceder al panel',
              ),
              AuthTextField(
                key: const Key('login-email'),
                controller: _email,
                hint: 'Correo Electrónico',
                icon: Icons.mail_rounded,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email, AutofillHints.username],
                validator: AuthValidators.email,
                serverError: error?.fieldError('email'),
                enabled: !_submitting,
                maxLength: 255,
                onChanged: (_) => _clearFieldError('email'),
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              Focus(
                focusNode: _passwordFocus,
                skipTraversal: true,
                child: AuthTextField(
                  key: const Key('login-password'),
                  controller: _password,
                  hint: 'Contraseña',
                  icon: Icons.lock_rounded,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: AuthValidators.requiredPassword,
                  serverError: error?.fieldError('password'),
                  enabled: !_submitting,
                  onChanged: (_) => _clearFieldError('password'),
                  onFieldSubmitted: (_) => _submit(),
                ),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _remember,
                      onChanged: _submitting ? null : (v) => setState(() => _remember = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: _submitting ? null : () => setState(() => _remember = !_remember),
                      child: Text('Recordar mi sesión', style: t.bodySmall?.copyWith(fontSize: 13)),
                    ),
                  ),
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => ForgotPasswordSheet.show(context, initialEmail: _email.text),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      textStyle: t.labelMedium,
                    ),
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (error != null && !hasFieldErrors) FormErrorBanner(message: error.message),
              SubmitButton(
                key: const Key('login-submit'),
                label: 'Ingresar al Panel',
                loading: _submitting,
                onPressed: _submit,
              ),
              const OrDivider(),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('¿Aún no tienes una cuenta?', style: t.bodyMedium),
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.pushReplacementNamed(context, AppRoutes.register),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const Text('Regístrate como productor'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const BackHomeLink(),
            ],
          ),
        ),
      ),
    );
  }
}
