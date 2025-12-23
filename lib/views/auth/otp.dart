import 'dart:async';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/home.dart';
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String password;

  const OtpScreen({super.key, required this.email, required this.password});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  Timer? _timer;
  int _secondsRemaining = 90;
  bool _isResendEnabled = false;
  bool _isVerifying = false;
  AnimationController? _controller;
  Animation<double>? _scaleAnimation;
  final TextEditingController _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoResend();
    });
  }

  void _initAnimations() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller!, curve: Curves.easeOutBack));
    _controller!.forward();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _secondsRemaining = 90;
    _isResendEnabled = false;
    _timer?.cancel();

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

  Future<void> _autoResend() async {
    await _resendCode();
  }

  Future<void> _resendCode() async {
    try {
      final data = await _databaseHelper.resend(widget.email);
      if (data['success'] == true) {
        Toast().successToast(context, data['message']);
        _startTimer();
      } else {
        Toast().errorToast(context, data['message']);
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur lors de l\'envoi du code');
    }
  }

  Future<void> _verifyCode(String code) async {
    if (_isVerifying) return;

    setState(() => _isVerifying = true);

    try {
      final deviceInfoPlugin = DeviceInfoPlugin();
      final deviceInfo = await deviceInfoPlugin.deviceInfo;
      final allInfo = deviceInfo.data;
      final data = await _databaseHelper.loginUser(
        widget.email,
        widget.password,
        code,
        allInfo,
      );

      if (data['success'] == true) {
        Toast().successToast(context, 'Vérification réussie !');
        await Future.delayed(const Duration(milliseconds: 500));
        Helper.nextPage(context, const HomePage());
      } else {
        Toast().errorToast(
          context,
          data['message'] ?? 'Le code OTP est incorrect',
        );
        setState(() => _isVerifying = false);
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur de vérification');
      setState(() => _isVerifying = false);
    }
  }

  String _formatTime() {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: TextStyle(
        fontSize: 20,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
    );

    // Widget de chargement pendant l'initialisation
    if (_controller == null || _scaleAnimation == null) {
      return Scaffold(
        body: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.blueAccent, AppColors.blueAccent],
            ),
          ),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.green),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.blueAccent, AppColors.blueAccent],
          ),
          image: DecorationImage(
            image: AssetImage('${CommonVariable.imgRoute}design.png'),
            fit: BoxFit.cover,
            opacity: 0.6,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: AnimatedBuilder(
                animation: _controller!,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation!.value,
                    child: child,
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Header avec logo
                    Container(
                      margin: const EdgeInsets.only(bottom: 40),
                      child: Column(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.green,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.green.withOpacity(0.2),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.security_rounded,
                              size: 50,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "Vérification OTP",
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 28,
                              fontFamily: 'Roboto-Bold',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Vérification de sécurité",
                            style: TextStyle(
                              color: AppColors.barBg,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Message d'information
                    Container(
                      padding: const EdgeInsets.all(20),
                      margin: const EdgeInsets.only(bottom: 30),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.blueFonce.withOpacity(0.3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.purple.withOpacity(0.05),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            "Code envoyé à",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.black.withOpacity(0.6),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.email,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.green,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Saisissez le code de vérification reçu par SMS, email ou notification",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.black.withOpacity(0.7),
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Champ OTP
                    Center(
                      child: Pinput(
                        length: 4,
                        controller: _pinController,
                        onCompleted: _verifyCode,
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: defaultPinTheme.copyDecorationWith(
                          border: Border.all(color: AppColors.blue, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.blue.withOpacity(0.2),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        submittedPinTheme: defaultPinTheme.copyDecorationWith(
                          border: Border.all(color: AppColors.green, width: 2),
                          color: AppColors.green,
                        ),
                        errorPinTheme: defaultPinTheme.copyDecorationWith(
                          border: Border.all(color: AppColors.red),
                          color: AppColors.red.withOpacity(0.1),
                        ),
                        validator: (value) {
                          if (value == null || value.length < 4) {
                            return 'Code secret incomplet';
                          }
                          return null;
                        },
                        showCursor: true,
                        cursor: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          width: 2,
                          height: 22,
                          color: AppColors.green,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Indicateur de vérification
                    if (_isVerifying)
                      Column(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.only(bottom: 20),
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.green,
                              ),
                            ),
                          ),
                          Text(
                            'Vérification en cours...',
                            style: TextStyle(
                              color: AppColors.barBg,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),

                    // Timer et bouton de renvoi
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.blueFonce.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                color: _isResendEnabled
                                    ? AppColors.green
                                    : AppColors.marron,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isResendEnabled
                                    ? "Prêt pour un nouveau code"
                                    : "Réessayer dans ${_formatTime()}",
                                style: TextStyle(
                                  color: _isResendEnabled
                                      ? AppColors.green
                                      : AppColors.marron,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isResendEnabled ? _resendCode : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isResendEnabled
                                    ? AppColors.blue
                                    : AppColors.iconGray,
                                foregroundColor: AppColors.white,
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 20),
                              label: const Text(
                                'Renvoyer le code',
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

                    const SizedBox(height: 30),

                    // Bouton Retour
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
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

                    const SizedBox(height: 30),

                    // Message de sécurité
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.blueFonce.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.blueFonce.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.blue,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Pour des raisons de sécurité, ce code n'est valable que 90 secondes",
                              style: TextStyle(
                                color: AppColors.barBg,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
