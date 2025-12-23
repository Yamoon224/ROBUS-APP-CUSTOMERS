import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/home.dart';
import 'package:robus/widets/toast.dart';
import '../../widets/response.dart';

class UpdatePinPage extends StatefulWidget {
  final String firstname;
  final String lastname;
  final String email;
  final String oldPin;
  final File? picture;

  const UpdatePinPage({
    super.key,
    required this.firstname,
    required this.lastname,
    required this.email,
    required this.oldPin,
    this.picture,
  });

  @override
  State<UpdatePinPage> createState() => _UpdatePinPageState();
}

class _UpdatePinPageState extends State<UpdatePinPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  final FocusNode _newPinFocus = FocusNode();
  final FocusNode _confirmPinFocus = FocusNode();

  bool _isLoading = false;
  bool _showNewPin = false;
  bool _showConfirmPin = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _newPinFocus.requestFocus();
  }

  @override
  void dispose() {
    _newPinController.dispose();
    _confirmPinController.dispose();
    _newPinFocus.dispose();
    _confirmPinFocus.dispose();
    super.dispose();
  }

  bool _validatePins() {
    if (_newPinController.text.isEmpty || _confirmPinController.text.isEmpty) {
      setState(() => _errorMessage = 'Veuillez saisir les deux codes PIN');
      return false;
    }

    if (_newPinController.text.length != 4 ||
        _confirmPinController.text.length != 4) {
      setState(() => _errorMessage = 'Le code PIN doit contenir 4 chiffres');
      return false;
    }

    if (_newPinController.text == widget.oldPin) {
      setState(
        () => _errorMessage = 'Le nouveau PIN doit être différent de l\'ancien',
      );
      return false;
    }

    if (_newPinController.text != _confirmPinController.text) {
      setState(() => _errorMessage = 'Les codes PIN ne correspondent pas');
      return false;
    }

    setState(() => _errorMessage = '');
    return true;
  }

  Future<void> _submit() async {
    if (!_validatePins()) return;

    setState(() => _isLoading = true);

    try {
      Toast().loading();

      final data = await _databaseHelper.updateUser(
        widget.firstname,
        widget.lastname,
        widget.email,
        widget.oldPin,
        _newPinController.text,
        fileName: widget.picture,
      );

      Response().response(context, data, page: const HomePage());
    } catch (e) {
      Toast().errorToast(context, 'Erreur lors de la modification du PIN');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onPinChanged(String value, bool isConfirm) {
    if (value.length == 4) {
      if (!isConfirm) {
        FocusScope.of(context).requestFocus(_confirmPinFocus);
      }
    }

    // Valider au fur et à mesure
    if (_newPinController.text.isNotEmpty &&
        _confirmPinController.text.isNotEmpty) {
      _validatePins();
    }
  }

  Widget _buildPinSection({
    required String title,
    required String description,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool showPin,
    required VoidCallback onToggleVisibility,
    required Function(String) onChanged,
    bool isConfirm = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 15),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: focusNode.hasFocus
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              width: focusNode.hasFocus ? 2 : 1,
            ),
            boxShadow: focusNode.hasFocus
                ? [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Expanded(
                child: Pinput(
                  controller: controller,
                  focusNode: focusNode,
                  onCompleted: (pin) => onChanged(pin),
                  onChanged: (value) {
                    onChanged(value);
                    if (isConfirm && _errorMessage.isNotEmpty) {
                      _validatePins();
                    }
                  },
                  obscureText: !showPin,
                  length: 4,
                  keyboardType: TextInputType.number,
                  defaultPinTheme: PinTheme(
                    width: 60,
                    height: 60,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  separator: const SizedBox(width: 10),
                  focusedPinTheme: PinTheme(
                    width: 60,
                    height: 60,
                    textStyle: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColor,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  submittedPinTheme: PinTheme(
                    width: 60,
                    height: 60,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: Colors.transparent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  errorPinTheme: PinTheme(
                    width: 60,
                    height: 60,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      border: Border.all(color: Colors.red),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onToggleVisibility,
                icon: Icon(
                  showPin ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.purpleColor, AppColors.purpleColor],
            ),
            image: DecorationImage(
              image: AssetImage('${CommonVariable.imgRoute}design.png'),
              fit: BoxFit.cover,
              opacity: 0.4,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 30),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Nouveau code PIN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Illustration
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      margin: const EdgeInsets.only(bottom: 30),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_reset_rounded,
                        size: 40,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ),

                  // Instructions
                  Center(
                    child: Text(
                      'Choisissez un nouveau code PIN sécurisé',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white.withOpacity(0.95),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Center(
                    child: Text(
                      'Votre code PIN doit être différent de l\'ancien',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Formulaire de PIN
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Nouveau PIN
                        _buildPinSection(
                          title: 'Nouveau code PIN',
                          description:
                              'Saisissez votre nouveau code à 4 chiffres',
                          controller: _newPinController,
                          focusNode: _newPinFocus,
                          showPin: _showNewPin,
                          onToggleVisibility: () =>
                              setState(() => _showNewPin = !_showNewPin),
                          onChanged: (value) => _onPinChanged(value, false),
                        ),

                        const SizedBox(height: 30),

                        // Confirmation PIN
                        _buildPinSection(
                          title: 'Confirmer le code PIN',
                          description:
                              'Resaisissez votre nouveau code pour confirmation',
                          controller: _confirmPinController,
                          focusNode: _confirmPinFocus,
                          showPin: _showConfirmPin,
                          onToggleVisibility: () => setState(
                            () => _showConfirmPin = !_showConfirmPin,
                          ),
                          onChanged: (value) => _onPinChanged(value, true),
                          isConfirm: true,
                        ),

                        const SizedBox(height: 20),

                        // Message d'erreur
                        if (_errorMessage.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  color: Colors.red.shade600,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _errorMessage,
                                    style: TextStyle(
                                      color: Colors.red.shade800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 30),

                        // Conseils de sécurité
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.security_rounded,
                                    color: Colors.blue.shade600,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Conseils de sécurité',
                                    style: TextStyle(
                                      color: Colors.blue.shade800,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '• Évitez les codes simples (1234, 0000)\n'
                                '• N\'utilisez pas votre date de naissance\n'
                                '• Gardez votre code secret confidentiel',
                                style: TextStyle(
                                  color: Colors.blue.shade700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Boutons d'action
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isLoading
                              ? null
                              : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Annuler',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.white,
                            foregroundColor: theme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(
                                      theme.primaryColor,
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.lock_reset_rounded, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Enregistrer',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
