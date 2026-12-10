import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';
import 'package:roka_moka_app/domain/providers/user_provider.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';

import '../../domain/services/user_service.dart';
import '../controllers/home_controller.dart';
import '../widgets/snack_bar_aceita.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupScreen> {
  bool _obscureTextPassword = true;
  bool _obscureTextConfirmPassword = true;

  // Controladores dos campos
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final UserService _userService = UserService();

  // Mensagens de erro
  String? _firstNameError;
  String? _lastNameError;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  final Color _errorBorderColor = AppColors.error;
  final Color _focusedBorderColor = AppColors.brand;
  bool _submitted = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Validações -----------------------
  String? _validateFirstName(String value) {
    final namePattern = RegExp(
      r'^[A-ZÁÉÍÓÚÂÊÎÔÛÃÕÇ][a-zA-ZáéíóúâêîôûãõçÁÉÍÓÚÂÊÎÔÛÃÕÇ]*$',
    );

    if (!_submitted) return null;

    if (value.trim().isEmpty) {
      return 'O nome é obrigatório.';
    }

    if (!namePattern.hasMatch(value.trim())) {
      return 'Nome inválido - deve começar com letra maiúscula e conter apenas letras.';
    }

    return null;
  }

  String? _validateLastName(String value) {
    final namePattern = RegExp(
      r'^[A-ZÁÉÍÓÚÂÊÎÔÛÃÕÇ][a-zA-ZáéíóúâêîôûãõçÁÉÍÓÚÂÊÎÔÛÃÕÇ]*$',
    );

    if (!_submitted) return null;

    if (value.trim().isEmpty) {
      return 'O sobrenome é obrigatório.';
    }

    if (!namePattern.hasMatch(value.trim())) {
      return 'Sobrenome inválido - deve começar com letra maiúscula e conter apenas letras.';
    }

    return null;
  }

  String? _validateName(String name) {
    final trimmedName = name.trim();
    final validPattern = RegExp(r'^[a-zA-Z0-9_-]+$');
    if (_submitted && trimmedName.isEmpty) {
      return 'O nome de usuário é obrigatório.';
    }
    if (_submitted && !validPattern.hasMatch(trimmedName)) {
      return 'Apenas letras, números, hífen e underline são permitidos.';
    }
    return null;
  }

  String? _validateEmail(String email) {
    final trimmedEmail = email.trim();
    if (_submitted) {
      if (trimmedEmail.isEmpty) {
        return 'O email é obrigatório.';
      }
      if (!RegExp(
        r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$',
      ).hasMatch(trimmedEmail)) {
        return 'Insira um email válido.';
      }
    }
    return null;
  }

  String? _validatePassword(String password) {
    if (_submitted) {
      if (password.isEmpty) return 'A senha é obrigatória.';
      if (password.length < 8) return 'Deve ter no mínimo 8 caracteres.';
      if (!password.contains(RegExp(r'[0-9]'))) {
        return 'Deve conter pelo menos um número.';
      }
      if (!password.contains(RegExp(r'[A-Z]'))) {
        return 'Deve conter uma letra maiúscula.';
      }
      if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
        return 'Deve conter um caractere especial.';
      }
    }
    return null;
  }

  String? _validateConfirmPassword(String confirmPassword) {
    if (_submitted) {
      if (confirmPassword.isEmpty) return 'Confirme sua senha.';
      if (confirmPassword != _passwordController.text) {
        return 'As senhas não coincidem.';
      }
    }
    return null;
  }

  // Valida e cria conta -----------------
  void _validateAndCreateAccount() async {
    setState(() {
      _submitted = true;
      _firstNameError = _validateFirstName(_firstNameController.text);
      _lastNameError = _validateLastName(_lastNameController.text);
      _nameError = _validateName(_nameController.text);
      _emailError = _validateEmail(_emailController.text);
      _passwordError = _validatePassword(_passwordController.text);
      _confirmPasswordError = _validateConfirmPassword(
        _confirmPasswordController.text,
      );
    });

    if ([
      _firstNameError,
      _lastNameError,
      _nameError,
      _emailError,
      _passwordError,
      _confirmPasswordError,
    ].any((e) => e != null)) {
      return;
    }

    try {
      await _userService.createUser(
        _emailController.text.trim(),
        _passwordController.text,
        _nameController.text.trim(),
        _firstNameController.text.trim(),
        _lastNameController.text.trim(),
      );
      if (!mounted) return;

      context.read<UserProvider>().setRole(UserRole.comum);

      final snackBar = const SnackBarAceita(
        titulo: "Seja bem vindo!",
        subtitulo: "Usuário criado com sucesso.",
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeController()),
      );
    } catch (e) {
      if (!mounted) return;
      if (kDebugMode) {
        final snackBar = SnackBarRejeitada(
          titulo: friendlyErrorMessage(e),
          subtitulo: "Tente novamente!",
        ).buildSnackBar(context);
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    }
  }

  // Widget ------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              'lib/presentation/assets/images/backgroundSignup.png',
              fit: BoxFit.cover,
              height: MediaQuery.of(context).size.height * 0.35,
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            child: IconButton(
                              tooltip: 'Voltar',
                              icon: const Icon(
                                Icons.arrow_back,
                                color: AppColors.textOnBrand,
                                size: 30,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.20,
                                ),
                                Expanded(
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(
                                      AppSpacing.lg,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(AppRadius.md),
                                        topRight: Radius.circular(AppRadius.md),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 10),
                                        Text(
                                          'Cadastre-se',
                                          style: GoogleFonts.poppins(
                                            fontSize: AppFontSize.display,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.brand,
                                          ),
                                        ),
                                        Text(
                                          'Crie sua conta.',
                                          style: GoogleFonts.poppins(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                            fontSize: AppFontSize.xxl,
                                          ),
                                        ),
                                        const SizedBox(height: 30),

                                        // Nome
                                        _buildTextField(
                                          controller: _firstNameController,
                                          label: 'Nome',
                                          keyboardType: TextInputType.name,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          autofillHints: const [
                                            AutofillHints.givenName,
                                          ],
                                          icon: Icons.badge_outlined,
                                          error: _firstNameError,
                                          validator: _validateFirstName,
                                          onErrorChanged:
                                              (e) => _firstNameError = e,
                                        ),
                                        const SizedBox(height: AppSpacing.md),

                                        // Sobrenome
                                        _buildTextField(
                                          controller: _lastNameController,
                                          label: 'Sobrenome',
                                          keyboardType: TextInputType.name,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          autofillHints: const [
                                            AutofillHints.familyName,
                                          ],
                                          icon: Icons.person_outline,
                                          error: _lastNameError,
                                          validator: _validateLastName,
                                          onErrorChanged:
                                              (e) => _lastNameError = e,
                                        ),
                                        const SizedBox(height: AppSpacing.md),

                                        // Usuário
                                        _buildTextField(
                                          controller: _nameController,
                                          label: 'Usuário',
                                          autofillHints: const [
                                            AutofillHints.newUsername,
                                          ],
                                          icon: Icons.account_circle_outlined,
                                          error: _nameError,
                                          validator: _validateName,
                                          onErrorChanged: (e) => _nameError = e,
                                        ),
                                        const SizedBox(height: AppSpacing.md),

                                        // Email
                                        _buildTextField(
                                          controller: _emailController,
                                          label: 'Email',
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          autofillHints: const [
                                            AutofillHints.email,
                                          ],
                                          icon: Icons.alternate_email,
                                          error: _emailError,
                                          validator: _validateEmail,
                                          onErrorChanged:
                                              (e) => _emailError = e,
                                        ),
                                        const SizedBox(height: AppSpacing.md),

                                        // Senha
                                        _buildTextField(
                                          controller: _passwordController,
                                          label: 'Senha',
                                          keyboardType:
                                              TextInputType.visiblePassword,
                                          autofillHints: const [
                                            AutofillHints.newPassword,
                                          ],
                                          icon: Icons.lock_outline,
                                          error: _passwordError,
                                          validator: _validatePassword,
                                          onErrorChanged:
                                              (e) => _passwordError = e,
                                          obscureText: _obscureTextPassword,
                                          onSuffixTap: () {
                                            setState(
                                              () =>
                                                  _obscureTextPassword =
                                                      !_obscureTextPassword,
                                            );
                                          },
                                        ),
                                        const SizedBox(height: AppSpacing.md),

                                        // Confirmar senha
                                        _buildTextField(
                                          controller:
                                              _confirmPasswordController,
                                          label: 'Confirmar Senha',
                                          keyboardType:
                                              TextInputType.visiblePassword,
                                          textInputAction: TextInputAction.done,
                                          autofillHints: const [
                                            AutofillHints.newPassword,
                                          ],
                                          icon: Icons.lock_outline,
                                          error: _confirmPasswordError,
                                          validator: _validateConfirmPassword,
                                          onErrorChanged:
                                              (e) => _confirmPasswordError = e,
                                          obscureText:
                                              _obscureTextConfirmPassword,
                                          onSuffixTap: () {
                                            setState(
                                              () =>
                                                  _obscureTextConfirmPassword =
                                                      !_obscureTextConfirmPassword,
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 30),

                                        AppGradientButton(
                                          label: 'Criar conta',
                                          fontSize: AppFontSize.base,
                                          onPressed: _validateAndCreateAccount,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Builder reutilizável para TextField
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? error,
    required String? Function(String) validator,
    required void Function(String?) onErrorChanged,
    bool obscureText = false,
    VoidCallback? onSuffixTap,
    TextInputType? keyboardType,
    TextInputAction textInputAction = TextInputAction.next,
    Iterable<String>? autofillHints,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          textCapitalization: textCapitalization,
          onSubmitted:
              textInputAction == TextInputAction.done
                  ? (_) => _validateAndCreateAccount()
                  : null,
          onChanged: (value) {
            setState(() {
              onErrorChanged(validator(value));
            });
          },
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: AppColors.textHint),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(
                left: 20.0,
                top: 11.5,
                bottom: 11.5,
              ),
              child: Icon(
                icon,
                color: error == null ? _focusedBorderColor : _errorBorderColor,
              ),
            ),
            suffixIcon:
                onSuffixTap != null
                    ? IconButton(
                      tooltip: obscureText ? 'Mostrar senha' : 'Ocultar senha',
                      icon: Icon(
                        obscureText
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textHint,
                      ),
                      onPressed: onSuffixTap,
                    )
                    : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 26.0,
              vertical: AppSpacing.sm,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide(color: _focusedBorderColor, width: 2.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide(color: _focusedBorderColor, width: 2.0),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide(color: _errorBorderColor, width: 2.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide(color: _errorBorderColor, width: 2.0),
            ),
          ),
        ),
        if (_submitted && error != null)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md, top: 6.0),
            child: Text(
              error,
              style: TextStyle(
                color: _errorBorderColor,
                fontSize: AppFontSize.xs,
                height: 1.3,
              ),
            ),
          ),
      ],
    );
  }
}
