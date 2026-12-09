import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';

class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final String placeholder;
  final bool submitted;

  const PasswordTextField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.submitted = false,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscureText = true;
  String? _errorText;

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  String? _validatePassword(String password) {
    if (!widget.submitted) return null;

    if (password.isEmpty) {
      return 'A senha é obrigatória.';
    }
    if (password.length < 8) {
      return 'Deve ter no mínimo 8 caracteres.';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Deve conter pelo menos um número.';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Deve conter pelo menos uma letra maiúscula.';
    }
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Deve conter pelo menos um caractere especial.';
    }
    return null;
  }

  @override
  void didUpdateWidget(covariant PasswordTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Valida novamente se o botão "Salvar" foi pressionado (submitted mudou)
    if (widget.submitted != oldWidget.submitted && widget.submitted == true) {
      setState(() {
        _errorText = _validatePassword(widget.controller.text);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      onChanged: (value) {
        if (widget.submitted) {
          setState(() {
            _errorText = _validatePassword(value);
          });
        }
      },
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: AppSpacing.sm,
        ),
        hintText: widget.placeholder,
        hintStyle: const TextStyle(color: AppColors.textHint),
        errorText: _errorText,
        suffixIcon: IconButton(
          tooltip: _obscureText ? 'Mostrar senha' : 'Ocultar senha',
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: _obscureText ? AppColors.textHint : AppColors.brand,
            size: 18.86,
          ),
          onPressed: _togglePasswordVisibility,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.borderStrong, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.brand, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
      style: const TextStyle(height: 1.2),
    );
  }
}
