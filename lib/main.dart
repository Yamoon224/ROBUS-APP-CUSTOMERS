// ignore_for_file: curly_braces_in_flow_control_structures, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:connectivity_wrapper/connectivity_wrapper.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Config & Constantes
import 'package:robus/config.dart';
import 'package:robus/constant.dart';

// Database & Providers
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/http_guard.dart' show appNavigatorKey;
import 'package:robus/providers/combine.dart';
import 'package:robus/services/app_state_manager.dart';
import 'package:robus/services/pusher_manager.dart';
import 'package:robus/services/pusher_service.dart';
import 'package:robus/settings/theme_provider.dart';

// Vues
import 'package:robus/views/auth/login.dart';
import 'package:robus/views/auth/password.dart';
import 'package:robus/views/auth/register.dart';
import 'package:robus/views/convertisseur.dart';
import 'package:robus/views/history.dart';
import 'package:robus/views/home.dart';
import 'package:robus/views/kyc.dart';
import 'package:robus/views/user/profile.dart';
import 'package:robus/views/user/update.dart';

// Widgets
import 'package:robus/widets/pin.dart';
import 'package:robus/widets/splash.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PusherManager().initialize(null);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) => runApp(const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: DatabaseHelper()),
        ChangeNotifierProvider.value(value: CombineProvider()),
        ChangeNotifierProvider(create: (_) => AppStateManager()),
      ],
      child: Consumer<DatabaseHelper>(
        builder: (ctx, auth, _) => ConnectivityAppWrapper(app: _buildApp()),
      ),
    );
  }

  Widget _buildApp() {
    return GlobalLoaderOverlay(
      useDefaultLoading: false,
      overlayColor: Colors.black.withOpacity(0.4),
      overlayWidget: _buildLoaderOverlay(),
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        title: appTitle,
        debugShowCheckedModeBanner: false,
        theme: _buildAppTheme(),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],
        locale: const Locale('fr', 'FR'),
        home: const SplashScreenPage(),
        builder: (context, child) {
          // ⚡ On ignore le textScaleFactor pour l’UI fixe
          final mediaQuery = MediaQuery.of(context);
          return MediaQuery(
            data: mediaQuery.copyWith(textScaleFactor: 1.0),
            child: EasyLoading.init()(context, child),
          );
        },
        routes: _buildRoutes(),
        onUnknownRoute: (settings) {
          return MaterialPageRoute(builder: (context) => const HomePage());
        },
      ),
    );
  }

  Widget _buildLoaderOverlay() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              '${CommonVariable.imgRoute}logo.png',
              width: 85,
              height: 85,
            ),
            const SizedBox(height: 16),
            const Text(
              'Chargement...',
              style: TextStyle(
                color: Color.fromRGBO(203, 120, 13, 1),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  ThemeData _buildAppTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color.fromRGBO(203, 120, 13, 1),
        primary: const Color.fromRGBO(203, 120, 13, 1),
        secondary: Colors.orange,
        background: Colors.grey[50],
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 2,
        shadowColor: Colors.black26,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color.fromRGBO(203, 120, 13, 1),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
        labelLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Map<String, WidgetBuilder> _buildRoutes() => {
    SplashScreenPage.routeName: (context) => const SplashScreenPage(),
    HomePage.routeName: (context) => const HomePage(),
    LoginPage.routeName: (context) => const LoginPage(),
    RegisterPage.routeName: (context) => const RegisterPage(),
    HistoryPage.routeName: (context) => const HistoryPage(),
    ProfilePage.routeName: (context) => const ProfilePage(),
    UpdateAccountPage.routeName: (context) => const UpdateAccountPage(),
    KYCPage.routeName: (context) => const KYCPage(),
    Convertisseur.routeName: (context) => const Convertisseur(),
    Pin.routeName: (context) => const Pin(),
    UpdatePassword.routeName: (context) => const UpdatePassword(),
  };
}
