import 'dart:async';
import 'package:flutter/material.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/settings/color.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  bool _showNewYearMessage = false;
  bool _isInitialized = false;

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
    final prefs = await SharedPreferences.getInstance();
    final hasShownNewYearMessage =
        prefs.getBool('hasShownNewYear2026') ?? false;

    final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

    if (isFirstLaunch) {
      // Première ouverture après installation
      await prefs.setBool('isFirstLaunch', false);
      _showNewYearMessage = true;
      await prefs.setBool('hasShownNewYear2026', true);
    } else if (!hasShownNewYearMessage) {
      // Vérifier si on est encore en période de Nouvel An (janvier 2026)
      final now = DateTime.now();
      final isNewYearPeriod = now.year == 2026 && now.month == 1;

      if (isNewYearPeriod) {
        _showNewYearMessage = true;
        await prefs.setBool('hasShownNewYear2026', true);
      }
    }
    // Option 2: Avec animation complète avant redirection
    await Future.delayed(const Duration(milliseconds: 1500));
    _redirectUser();

    // Option 3: Avec vérification parallèle
    _performInitializations();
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
    Navigator.pushReplacementNamed(context, '/login');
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
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Robus',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Votre partenaire financier',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          if (_showNewYearMessage && _isInitialized) _buildNewYearOverlay(),
        ],
      ),
    );
  }

   Widget _buildNewYearOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animation de confettis
            _buildConfettiAnimation(),
            
            // Message principal
            Container(
              padding: const EdgeInsets.all(30),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icône étoile
                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 60,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Titre
                  const Text(
                    '🎉 Bienvenue chez ROBUS ! 🎉',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color.fromRGBO(203, 120, 13, 1),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 15),
                  
                  // Message
                  const Text(
                    'Toute l\'équipe Robus vous souhaite une excellente année'
                    'remplie de succès, de prospérité et de réalisations !',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Bouton de fermeture
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _showNewYearMessage = false);
                      _redirectUser();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(203, 120, 13, 1),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Commencer ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfettiAnimation() {
    return Container(
      height: 100,
      margin: const EdgeInsets.only(bottom: 30),
      child: Stack(
        children: [
          Positioned(
            left: 50,
            child: _buildConfettiItem(Colors.amber, 20),
          ),
          Positioned(
            right: 80,
            top: 20,
            child: _buildConfettiItem(Colors.red, 25),
          ),
          Positioned(
            left: 100,
            top: 40,
            child: _buildConfettiItem(Colors.green, 18),
          ),
          Positioned(
            right: 40,
            top: 60,
            child: _buildConfettiItem(Colors.blue, 22),
          ),
          Positioned(
            left: 150,
            top: 10,
            child: _buildConfettiItem(Colors.purple, 19),
          ),
        ],
      ),
    );
  }

    Widget _buildConfettiItem(Color color, double size) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeInOut,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.7),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(
        Icons.star,
        color: Colors.white,
        size: 12,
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
