// ignore_for_file: use_build_context_synchronously, curly_braces_in_flow_control_structures, prefer_typing_uninitialized_variables
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/views/auth/complete.dart';
import 'package:robus/widets/toast.dart';

class ConfirmPage extends StatefulWidget {
  final String phone;

  const ConfirmPage({super.key, required this.phone});

  @override
  State<ConfirmPage> createState() => _ConfirmPageState();
}

class _ConfirmPageState extends State<ConfirmPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  late Timer _timer;
  int _secondsRemaining = 90;
  bool _isResendEnabled = false;
  bool _isLoading = false;
  bool _isVerifying = false;
  final TextEditingController _pinController = TextEditingController();
  final Color _primaryColor = Color.fromRGBO(203, 120, 13, 1);

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    _pinController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _secondsRemaining = 90;
    _isResendEnabled = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _isResendEnabled = true;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _resendCode() async {
    if (!_isResendEnabled) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _databaseHelper.resend(widget.phone);

      if (data['success'] == true) {
        Toast().successToast(context, data['message']);
        _startTimer(); // Redémarrer le timer
      } else {
        Toast().errorToast(context, data['message']);
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur lors de l\'envoi du code');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onPinComplete(String pin) {
    setState(() {
      _isVerifying = true;
    });

    // Simuler une petite pause pour l'animation
    Future.delayed(const Duration(milliseconds: 500), () {
      Helper.nextPage(context, CompletePage(code: pin));
    });
  }


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final pinLength = 4;
    final currentPin = _pinController.text;

    final defaultPinTheme = PinTheme(
      width: 60,
      height: 60,
      textStyle: TextStyle(
        fontSize: 24,
        color: _primaryColor,
        fontWeight: FontWeight.w700,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromRGBO(255, 250, 245, 1),
              Color.fromRGBO(255, 240, 225, 1),
            ],
            stops: [0.0, 0.8],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Header avec animation
                  Container(
                    margin: const EdgeInsets.only(bottom: 30),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: _primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _primaryColor.withOpacity(0.2),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _primaryColor.withOpacity(0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.verified_outlined,
                            size: 30,
                            color: _primaryColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "Vérifiez votre numéro",
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 28,
                            fontFamily: 'Roboto-Bold',
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Saisissez le code à 4 chiffres envoyé",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Numéro de téléphone
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.phone_android_outlined,
                          color: _primaryColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.phone,
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Champ de code PIN avec animation
                  Column(
                    children: [
                      // Indicateur de points
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(pinLength, (index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index < currentPin.length
                                  ? _primaryColor
                                  : Colors.grey.shade300,
                              border: Border.all(
                                color: index < currentPin.length
                                    ? _primaryColor
                                    : Colors.grey.shade400,
                                width: 1.5,
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 24),

                      // Champ PIN masqué avec Pinput
                      Pinput(
                        length: 4,
                        controller: _pinController,
                        onCompleted: _onPinComplete,
                        onChanged: (value) {
                          setState(() {});
                        },
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: defaultPinTheme.copyDecorationWith(
                          border: Border.all(color: _primaryColor, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: _primaryColor.withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        submittedPinTheme: defaultPinTheme.copyDecorationWith(
                          border: Border.all(color: Colors.green, width: 2),
                          color: Colors.green.withOpacity(0.05),
                        ),
                        errorPinTheme: defaultPinTheme.copyDecorationWith(
                          border: Border.all(color: Colors.red, width: 2),
                          color: Colors.red.withOpacity(0.05),
                        ),
                        showCursor: true,
                        cursor: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          width: 2,
                          height: 24,
                          color: _primaryColor,
                        ),
                      ),

                      // Indicateur de vérification
                      if (_isVerifying) ...[
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Vérification...',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Timer et bouton de renvoi
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Timer
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: _isResendEnabled
                                ? Colors.red.shade50
                                : _primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _isResendEnabled
                                  ? Colors.red.shade100
                                  : _primaryColor.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isResendEnabled
                                    ? Icons.timer_off_outlined
                                    : Icons.timer_outlined,
                                color: _isResendEnabled
                                    ? Colors.red
                                    : _primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isResendEnabled
                                    ? "Code expiré"
                                    : "Expire dans $_secondsRemaining secondes",

                                style: TextStyle(
                                  color: _isResendEnabled
                                      ? Colors.red
                                      : _primaryColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Bouton de renvoi
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isResendEnabled && !_isLoading
                                ? _resendCode
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isResendEnabled
                                  ? _primaryColor
                                  : Colors.grey.shade300,
                              foregroundColor: Colors.white,
                              elevation: 6,
                              shadowColor: _primaryColor.withOpacity(0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 18,
                                horizontal: 24,
                              ),
                            ),
                            icon: _isLoading
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 22),
                            label: Text(
                              _isLoading
                                  ? 'Envoi en cours...'
                                  : 'Renvoyer le code',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Boutons d'action
                  Column(
                    children: [
                      // Bouton Retour
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primaryColor,
                            side: BorderSide(color: _primaryColor, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 18,
                              horizontal: 24,
                            ),
                            backgroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                          label: const Text(
                            'Modifier le numéro',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Lien d'aide
                      TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                "Aide",
                                style: TextStyle(color: _primaryColor),
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Si vous n'avez pas reçu le code :",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    "1. Vérifiez que votre numéro est correct",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  Text(
                                    "2. Attendez le délai et cliquez sur 'Renvoyer le code'",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  Text(
                                    "3. Vérifiez vos messages SMS",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    "OK",
                                    style: TextStyle(color: _primaryColor),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(
                          "Je n'ai pas reçu de code",
                          style: TextStyle(
                            color: _primaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Information de sécurité
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Colors.grey.shade600,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Le code est valide pendant 90 secondes",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Footer
                  Text(
                    "Votre sécurité est notre priorité",
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
