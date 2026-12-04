import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons.dart';
import '../state/auth_controller.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _acceptTerms = true;
  bool _submitting = false;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _clearFieldError(String field) {
    if (_error?.fieldError(field) != null) setState(() => _error = null);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes aceptar los términos de uso para registrarte.'),
          backgroundColor: AppColors.forest,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await context.read<AuthController>().register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            passwordConfirmation: _confirmPassword.text,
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

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final error = _error;
    final hasFieldErrors = error != null && error.fieldErrors.isNotEmpty;

    return AuthShell(
      headline: 'Únete a la nueva era del',
      highlight: 'agro moderno',
      description:
          'Registra tu cuenta y comienza a gestionar cultivos, monitorear labores y maximizar la rentabilidad de tus lotes.',
      highlights: const [
        (icon: Icons.shield_rounded, title: 'Datos Seguros', subtitle: 'Información cifrada y respaldada'),
        (icon: Icons.groups_rounded, title: 'Multi-Rol', subtitle: 'Acceso para administradores y campo'),
      ],
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthFormHeader(
                title: 'Crear Cuenta',
                subtitle: 'Ingresa tus datos para registrarte como productor',
              ),
              AuthTextField(
                key: const Key('register-name'),
                controller: _name,
                hint: 'Nombre Completo',
                icon: Icons.person_rounded,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                validator: AuthValidators.name,
                serverError: error?.fieldError('name'),
                enabled: !_submitting,
                onChanged: (_) => _clearFieldError('name'),
                onFieldSubmitted: (_) => _emailFocus.requestFocus(),
              ),
              Focus(
                focusNode: _emailFocus,
                skipTraversal: true,
                child: AuthTextField(
                  key: const Key('register-email'),
                  controller: _email,
                  hint: 'Correo Electrónico',
                  icon: Icons.mail_rounded,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: AuthValidators.email,
                  serverError: error?.fieldError('email'),
                  enabled: !_submitting,
                  maxLength: 255,
                  onChanged: (_) => _clearFieldError('email'),
                  onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                ),
              ),
              Focus(
                focusNode: _passwordFocus,
                skipTraversal: true,
                child: AuthTextField(
                  key: const Key('register-password'),
                  controller: _password,
                  hint: 'Contraseña (mínimo 8 caracteres)',
                  icon: Icons.lock_rounded,
                  isPassword: true,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: AuthValidators.newPassword,
                  serverError: error?.fieldError('password'),
                  enabled: !_submitting,
                  onChanged: (_) => _clearFieldError('password'),
                  onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                ),
              ),
              Focus(
                focusNode: _confirmFocus,
                skipTraversal: true,
                child: AuthTextField(
                  key: const Key('register-confirm-password'),
                  controller: _confirmPassword,
                  hint: 'Confirmar Contraseña',
                  icon: Icons.lock_outline_rounded,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Confirma tu contraseña.';
                    if (v != _password.text) return 'Las contraseñas no coinciden.';
                    return null;
                  },
                  serverError: error?.fieldError('password_confirmation'),
                  enabled: !_submitting,
                  onChanged: (_) => _clearFieldError('password_confirmation'),
                  onFieldSubmitted: (_) => _submit(),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _acceptTerms,
                      onChanged: _submitting ? null : (v) => setState(() => _acceptTerms = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: _submitting ? null : () => setState(() => _acceptTerms = !_acceptTerms),
                      child: Text.rich(
                        TextSpan(children: [
                          const TextSpan(text: 'Acepto los '),
                          TextSpan(
                            text: 'Términos de Servicio',
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: ' y la '),
                          TextSpan(
                            text: 'Política de Privacidad',
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: ' de SIGVOS.'),
                        ]),
                        style: t.bodySmall?.copyWith(height: 1.4),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (error != null && !hasFieldErrors) FormErrorBanner(message: error.message),
              SubmitButton(
                key: const Key('register-submit'),
                label: 'Crear Cuenta en SIGVOS',
                loading: _submitting,
                onPressed: _submit,
              ),
              const OrDivider(),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('¿Ya tienes una cuenta?', style: t.bodyMedium),
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const Text('Inicia sesión'),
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
