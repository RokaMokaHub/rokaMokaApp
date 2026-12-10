import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';
import 'package:roka_moka_app/domain/providers/user_provider.dart';
import 'package:roka_moka_app/domain/services/login_service.dart';
import 'package:roka_moka_app/presentation/controllers/home_controller.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';

import '../../constants/routes.dart';
import '../../domain/services/user_service.dart';
import '../widgets/snack_bar_aceita.dart';
import '../widgets/snack_bar_rejeitada.dart';
import '../widgets/urgent_alert_dialog.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectPageState();
}

class _ConnectPageState extends State<ConnectScreen> {
  // Controle do estado da senha visível
  bool _obscureText = true;

  // Controladores dos campos de texto
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Variáveis para exibir mensagens de erro
  String? _usernameErrorText;
  String? _passwordErrorText;

  // Variáveis para controle de validade dos campos
  bool _isUsernameValid = true;
  bool _isPasswordValid = true;

  // Variável para indicar se o formulário foi submetido (Para começar a exibir os erros)
  bool _submitted = false;
  bool _isLoggingIn = false;

  // Instância do LoginService
  final LoginService _loginService = LoginService();
  final UserService _userService = UserService();

  @override
  void dispose() {
    // Limpa os controladores quando o widget é removido
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Função para validar o campo de username
  void _validateUsername() {
    final username = _usernameController.text.trim();
    if (_submitted) {
      setState(() {
        if (username.isEmpty) {
          _usernameErrorText = 'O nome de usuário deve estar preenchido.';
          _isUsernameValid = false;
        } else {
          _usernameErrorText = null;
          _isUsernameValid = true;
        }
      });
    } else {
      setState(() {
        _usernameErrorText = null;
        _isUsernameValid = true;
      });
    }
  }

  // Função para validar o campo de senha
  void _validatePassword() {
    if (_submitted) {
      setState(() {
        _passwordErrorText =
            _passwordController.text.isEmpty
                ? 'A senha deve estar preenchida.'
                : null;
        _isPasswordValid = _passwordController.text.isNotEmpty;
      });
    } else {
      setState(() {
        _passwordErrorText = null;
        _isPasswordValid = true;
      });
    }
  }

  // Função de Login utilizando o LoginService
  Future<void> _login() async {
    if (_isLoggingIn) return;
    if (_isUsernameValid && _isPasswordValid) {
      setState(() => _isLoggingIn = true);
      try {
        await _loginService.login(
          _usernameController.text.trim(),
          _passwordController.text,
        );

        // Buscar a role real do usuário após login
        final userInfo = await _userService.getUserInfo();
        if (!mounted) return;
        final roleFromAPI = userInfo['body']['role'];
        final roleEnum = _convertRoleStringToEnum(roleFromAPI);

        // Atualizar no provider
        context.read<UserProvider>().setRole(roleEnum);

        final snackBar = const SnackBarAceita(
          titulo: "Login realizado com sucesso!",
          subtitulo: "Bem-vindo(a) ao Roka Moka!",
        ).buildSnackBar(context);
        ScaffoldMessenger.of(context).showSnackBar(snackBar);

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeController()),
          (route) => false,
        );
      } catch (error) {
        if (!mounted) return;
        final snackBar = SnackBarRejeitada(
          titulo: _verificaRetornoLoginInvalido(error),
          subtitulo: "Tente novamente!",
        ).buildSnackBar(context);
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      } finally {
        if (mounted) setState(() => _isLoggingIn = false);
      }
    }
  }

  //Metodo para login anonimo
  Future<void> _loginAnonimo() async {
    if (_usernameController.text.trim().isEmpty) {
      final snackBar = const SnackBarRejeitada(
        titulo: "Login Recusado",
        subtitulo: "O nome de usuário deve estar preenchido.",
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      return;
    }

    // Mostra o alerta de confirmação
    final shouldProceed = await showDialog<bool>(
      context: context,
      builder:
          (context) => const UrgentAlertDialog(
            title: 'Aviso',
            content:
                'Se você entrar de forma anônima e desinstalar ou limpar os dados do app, '
                'sua conta será perdida permanentemente. Deseja continuar?',
          ),
    );

    if (shouldProceed != true) return; // Se não confirmou, cancela o login

    if (_isLoggingIn) return;
    setState(() => _isLoggingIn = true);
    try {
      await _userService.createAnonymousUser(_usernameController.text.trim());
      if (!mounted) return;
      final snackBar = const SnackBarAceita(
        titulo: "Login realizado com sucesso!",
        subtitulo: "Bem-vindo(a) ao Roka Moka!",
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);

      context.read<UserProvider>().setRole(UserRole.anon);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeController()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      final snackBar = SnackBarRejeitada(
        titulo: _verificaRetornoLoginInvalido(error),
        subtitulo: "Tente novamente!",
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  UserRole _convertRoleStringToEnum(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return UserRole.administrador;
      case 'comum':
        return UserRole.comum;
      case 'curador':
        return UserRole.curador;
      case 'pesquisador':
        return UserRole.pesquisador;
      default:
        return UserRole.comum; // fallback seguro
    }
  }

  String _verificaRetornoLoginInvalido(Object erro) {
    final retorno =
        erro is ApiException && erro.isUnauthorized
            ? 'Unauthorized'
            : friendlyErrorMessage(erro);
    if (retorno == 'Unauthorized') {
      return 'Credenciais inválidas, login não realizado!';
    }
    if (retorno == "O nome do usuário já está sendo utilizado") {
      return 'O nome do usuário já está sendo utilizado!';
    }
    return retorno;
  }

  // Função para validar ambos os campos e tentar o login
  void _validateFields() {
    setState(() {
      _submitted = true;
      _validateUsername();
      _validatePassword();
    });

    // Se ambos os campos são válidos, faz a requisição de login
    if (_isUsernameValid && _isPasswordValid) {
      _login();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Imagem de fundo posicionada no topo
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              'lib/presentation/assets/images/backgroundConnect.png',
              fit: BoxFit.cover,
              height: MediaQuery.of(context).size.height * 0.4,
            ),
          ),
          // Conteúdo principal dentro de um SafeArea para evitar sobreposição com a barra de status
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
                          // Botão de voltar
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            child: IconButton(
                              tooltip: 'Voltar',
                              icon: const Icon(
                                Icons.arrow_back,
                                color: AppColors.textOnBrand,
                                size: 30,
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                          // Conteúdo do formulário expandido para ocupar o espaço restante
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                // Espaçamento superior
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.15,
                                ),
                                // Container branco com bordas arredondadas para o formulário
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
                                        // Título "Login"
                                        Text(
                                          'Login',
                                          style: GoogleFonts.poppins(
                                            fontSize: AppFontSize.display,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.brand,
                                          ),
                                        ),
                                        // Subtítulo "Conecte-se na sua conta"
                                        Text(
                                          'Conecte-se na sua conta',
                                          style: GoogleFonts.poppins(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                            fontSize: AppFontSize.xxl,
                                          ),
                                        ),
                                        const SizedBox(height: 30),
                                        // Campo de texto para o username
                                        TextField(
                                          controller: _usernameController,
                                          textInputAction: TextInputAction.next,
                                          autofillHints: const [
                                            AutofillHints.username,
                                          ],
                                          onChanged: (value) {
                                            if (_submitted) {
                                              _validateUsername();
                                            } else {
                                              setState(() {
                                                _usernameErrorText = null;
                                              });
                                            }
                                          },
                                          decoration: InputDecoration(
                                            labelText: 'Usuário',
                                            labelStyle: GoogleFonts.poppins(
                                              fontSize: AppFontSize.base,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textHint,
                                            ),
                                            prefixIcon: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 20.0,
                                                top: 11.5,
                                                bottom: 11.5,
                                              ),
                                              child: Icon(
                                                Icons.person_outline,
                                                color:
                                                    _usernameErrorText == null
                                                        ? AppColors.brand
                                                        : AppColors.error,
                                              ),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 26.0,
                                                  vertical: AppSpacing.sm,
                                                ),
                                            enabledBorder: _loginFieldBorder(
                                              AppColors.brand,
                                            ),
                                            focusedBorder: _loginFieldBorder(
                                              AppColors.brand,
                                            ),
                                            errorBorder: _loginFieldBorder(
                                              AppColors.error,
                                            ),
                                            focusedErrorBorder:
                                                _loginFieldBorder(
                                                  AppColors.error,
                                                ),
                                            errorMaxLines: 2,
                                            errorText:
                                                _submitted
                                                    ? _usernameErrorText
                                                    : null,
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        // Campo de texto para a senha
                                        TextField(
                                          controller: _passwordController,
                                          obscureText: _obscureText,
                                          keyboardType:
                                              TextInputType.visiblePassword,
                                          textInputAction: TextInputAction.done,
                                          autofillHints: const [
                                            AutofillHints.password,
                                          ],
                                          onSubmitted: (_) => _validateFields(),
                                          onChanged: (value) {
                                            if (_submitted) {
                                              _validatePassword();
                                            } else {
                                              setState(() {
                                                _passwordErrorText = null;
                                              });
                                            }
                                          },
                                          decoration: InputDecoration(
                                            labelText: 'Senha',
                                            labelStyle: GoogleFonts.poppins(
                                              fontSize: AppFontSize.base,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textHint,
                                            ),
                                            prefixIcon: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 20.0,
                                                top: 11.5,
                                                bottom: 11.5,
                                              ),
                                              child: Icon(
                                                Icons.lock_rounded,
                                                color:
                                                    _passwordErrorText == null
                                                        ? AppColors.brand
                                                        : AppColors.error,
                                              ),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 26.0,
                                                  vertical: AppSpacing.sm,
                                                ),
                                            enabledBorder: _loginFieldBorder(
                                              AppColors.brand,
                                            ),
                                            focusedBorder: _loginFieldBorder(
                                              AppColors.brand,
                                            ),
                                            errorBorder: _loginFieldBorder(
                                              AppColors.error,
                                            ),
                                            focusedErrorBorder:
                                                _loginFieldBorder(
                                                  AppColors.error,
                                                ),
                                            suffixIcon: IconButton(
                                              tooltip:
                                                  _obscureText
                                                      ? 'Mostrar senha'
                                                      : 'Ocultar senha',
                                              icon: Icon(
                                                _obscureText
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                        .visibility_off_outlined,
                                                color: AppColors.textHint,
                                              ),
                                              onPressed:
                                                  () => setState(
                                                    () =>
                                                        _obscureText =
                                                            !_obscureText,
                                                  ),
                                            ),
                                            errorMaxLines: 2,
                                            errorText:
                                                _submitted
                                                    ? _passwordErrorText
                                                    : null,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xxs),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed:
                                                () => Navigator.pushNamed(
                                                  context,
                                                  sendEmailForgotPasswordRoute,
                                                ),
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  AppColors.textMuted,
                                              padding: EdgeInsets.zero,
                                            ),
                                            child: Text(
                                              'Esqueceu a senha?',
                                              style: GoogleFonts.poppins(
                                                fontSize: AppFontSize.lg,
                                                color: AppColors.textMuted,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        // Botão "Entrar"
                                        AppGradientButton(
                                          label: 'Entrar',
                                          fontSize: AppFontSize.base,
                                          isLoading: _isLoggingIn,
                                          onPressed: _validateFields,
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        Align(
                                          alignment: Alignment.bottomCenter,
                                          child: SafeArea(
                                            child: SingleChildScrollView(
                                              child: Container(
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: AppColors.surface,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppRadius.md,
                                                      ),
                                                ),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      'Ou',
                                                      style: GoogleFonts.poppins(
                                                        fontSize:
                                                            AppFontSize.xxl,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color:
                                                            AppColors
                                                                .textSecondary,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 20),
                                                    AppGradientButton(
                                                      label:
                                                          'Entrar de forma anônima',
                                                      fontSize:
                                                          AppFontSize.base,
                                                      color:
                                                          AppColors.neutral500,
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal:
                                                                AppSpacing.lg,
                                                            vertical:
                                                                AppSpacing.md,
                                                          ),
                                                      onPressed:
                                                          _isLoggingIn
                                                              ? null
                                                              : _loginAnonimo,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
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
}

/// Contorno dos campos do login, igual ao do cadastro.
OutlineInputBorder _loginFieldBorder(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(30),
  borderSide: BorderSide(color: color, width: 2),
);
