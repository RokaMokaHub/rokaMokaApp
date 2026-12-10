import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:roka_moka_app/constants/routes.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';
import 'package:roka_moka_app/core/theme/app_theme.dart';
import 'package:roka_moka_app/domain/providers/user_provider.dart';
import 'package:roka_moka_app/domain/services/user_service.dart';
import 'package:roka_moka_app/presentation/controllers/home_controller.dart';
import 'package:roka_moka_app/presentation/pages/collection_info_screen.dart';
import 'package:roka_moka_app/presentation/pages/collections_screen.dart';
import 'package:roka_moka_app/presentation/pages/connect_page_screen.dart';
import 'package:roka_moka_app/presentation/pages/create_exposure_screen.dart';
import 'package:roka_moka_app/presentation/pages/edit_profile_screen.dart';
import 'package:roka_moka_app/presentation/pages/emblems_screen.dart';
import 'package:roka_moka_app/presentation/pages/explorer_screen.dart';
import 'package:roka_moka_app/presentation/pages/forgot_password_screen.dart';
import 'package:roka_moka_app/presentation/pages/login_screen.dart';
import 'package:roka_moka_app/presentation/pages/permission_request_screen.dart';
import 'package:roka_moka_app/presentation/pages/permission_screen.dart';
import 'package:roka_moka_app/presentation/pages/profile_screen.dart';
import 'package:roka_moka_app/presentation/pages/qr_code_screen.dart';
import 'package:roka_moka_app/presentation/pages/send_email_forgot_password_screen.dart';
import 'package:roka_moka_app/presentation/pages/signup_screen.dart';
import 'package:roka_moka_app/presentation/pages/switch_password_screen.dart';

import 'domain/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
    overlays: [SystemUiOverlay.top],
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final authService = AuthService();
  bool loggedIn = await authService.isLoggedIn();
  bool sessionExpired = false;
  bool permissionsChanged = false;

  final userProvider = UserProvider();
  await userProvider.loadRole();

  if (loggedIn) {
    try {
      final userService = UserService();
      final userInfo = await userService.getUserInfo();
      final role = userInfo['body']?['role'] ?? userInfo['role'] ?? 'comum';
      await userProvider.setRoleByName(role.toString());

      // Detecta token defasado após upgrade de cargo: o cargo exibido (vindo de
      // /user/me) pode já ser privilegiado enquanto o JWT ainda carrega um
      // `scope` antigo, o que causaria 403 em ações privilegiadas (ex.: cadastrar
      // exposição). Como a senha não é persistida, a única forma de renovar o
      // `scope` é fazer login novamente.
      final serverRole = userProvider.role;
      final tokenRole = await authService.getTokenRole();
      const privilegedRoles = {
        UserRole.administrador,
        UserRole.curador,
        UserRole.pesquisador,
      };
      if (privilegedRoles.contains(serverRole) && tokenRole != serverRole) {
        await authService.clearAuthData();
        await userProvider.clear();
        loggedIn = false;
        permissionsChanged = true;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Erro ao sincronizar usuário: $e');
      }
      // Só derruba a sessão quando o servidor recusa o token. Sem rede (ou
      // servidor fora do ar) o usuário continua logado e as telas exibem o
      // erro de conexão, em vez de perder uma conta anônima sem senha.
      if (e is ApiException && (e.isUnauthorized || e.isForbidden)) {
        await authService.clearAuthData();
        await userProvider.clear();
        loggedIn = false;
        sessionExpired = true;
      }
    }
  }

  runApp(
    ChangeNotifierProvider.value(
      value: userProvider,
      child: MyApp(
        loggedIn: loggedIn,
        sessionExpired: sessionExpired,
        permissionsChanged: permissionsChanged,
      ),
    ),
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  final bool loggedIn;
  final bool sessionExpired;
  final bool permissionsChanged;

  const MyApp({
    super.key,
    required this.loggedIn,
    this.sessionExpired = false,
    this.permissionsChanged = false,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initAppLinks();
    });
  }

  Future<void> _initAppLinks() async {
    final Uri? initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      _handleUri(initialUri);
    }

    _appLinks.uriLinkStream.listen(_handleUri);
  }

  void _handleUri(Uri uri) {
    if (uri.scheme == 'https' && uri.host == 'rokamoka.inf.ufpel.edu.br') {
      final token = uri.queryParameters['token'];

      if (token != null && token.isNotEmpty) {
        navigatorKey.currentState?.pushNamed(
          forgotPasswordRoute,
          arguments: token,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Roká Móka',

      theme: buildAppTheme(),

      home:
          widget.loggedIn
              ? const HomeController()
              : LoginScreen(
                sessionExpired: widget.sessionExpired,
                permissionsChanged: widget.permissionsChanged,
              ),

      routes: {
        loginRoute: (_) => const LoginScreen(),
        editProfileRoute: (_) => const EditProfileScreen(),
        connectRoute: (_) => const ConnectScreen(),
        signupRoute: (_) => const SignupScreen(),
        profileRoute: (_) => const ProfileScreen(),
        emblemsRoute: (_) => const EmblemsScreen(),
        collectionsRoute: (_) => const CollectionsScreen(),
        qrCodeRoute: (_) => const QRCodeScreen(),
        explorerRoute: (_) => const ExplorerScreen(),
        switchPasswordRoute: (_) => const SwitchPasswordScreen(),
        sendEmailForgotPasswordRoute:
            (_) => const SendEmailForgotPasswordScreen(),

        forgotPasswordRoute: (context) {
          final token = ModalRoute.of(context)!.settings.arguments as String?;
          return ForgotPasswordScreen(token: token);
        },

        permissionRequestRoute:
            (_) => SolicitarPermissaoScreen(
              onBack: () => navigatorKey.currentState?.pop(),
            ),

        collectionInfoRoute: (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          return CollectionInfoScreen(id: args);
        },

        createExposureRoute:
            (_) => CreateExposureScreen(
              onBack: () => navigatorKey.currentState?.pop(),
            ),

        permissionsRoute:
            (_) => PermissionsScreen(
              onBack: () => navigatorKey.currentState?.pop(),
            ),
      },
    );
  }
}
