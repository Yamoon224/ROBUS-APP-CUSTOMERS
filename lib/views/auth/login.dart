// ignore_for_file: prefer_typing_uninitialized_variables, use_build_context_synchronously, curly_braces_in_flow_control_structures

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pinput/pinput.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/views/auth/otp.dart';
import 'package:robus/views/auth/password.dart';
import 'package:robus/views/auth/register.dart';
import 'package:robus/views/home.dart';
import 'package:robus/widets/toast.dart';
import '../../widets/response.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginPage extends StatefulWidget {
  static const routeName = '/login';
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _pinFocus = FocusNode();
  final TextEditingController _phoneController = TextEditingController();
  bool _showCountrySearch = false;
  var indicatif;
  List<Map<String, dynamic>> _countries = []; // Chargez vos pays ici
  List<Map<String, dynamic>> _filteredCountries = [];
  final TextEditingController _countrySearchController =
      TextEditingController();

  // Authentification biométrique
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Variables pour la biométrie
  bool _supportsBiometrics = false;
  List<BiometricType> _availableBiometrics = [];
  bool _hasStoredCredentials = false;
  bool _isBiometricLoading = false;
  bool _showBiometricOption = false;
  String? _storedPhone;
  String? _storedPin;

  // Variables du formulaire
  String pinCode = '';
  bool _obscurePin = true;
  bool _isSubmitting = false;
  PhoneNumber _phoneNumber = PhoneNumber(isoCode: 'CI', dialCode: '+225');
  String? _phoneNumberError;

  void choiceActionCountryCodePicker(String choice) async {
    setState(() => indicatif = choice);
  }

  void _showCountrySearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sélectionner un pays'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Champ de recherche
              TextField(
                controller: _countrySearchController,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un pays...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  // Implémentez la logique de filtrage
                },
              ),

              // Liste des pays
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredCountries.length,
                  itemBuilder: (context, index) {
                    final country = _filteredCountries[index];
                    return ListTile(
                      leading: Text(country['flag']),
                      title: Text(country['name']),
                      trailing: Text(country['dialCode']),
                      onTap: () {
                        setState(() {
                          _phoneNumber = PhoneNumber(
                            isoCode: country['isoCode'],
                            dialCode: country['dialCode'],
                          );
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Initialiser les fonctionnalités biométriques
  Future<void> _initBiometric() async {
    try {
      // Vérifier si l'appareil supporte la biométrie
      _supportsBiometrics = await _localAuth.isDeviceSupported();

      if (!_supportsBiometrics) {
        print('Biométrie non supportée par cet appareil');
        return;
      }

      // Vérifier les types de biométrie disponibles
      _availableBiometrics = await _localAuth.getAvailableBiometrics();

      print('Biométrie supportée: $_supportsBiometrics');
      print('Types disponibles: $_availableBiometrics');

      // Vérifier s'il existe des identifiants stockés
      _storedPhone = await _secureStorage.read(key: 'user_phone');
      _storedPin = await _secureStorage.read(key: 'user_pin');

      setState(() {
        _hasStoredCredentials = (_storedPhone != null && _storedPin != null);
        _showBiometricOption =
            _supportsBiometrics &&
            _hasStoredCredentials &&
            _availableBiometrics.isNotEmpty;
      });

      // Si des identifiants sont stockés et que la biométrie est disponible,
      // proposer l'authentification biométrique automatiquement
      if (_showBiometricOption) {
        // Pré-remplir le numéro de téléphone
        if (_storedPhone != null && _phoneController.text.isEmpty) {
          _phoneController.text = _storedPhone!.replaceFirst(
            RegExp(r'^\+\d+ '),
            '',
          );
        }
        _showBiometricDialog();
      }
    } catch (e) {
      print('Erreur initialisation biométrie: $e');
    }
  }

  // Afficher une boîte de dialogue pour proposer la biométrie
  Future<void> _showBiometricDialog() async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Authentification biométrique'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Souhaitez-vous vous connecter avec ${_getBiometricTypeName()} ?',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            if (_availableBiometrics.contains(BiometricType.face))
              const Text('• Face ID'),
            if (_availableBiometrics.contains(BiometricType.fingerprint))
              const Text('• Empreinte digitale'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Plus tard'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _authenticateWithBiometrics();
            },
            child: const Text('Utiliser'),
          ),
        ],
      ),
    );
  }

  // Obtenir le nom du type de biométrie disponible
  String _getBiometricTypeName() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Empreinte digitale';
    } else if (_availableBiometrics.contains(BiometricType.iris)) {
      return 'Reconnaissance de l\'iris';
    }
    return 'Biométrie';
  }

  // Stocker les identifiants après connexion réussie
  Future<void> _storeCredentials(String phone, String pin) async {
    try {
      await _secureStorage.write(key: 'user_phone', value: phone);
      await _secureStorage.write(key: 'user_pin', value: pin);
      setState(() {
        _hasStoredCredentials = true;
        _storedPhone = phone;
        _storedPin = pin;
        _showBiometricOption = _supportsBiometrics && _hasStoredCredentials;
      });
    } catch (e) {
      print('Erreur stockage identifiants: $e');
    }
  }

  // Effacer les identifiants stockés
  Future<void> _clearStoredCredentials() async {
    try {
      await _secureStorage.delete(key: 'user_phone');
      await _secureStorage.delete(key: 'user_pin');
      setState(() {
        _hasStoredCredentials = false;
        _storedPhone = null;
        _storedPin = null;
        _showBiometricOption = false;
      });
    } catch (e) {
      print('Erreur suppression identifiants: $e');
    }
  }

  // Authentification biométrique - CORRIGÉ POUR local_auth 3.0.0
  Future<void> _authenticateWithBiometrics() async {
    if (!_supportsBiometrics || !_hasStoredCredentials) {
      Toast().errorToast(context, 'Biométrie non disponible');
      return;
    }

    setState(() => _isBiometricLoading = true);

    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason:
            'Utilisez votre ${_getBiometricTypeName()} pour vous connecter',
        // stickyAuth: true,         // Anciennement dans AuthenticationOptions
        biometricOnly: true, // Anciennement dans AuthenticationOptions
        // `useErrorDialogs` n'est plus un paramètre disponible dans cette version
      );

      if (didAuthenticate && mounted) {
        // Formater le numéro pour l'affichage
        if (_storedPhone != null) {
          final phoneParts = _storedPhone!.split(' ');
          if (phoneParts.length >= 2) {
            setState(() {
              _phoneNumber = PhoneNumber(
                isoCode: _phoneNumber.isoCode,
                dialCode: phoneParts[0],
              );
              _phoneController.text = phoneParts.sublist(1).join(' ');
            });
          }
        }

        setState(() => pinCode = _storedPin!);

        // Attendre un peu pour que l'utilisateur voit les champs se remplir
        await Future.delayed(const Duration(milliseconds: 300));

        // Soumettre automatiquement
        await _submit();
      } else if (mounted) {
        Toast().errorToast(context, 'Authentification échouée');
      }
    } on Exception catch (e) {
      print('Erreur authentification biométrique: $e');
      if (mounted) {
        Toast().errorToast(context, 'Erreur: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isBiometricLoading = false);
      }
    }
  }


  Future<void> _submit() async {
    // Valider le numéro de téléphone
    if (_phoneNumber.phoneNumber == null || _phoneNumber.phoneNumber!.isEmpty) {
      setState(
        () =>
            _phoneNumberError = 'Veuillez entrer un numéro de téléphone valide',
      );
      return;
    }

    if (pinCode.length < 4) {
      Toast().errorToast(context, 'Veuillez entrer un code secret valide');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _phoneNumberError = null;
    });

    // EasyLoading.show(status: 'Connexion...');

    try {

      final deviceInfoPlugin = DeviceInfoPlugin();

      // Utiliser le numéro de téléphone complet avec indicatif
      final phoneNumber = _phoneNumber.phoneNumber!;
      final data = await _databaseHelper.loginUserCustumers(
        '${_phoneNumber.phoneNumber}',
        pinCode,
      );

      setState(() => _isSubmitting = false);

      if (data.containsKey('catch')) {
        if (data['success']) {
          // Stocker les identifiants pour une future authentification biométrique
          await _storeCredentials(phoneNumber, pinCode);

          // Naviguer vers la page d'accueil
          if (mounted) {
            Helper.nextPage(context, const HomePage());
          }
        } else if (data['message'] ==
            "Changement de dispositif détecté ou données du téléphone incorrectes.") {
          if (mounted) {
            Helper.nextPage(
              context,
              OtpScreen(email: phoneNumber, password: pinCode),
            );
          }
        } else {
          if (mounted) {
            Response().response(context, data, dialog: false);
          }
        }
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      EasyLoading.dismiss();
      if (mounted) {
        Toast().errorToast(context, 'Erreur de connexion. Veuillez réessayer.');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initBiometric();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final primaryColor = Color.fromRGBO(203, 120, 13, 1);

    return Scaffold(
      body: WillPopScope(
        onWillPop: () async => false,
        child: Container(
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
              stops: const [0.0, 0.8],
            ),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: size.height * 0.12),

                  // Logo/Title Section
                  Container(
                    margin: const EdgeInsets.only(bottom: 30),
                    child: Column(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: primaryColor.withOpacity(0.2),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.lock_outlined,
                            size: 30,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "Content de vous revoir !",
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
                          "Connectez-vous pour accéder à votre compte",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Form Section
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 24,
                          spreadRadius: 1,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          spreadRadius: 0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Phone Number Field
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Numéro de téléphone',
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              InternationalPhoneNumberInput(
                                onInputChanged: (PhoneNumber number) {
                                  setState(() {
                                    _phoneNumber = number;
                                    _phoneNumberError = null;
                                  });
                                },
                                onInputValidated: (bool value) {
                                  if (!value) {
                                    setState(() {
                                      _phoneNumberError =
                                          'Numéro de téléphone invalide';
                                    });
                                  } else {
                                    setState(() {
                                      _phoneNumberError = null;
                                    });
                                  }
                                },
                                selectorConfig: SelectorConfig(
                                  selectorType: PhoneInputSelectorType.DIALOG,
                                  showFlags: true,
                                  useEmoji: true,
                                  setSelectorButtonAsPrefixIcon: true,
                                  leadingPadding: 12,
                                ),
                                ignoreBlank: false,
                                autoValidateMode: AutovalidateMode.disabled,
                                initialValue: _phoneNumber,
                                textFieldController: _phoneController,
                                focusNode: _phoneFocus,
                                formatInput: true,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      signed: true,
                                      decimal: true,
                                    ),
                                inputBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: _phoneNumberError != null
                                        ? Colors.red
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                inputDecoration: InputDecoration(
                                  hintText: 'Ex: 07 00 00 00 00',
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 15,
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: primaryColor,
                                      width: 2,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 18,
                                    horizontal: 20,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Ce champ est requis !';
                                  }
                                  return null;
                                },
                              ),
                              if (_phoneNumberError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8,
                                    left: 4,
                                  ),
                                  child: Text(
                                    _phoneNumberError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // PIN Code Field
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Code secret',
                                    style: TextStyle(
                                      color: Colors.grey.shade800,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(
                                        () => _obscurePin = !_obscurePin,
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            _obscurePin
                                                ? Icons.visibility_off
                                                : Icons.visibility,
                                            size: 16,
                                            color: Colors.grey.shade600,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _obscurePin
                                                ? 'Afficher'
                                                : 'Masquer',
                                            style: TextStyle(
                                              color: Colors.grey.shade700,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: Pinput(
                                  length: 4,
                                  focusNode: _pinFocus,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  onCompleted: (pin) =>
                                      setState(() => pinCode = pin),
                                  onChanged: (value) =>
                                      setState(() => pinCode = value),
                                  obscureText: _obscurePin,
                                  defaultPinTheme: PinTheme(
                                    width: 60,
                                    height: 60,
                                    textStyle: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  focusedPinTheme: PinTheme(
                                    width: 60,
                                    height: 60,
                                    textStyle: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: primaryColor.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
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
                                      color: primaryColor.withOpacity(0.05),
                                      border: Border.all(
                                        color: primaryColor.withOpacity(0.3),
                                        width: 1.5,
                                      ),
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
                                      border: Border.all(
                                        color: Colors.red,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.length < 4) {
                                      return 'Code secret incomplet';
                                    }
                                    return null;
                                  },
                                  errorTextStyle: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Mot de passe oublié
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                Helper.nextPage(
                                  context,
                                  const UpdatePassword(),
                                );
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(50, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Code secret oublié ?',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),                         

                            // Bouton de connexion biométrique
                          if (_showBiometricOption && !_isBiometricLoading)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _authenticateWithBiometrics,
                                icon: Icon(
                                  _availableBiometrics.contains(
                                        BiometricType.face,
                                      )
                                      ? Icons.face
                                      : Icons.fingerprint,
                                  color: primaryColor,
                                ),
                                label: Text(
                                  'Déverrouiller avec ${_getBiometricTypeName()}',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: primaryColor,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  backgroundColor: Colors.white,
                                ),
                              ),
                            ),

                          if (_isBiometricLoading)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor.withOpacity(
                                    0.7,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Authentification en cours...',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          if (_showBiometricOption) const SizedBox(height: 16),

                          // Bouton de connexion standard
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isSubmitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 6,
                                shadowColor: primaryColor.withOpacity(0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                  horizontal: 24,
                                ),
                              ),
                              child: _isSubmitting
                                  ? SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.login, size: 22),
                                        const SizedBox(width: 12),
                                        Text(
                                          'Se connecter',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Divider
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: Colors.grey.shade300,
                                  thickness: 1,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  'ou',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: Colors.grey.shade300,
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Lien d'inscription
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 8,
                            children: [
                              Text(
                                'Pas encore de compte ?',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 15,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Helper.nextPage(
                                    context,
                                    const RegisterPage(),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.person_add_alt_1,
                                        size: 16,
                                        color: primaryColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'S\'inscrire',
                                        style: TextStyle(
                                          color: primaryColor,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Footer avec informations de sécurité
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.security_outlined,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Sécurité garantie',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Vos informations sont cryptées et protégées',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_supportsBiometrics)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Authentification biométrique disponible',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Footer Text
                  Text(
                    '© ${DateTime.now().year} Robus. Tous droits réservés.',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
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
