// ignore_for_file: prefer_typing_uninitialized_variables, use_build_context_synchronously, curly_braces_in_flow_control_structures
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/home.dart';
import 'package:robus/widets/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constant.dart';

class Pin extends StatefulWidget {
  static const routeName = '/pin';
  const Pin({super.key});

  @override
  State<Pin> createState() => _PinState();
}

class _PinState extends State<Pin> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;
  bool _showError = false;
  final int _pinLength = 4;

  final PinTheme _defaultPinTheme = PinTheme(
    width: 56,
    height: 56,
    textStyle: const TextStyle(
      fontSize: 24,
      color: Colors.white,
      fontWeight: FontWeight.w600,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.1),
      border: Border.all(color: Colors.white.withOpacity(0.3)),
      borderRadius: BorderRadius.circular(12),
    ),
  );

  final PinTheme _focusedPinTheme = PinTheme(
    width: 56,
    height: 56,
    textStyle: const TextStyle(
      fontSize: 24,
      color: Colors.white,
      fontWeight: FontWeight.w600,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      border: Border.all(color: Colors.white, width: 2),
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.white.withOpacity(0.3),
          blurRadius: 8,
          spreadRadius: 1,
        ),
      ],
    ),
  );

  final PinTheme _errorPinTheme = PinTheme(
    width: 56,
    height: 56,
    textStyle: const TextStyle(
      fontSize: 24,
      color: Colors.white,
      fontWeight: FontWeight.w600,
    ),
    decoration: BoxDecoration(
      color: Colors.red.withOpacity(0.1),
      border: Border.all(color: Colors.redAccent, width: 1.5),
      borderRadius: BorderRadius.circular(12),
    ),
  );

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submitPin(String pin) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _showError = false;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString('userData');

      if (savedData == null) {
        _showErrorState('Aucune donnée utilisateur trouvée');
        return;
      }

      final decodedData = json.decode(savedData);
      final code = decodedData['code']?.toString();

      if (code == null) {
        _showErrorState('Code PIN non configuré');
        return;
      }

      if (code == pin) {
        // Animation de succès avant la navigation
        setState(() => _isLoading = false);

        await Future.delayed(const Duration(milliseconds: 800));

        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            HomePage.routeName,
            (route) => false,
          );
        }
      } else {
        _showErrorState('Code PIN incorrect');
        _pinController.clear();
      }
    } catch (error) {
      _showErrorState('Erreur lors de la vérification');
      debugPrint('PIN Error: $error');
        _pinController.clear();
    }
  }

  void _showErrorState(String message) {
    if (mounted) {
      setState(() {
        _isLoading = false;
        _showError = true;
      });
      Toast().errorToast(context, message);

      // Réinitialiser l'état d'erreur après 2 secondes
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _showError = false);
        }
      });
    }
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        // Gradient principal
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.purpleColor, AppColors.purpleColor],
            ),
          ),
        ),

        // Motif de fond
        Positioned.fill(
          child: Opacity(
            opacity: 0.15,
            child: Image.asset(
              '${CommonVariable.imgRoute}design.png',
              fit: BoxFit.cover,
            ),
          ),
        ),

        // Effets décoratifs
        Positioned(
          top: -50,
          right: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.white.withOpacity(0.1), Colors.transparent],
              ),
            ),
          ),
        ),

        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [AppColors.green.withOpacity(0.1), Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Icône de sécurité
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.green.withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(Icons.lock_outlined, size: 40, color: AppColors.green),
        ),

        const SizedBox(height: 24),

        // Titre
        Text(
          "Vérification de sécurité",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),

        const SizedBox(height: 12),

        // Sous-titre
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Pour accéder à votre espace sécurisé, veuillez saisir votre code PIN',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPinField() {
    return Column(
      children: [
        const SizedBox(height: 10),

        // Indicateur de saisie
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Text(
            _pinController.text.isEmpty
                ? 'Saisissez vos 4 chiffres'
                : '${_pinController.text.length}/4 chiffres saisis',
            style: TextStyle(
              color: _showError
                  ? Colors.redAccent
                  : Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
        ),

        // Champ PIN
        Pinput(
          length: 4,
          controller: _pinController,
          onCompleted: _submitPin,
          obscureText: true,
          showCursor: true,
          readOnly: _isLoading,
          defaultPinTheme: _showError ? _errorPinTheme : _defaultPinTheme,
          focusedPinTheme: _focusedPinTheme,
          errorPinTheme: _errorPinTheme,
          hapticFeedbackType: HapticFeedbackType.lightImpact,
          keyboardType: TextInputType.number,
          preFilledWidget: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
          ),
          onChanged: (value) {
            if (_showError && value.isNotEmpty) {
              setState(() => _showError = false);
            }
          },
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // Fond
            _buildBackground(),

            // Contenu
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: size.height * 0.05,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: size.height * 0.1),

                    // En-tête
                    _buildHeader(),

                    // Champ PIN
                    _buildPinField(),

                    // Note informative
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Text(
                        'Votre code PIN est strictement confidentiel',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    SizedBox(
                      width: size.width * 0.7,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.green,
                          side: BorderSide(color: AppColors.green, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 24,
                          ),
                          backgroundColor: AppColors.white,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text(
                          'Retour',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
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
    );
  }
}
