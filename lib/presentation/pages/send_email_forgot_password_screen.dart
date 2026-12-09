import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/domain/services/auth_service.dart';
import 'package:roka_moka_app/domain/services/user_service.dart';

import '../widgets/snack_bar_aceita.dart';
import '../widgets/snack_bar_rejeitada.dart';

class SendEmailForgotPasswordScreen extends StatefulWidget {
  const SendEmailForgotPasswordScreen({super.key});

  @override
  State<SendEmailForgotPasswordScreen> createState() =>
      _SendEmailForgotPasswordScreenState();
}

class _SendEmailForgotPasswordScreenState
    extends State<SendEmailForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final userService = UserService();
  final authService = AuthService();

  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  void _enviarEmail() async {
    _mostrarLoading();

    try {
      await userService.sendEmailForgotPassword(_emailController.text.trim());
      if (!mounted) return;

      Navigator.pop(context);

      final snackBar = SnackBarAceita(
        titulo: "Sucesso!",
        subtitulo:
            "Um email foi enviado para você com as instruções para redefinir sua senha.",
      ).buildSnackBar(context);

      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // fecha o loading

      final snackBar = SnackBarRejeitada(
        titulo: _verificaRetornoLoginInvalido(e.toString()),
        subtitulo: "Tente novamente!",
      ).buildSnackBar(context);

      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  String _verificaRetornoLoginInvalido(String retorno) {
    if (retorno == 'Unauthorized') {
      return 'Email inválido, redefinição de senha não foi enviada!';
    }
    if (retorno == "A senha informada é inválida") {
      return 'A senha informada é inválida';
    }
    return 'Erro desconhecido';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Voltar',
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          title: const Text(
            'Esqueceu a senha?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Insira seu email:',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 30),
              // Usuario
              _buildUserField(
                label: 'Email',
                controller: _emailController,
                validator:
                    (v) => v == null || v.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 30),
              // Botão enviar user
              AppGradientButton(label: 'Próximo', onPressed: _enviarEmail),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      onFieldSubmitted: (_) => _enviarEmail(),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.person, color: AppColors.brand),
        labelText: label,
        labelStyle: const TextStyle(
          color: AppColors.textHint,
          fontWeight: FontWeight.w500,
          fontSize: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.brand, width: 2.5),
        ),
      ),
    );
  }

  void _mostrarLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.brand),
        );
      },
    );
  }
}
