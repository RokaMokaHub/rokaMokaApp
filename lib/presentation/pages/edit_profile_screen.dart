import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/presentation/widgets/app_state_view.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/presentation/widgets/password_text_field.dart';

import '../../domain/services/auth_service.dart';
import '../../domain/services/user_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfileScreen> {
  late TextEditingController _userNameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _submitted = false;
  final authService = AuthService();
  final userService = UserService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final fetchedName = await authService.getFirstName();
    final fetchedEmail = await userService.getUserInfo();
    final email = fetchedEmail['body']?['email'] ?? 'Email não disponível';

    _userNameController = TextEditingController(text: fetchedName);
    _emailController = TextEditingController(text: email);
    _passwordController = TextEditingController();

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _buttonSave() {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(25),
      ),
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            _submitted = true;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          padding: EdgeInsets.zero,
        ),
        child: const Text(
          'Salvar',
          style: TextStyle(
            fontSize: AppFontSize.base,
            fontWeight: FontWeight.w600,
            color: AppColors.textOnBrand,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: AppStateView.loading());
    }
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            _appBar(context),
            _buildStack(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 20,
                children: [
                  const Text(
                    'Editar perfil',
                    style: TextStyle(
                      fontSize: AppFontSize.xxl,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.left,
                  ),
                  _textField('Nome Completo', _userNameController),
                  _textField('Email', _emailController),
                  PasswordTextField(
                    controller: _passwordController,
                    placeholder: 'Senha',
                    submitted: _submitted,
                  ),
                  _buttonSave(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _textField(String placeholder, TextEditingController textController) {
  return TextField(
    controller: textController,
    enabled: false,
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: AppSpacing.sm,
      ),
      hintText: placeholder,
      hintStyle: const TextStyle(color: AppColors.textHint),
      suffixIcon: const Icon(
        Icons.edit,
        color: AppColors.textHint,
        size: 18.86,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.borderStrong, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.brand, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        // 👈 Estilo quando desabilitado
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.borderStrong, width: 2),
      ),
    ),
    style: const TextStyle(height: 1.2),
  );
}

Widget _buildStack() {
  return Stack(
    children: [
      Column(
        children: [
          Container(
            height: 100,
            decoration: const BoxDecoration(
              color: AppColors.brandDark,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(80),
                bottomRight: Radius.circular(80),
              ),
            ),
          ),
          Container(color: AppColors.surface),
        ],
      ),
      Center(
        child: Container(
          width: 148,
          height: 148,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.divider,
            border: Border.all(color: AppColors.surface, width: 2),
            image: const DecorationImage(
              image: AssetImage('lib/presentation/assets/images/user_icon.png'),
              fit: BoxFit.none,
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _appBar(BuildContext context) {
  return Container(
    padding: const EdgeInsets.only(
      top: 40,
      left: AppSpacing.md,
      right: AppSpacing.md,
    ),
    decoration: const BoxDecoration(color: AppColors.brandDark),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Voltar',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.textOnBrand),
          splashColor: Colors.transparent,
          iconSize: 30,
        ),
      ],
    ),
  );
}
