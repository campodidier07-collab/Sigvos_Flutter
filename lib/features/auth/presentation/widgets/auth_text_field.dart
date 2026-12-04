import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Text field styled like the web inputs, with optional password toggle and
/// a server-side error (Laravel 422) that overrides local validation.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.validator,
    this.serverError,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onFieldSubmitted,
    this.onChanged,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final FormFieldValidator<String>? validator;
  final String? serverError;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final TextCapitalization textCapitalization;
  final int? maxLength;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: widget.controller,
        enabled: widget.enabled,
        obscureText: widget.isPassword && _obscure,
        enableSuggestions: !widget.isPassword,
        autocorrect: false,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        onFieldSubmitted: widget.onFieldSubmitted,
        onChanged: widget.onChanged,
        validator: widget.validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        inputFormatters: [
          if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength),
        ],
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: widget.hint,
          errorText: widget.serverError,
          errorMaxLines: 3,
          prefixIcon: Icon(widget.icon, size: 20),
          suffixIcon: widget.isPassword
              ? IconButton(
                  tooltip: _obscure ? 'Mostrar contraseña' : 'Ocultar contraseña',
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    size: 20,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// Client-side rules mirroring Breeze's server validation.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? email(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Ingresa tu correo electrónico.';
    if (value.length > 255 || !_email.hasMatch(value)) {
      return 'Ingresa un correo electrónico válido.';
    }
    return null;
  }

  static String? requiredPassword(String? v) =>
      (v == null || v.isEmpty) ? 'Ingresa tu contraseña.' : null;

  /// Breeze uses `Rules\Password::defaults()` → min 8 characters.
  static String? newPassword(String? v) {
    if (v == null || v.isEmpty) return 'Crea una contraseña.';
    if (v.length < 8) return 'La contraseña debe tener al menos 8 caracteres.';
    return null;
  }

  static String? name(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Ingresa tu nombre completo.';
    if (value.length < 3) return 'El nombre es demasiado corto.';
    if (value.length > 255) return 'El nombre es demasiado largo.';
    return null;
  }
}
