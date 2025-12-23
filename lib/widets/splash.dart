import 'dart:async';
import 'package:flutter/material.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/settings/color.dart';
import '../constant.dart';

class SplashScreenPage extends StatefulWidget {
  static const routeName = '/splash';

  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  late Timer _timer;
  bool _isRedirecting = false;

  @override
  void initState() {
    super.initState();
    _startNavigation();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _startNavigation() async {
    // Option 1: Simple timer avec délai fixe
    _timer = Timer(const Duration(seconds: 3), _redirectUser);

    // Option 2: Avec animation complète avant redirection
    // await Future.delayed(const Duration(milliseconds: 1500));
    // _redirectUser();

    // Option 3: Avec vérification parallèle
    // _performInitializations();
  }

  Future<void> _performInitializations() async {
    // Exécute plusieurs tâches d'initialisation en parallèle
    await Future.wait([
      // Pré-charger des données si nécessaire
      // _preloadData(),
      Future.delayed(const Duration(seconds: 2)), // Animation minimum
    ]);

    _redirectUser();
  }

  Future<void> _redirectUser() async {
    // Empêche les redirections multiples
    if (_isRedirecting) return;
    _isRedirecting = true;

    try {
      await DatabaseHelper().isAuth(context);
    } catch (error) {
      // Gestion d'erreur élégante
      _handleNavigationError(error);
    }
  }

  void _handleNavigationError(dynamic error) {
    // Log l'erreur et redirige vers une page d'erreur ou de connexion
    debugPrint('Erreur de navigation: $error');

    // Option: Redirection vers l'écran de connexion en cas d'erreur
    // Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.purple, body: _buildBody());
  }

  Widget _buildBody() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.purpleColor, AppColors.purpleColor],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo animé
          _buildAnimatedLogo(),

          // Espacement
          const SizedBox(height: 32),

          // Indicateur de chargement (optionnel)
          _buildLoadingIndicator(),

          // Texte optionnel
          _buildBrandText(),
        ],
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 1000),
      opacity: 1.0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 1000),
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.purpleColor,
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: Image.asset(
            '${CommonVariable.gifPath}robus.gif',
            fit: BoxFit.contain,
            // Pour un gif, on ne peut pas utiliser color
            // Si vous voulez un overlay coloré, utilisez un widget séparé
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: SizedBox(
        width: 60,
        height: 60,
        child: Stack(
          children: [
            Center(
              child: SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withOpacity(0.7),
                  ),
                ),
              ),
            ),
            // Animation de pulsation
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1500),
              builder: (context, value, child) {
                return Center(
                  child: Container(
                    width: 40 * value,
                    height: 40 * value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2 * (1 - value)),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandText() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          Text(
            'ROBUS',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gestion des Transactions',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  // Version minimaliste alternative
  Widget _buildMinimalistBody() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo avec animation de fondu
          AnimatedOpacity(
            duration: const Duration(seconds: 1),
            opacity: 1,
            child: Image.asset(
              '${CommonVariable.gifPath}robus.gif',
              width: 150,
              height: 150,
            ),
          ),

          // Indicateur de progression linéaire
          const SizedBox(height: 32),
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 2,
            ),
          ),
        ],
      ),
    );
  }
}
