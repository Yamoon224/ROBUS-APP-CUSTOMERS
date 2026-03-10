// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/decimal.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/image_selector.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../providers/combine.dart';
import '../../widets/lock.dart';

class SendOperatorPage extends StatefulWidget {
  final item;

  const SendOperatorPage({super.key, required this.item});

  @override
  State<SendOperatorPage> createState() => _SendOperatorPageState();
}

class _SendOperatorPageState extends State<SendOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController identifiant = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController full_name_push = TextEditingController();
  double frais = 0.0;
  double frais1 = 0.0;
  XFile? _image;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;
  bool _isPageReady = false;
  bool _isLoadingData = false;
  bool _isButtonDisabled = false;
  String? _lastErrorMessage;
  bool _isSearching = false;
  Timer? _searchDebounceTimer;

  Future<void> search({bool isReceived = false}) async {
    final montantValue = isReceived ? montantRecevoir.text : montant.text;

    if (montantValue.isEmpty) {
      _resetFields();
      return;
    }

    // Éviter les recherches simultanées
    if (_isSearching) return;

    setState(() => _isSearching = true);

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_rechargement' : 'rechargement',
        montantValue,
      );

      if (!mounted) return;

      // Vérifier le succès de la requête
      if (data['success'] == false) {
        _handleError(data['message']);
        return;
      }

      // Vérifier que data['data'] existe
      if (data['data'] == null) {
        _handleError('Données invalides, vérifiez le montant saisi');
        return;
      }

      final responseData = data['data'];

      // Fonction utilitaire pour parser en toute sécurité
      double parseAmount(dynamic value, {double defaultValue = 0.0}) {
        if (value == null) return defaultValue;

        String stringValue = value.toString().trim();

        if (stringValue.isEmpty || stringValue.contains(RegExp(r'[a-zA-Z]'))) {
          return defaultValue;
        }

        try {
          return double.parse(stringValue);
        } catch (e) {
          return defaultValue;
        }
      }

      setState(() {
        // Parser en toute sécurité
        frais = parseAmount(responseData['amount_pay']);
        frais1 = parseAmount(responseData['amount_send']);

        // Vérifier que les montants parsés sont > 0 pour activer le bouton
        _isButtonDisabled = frais <= 0 || frais1 <= 0;

        // Mettre à jour les champs de texte
        if (!isReceived) {
          String receiveValue =
              responseData['amount_receive']?.toString() ?? '';
          if (receiveValue.isNotEmpty &&
              !receiveValue.contains(RegExp(r'[a-zA-Z]'))) {
            montantRecevoir.text = receiveValue;
          }
        } else {
          String sendValue = responseData['amount_receive']?.toString() ?? '';
          if (sendValue.isNotEmpty &&
              !sendValue.contains(RegExp(r'[a-zA-Z]'))) {
            montant.text = sendValue;
          }
        }

        // Réinitialiser le message d'erreur
        _lastErrorMessage = null;
      });
    } catch (e) {
      if (mounted) {
        _handleError('Erreur de traitement des données');
      }
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }
  

    void _resetFields() {
    setState(() {
      frais = 0.0;
      frais1 = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
      _isButtonDisabled = true;
      _lastErrorMessage = null;
    });
  }

    void _handleError(String message) {
    // Réinitialiser les frais
    setState(() {
      frais = 0.0;
      frais1 = 0.0;
    });

    // Afficher le message seulement s'il est différent du dernier
    if (_lastErrorMessage != message && mounted) {
      _lastErrorMessage = message;
      ScaffoldMessenger.of(context).clearSnackBars(); // Important : efface les anciens messages
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
  
  Future<void> searchForPush({isReceived = false, String name = ''}) async {
    _debounce?.cancel();
    _isCalculating = false;

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_push' : 'push',
        isReceived ? montantRecevoir.text : montant.text,
        providerId: widget.item['id'],
      );

      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');

      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        montant.text = '${data['data']['amount_receive']}';
      }
      _hasAmountError = false;
    } catch (e) {
      _hasAmountError = true;
      _amountErrorText = 'Erreur de connexion';
    } finally {
      _debounce?.cancel();
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  Future<void> searchForDjamo({isReceived = false, String name = ''}) async {
    _debounce?.cancel();
    _isCalculating = false;

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_djamo' : 'djamo',
        isReceived ? montantRecevoir.text : montant.text,
        providerId: widget.item['id'],
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');

      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        montant.text = '${data['data']['amount_receive']}';
      }
      _hasAmountError = false;
    } catch (e) {
      _hasAmountError = true;
      _amountErrorText = 'Erreur de connexion';
    } finally {
      _debounce?.cancel();
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  Future<void> _selectImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (pickedImage != null) {
      setState(() => _image = pickedImage);
    }
  }

  Future<void> _showImageSourceDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sélectionner une image'),
        content: const Text('Choisissez la source de l\'image'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _selectImage(ImageSource.gallery);
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.photo_library_outlined),
                SizedBox(width: 8),
                Text('Galerie'),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _selectImage(ImageSource.camera);
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.camera_alt_outlined),
                SizedBox(width: 8),
                Text('Caméra'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (montant.text.isEmpty || montantRecevoir.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez saisir un montant valide'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_hasAmountError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_amountErrorText),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Rechargement carte',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          phoneTransfert: null,
          montantEnvoyerTransfert: null,
          countryTransfertId: null,
          providerTransfertId: null,
          phoneVirement: null,
          numeroCompteVirement: null,
          firstnameVirement: null,
          lastnameVirement: null,
          montantVirement: null,
          providerVirementId: null,
          identifiantRechargement: identifiant.text,
          montantRechargement: montant.text,
          nomRechargement: name.text,
          providerRechargementId: widget.item['id'],
          numeroCommander: null,
          emailCommander: null,
          addressCommander: null,
          rectoCommander: null,
          versoCommander: null,
          providerCommander: null,
          phoneCredit: null,
          montantCredit: null,
          providerCreditId: null,
          countryCommanderId: null,
          countryCreditId: null,
          countryEnvoyerId: null,
          countryFactureId: null,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    } else
      Toast().errorToast(context, 'Oups ! tous les champs sont requis');
  }

  Future<void> _submitPush() async {
    if (_formKey.currentState!.validate()) {
      if (montant.text.isEmpty || montantRecevoir.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez saisir un montant valide'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_hasAmountError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_amountErrorText),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Push',
          phoneEnvoyer: phone.text,
          montantEnvoyer: montant.text,
          providerEnvoiId: widget.item['id'],
          nameFacture: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          fullName: full_name_push.text,
          phoneTransfert: null,
          montantEnvoyerTransfert: null,
          countryTransfertId: null,
          providerTransfertId: null,
          phoneVirement: null,
          numeroCompteVirement: null,
          firstnameVirement: null,
          lastnameVirement: null,
          montantVirement: null,
          providerVirementId: null,
          identifiantRechargement: null,
          montantRechargement: null,
          nomRechargement: null,
          providerRechargementId: null,
          numeroCommander: null,
          emailCommander: null,
          addressCommander: null,
          rectoCommander: null,
          versoCommander: null,
          providerCommander: null,
          phoneCredit: null,
          montantCredit: null,
          providerCreditId: null,
          countryCommanderId: null,
          countryCreditId: null,
          countryEnvoyerId: null,
          countryFactureId: null,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    }
  }

  Future<void> _submitDjamo() async {
    if (_formKey.currentState!.validate()) {
      if (_image == null) {
        Toast().errorToast(context, 'Veuillez ajouter les photos de la carte');
        return;
      }

      if (montant.text.isEmpty || montantRecevoir.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez saisir un montant valide'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_hasAmountError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_amountErrorText),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Djamo',
          phoneEnvoyer: phone.text,
          rectoCommander: File(_image!.path),
          montantEnvoyer: montant.text,
          providerEnvoiId: widget.item['id'],
          nameFacture: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          fullName: full_name_push.text,
          phoneTransfert: null,
          montantEnvoyerTransfert: null,
          countryTransfertId: null,
          providerTransfertId: null,
          phoneVirement: null,
          numeroCompteVirement: null,
          firstnameVirement: null,
          lastnameVirement: null,
          montantVirement: null,
          providerVirementId: null,
          identifiantRechargement: null,
          montantRechargement: null,
          nomRechargement: null,
          providerRechargementId: null,
          numeroCommander: null,
          emailCommander: null,
          addressCommander: null,
          versoCommander: null,
          providerCommander: null,
          phoneCredit: null,
          montantCredit: null,
          providerCreditId: null,
          countryCommanderId: null,
          countryCreditId: null,
          countryEnvoyerId: null,
          countryFactureId: null,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    identifiant = TextEditingController();
    montant = TextEditingController();
    name = TextEditingController();
    montantRecevoir = TextEditingController();
    _initializePageData();
  }

  @override
  void dispose() {
    identifiant.dispose();
    montant.dispose();
    name.dispose();
    _debounce?.cancel();
    montantRecevoir.dispose();
    super.dispose();
  }

  Future<void> _initializePageData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingData = true;
      _isPageReady = false;
    });

    try {
      // Pré-charger les données initiales si nécessaire
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      debugPrint('Erreur d\'initialisation: $e');
    } finally {
      if (mounted) {
        await Future.delayed(
          const Duration(milliseconds: 300),
        ); // Délai minimal pour éviter le flash
        setState(() {
          _isLoadingData = false;
          _isPageReady = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (!_isPageReady) {
      return Scaffold(
        appBar: const NavBar(back: true),
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                color: AppColors.purpleColor,
                strokeWidth: 3,
              ),
              const SizedBox(height: 20),
              Text(
                'Chargement...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Préparation de la recharge ${widget.item['name']}',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const NavBar(back: true),
      body: NotificationListener<OverscrollIndicatorNotification>(
        onNotification: (overScroll) {
          overScroll.disallowIndicator();
          return false;
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.purpleColor.withOpacity(0.3),
                AppColors.purpleColor.withOpacity(0.3),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),

            child: Column(
              children: [
                const Solde(),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.payment,
                                color: colorScheme.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.item['name'] ?? 'Opérateur',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.item == null
                                      ? 'Commande de carte'
                                      : 'Rechargement de carte',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.network(
                              widget.item['image'] ?? '',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.phone_android_rounded,
                                  color: colorScheme.primary,
                                  size: 28,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Form(
                  key: _formKey,
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: _buildReloadForm(combineProvider),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReloadForm(CombineProvider combineProvider) {
    String providerName = (widget.item['name'] ?? '')
        .toString()
        .trim()
        .toUpperCase();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.item['name'] == 'Push' ||
              widget.item['name'] == 'Djamo') ...[
            CustomTextField(
              controller: phone,
              label: 'Numéro de téléphone',
              prefix: '${combineProvider.user['indicative']} ',
              keyboardType: TextInputType.text,
              validator: (value) => value == null || value.isEmpty
                  ? 'Le champs ne peut pas être vide !'
                  : null,
            ),
            const SizedBox(height: 10),

            CustomTextField(
              controller: full_name_push,
              label: 'Nom & Prénom',
              keyboardType: TextInputType.text,
              validator: (value) => value == null || value.isEmpty
                  ? 'Le champs ne peut pas être vide!'
                  : null,
            ),
            const SizedBox(height: 10),
          ],

          // --- IDENTIFIANT + NOM POUR LES AUTRES PROVIDERS ---
          if (widget.item['name'] != 'Push' &&
              widget.item['name'] != 'Djamo') ...[
            CustomTextField(
              controller: identifiant,
              label: 'ID de carte',
              hintText: 'Ex: AB12CD3456 (10 caractères)',
              maxLength: 10,
              showCounter: true,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[A-Za-z0-9]'),
                ), // Lettres ET chiffres
                LengthLimitingTextInputFormatter(10),
              ],
              textCapitalization:
                  TextCapitalization.characters, // Majuscules automatiques
              isRequired: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le numéro d\'identification est obligatoire';
                }

                final cleanValue = value
                    .trim()
                    .toUpperCase(); // Normaliser en majuscules

                if (cleanValue.length != 10) {
                  final diff = (cleanValue.length - 10).abs();

                  if (cleanValue.length < 10) {
                    return '''
ID de carte incomplet

Requis : 10 caractères
Saisi : ${cleanValue.length} caractère${cleanValue.length > 1 ? 's' : ''}
Manquant : $diff caractère${diff > 1 ? 's' : ''}

Le code se trouve au dos de votre carte.
Il est composé de 10 caractères (lettres et/ou chiffres).
''';
                  } else {
                    return '''
ID de carte trop long

Requis : 10 caractères
Saisi : ${cleanValue.length} caractère${cleanValue.length > 1 ? 's' : ''}
En trop : $diff caractère${diff > 1 ? 's' : ''}

Vérifiez le code au dos de votre carte.
Il doit contenir exactement 10 caractères.
''';
                  }
                }

                // Validation du format : lettres majuscules et chiffres uniquement
                if (!RegExp(r'^[A-Z0-9]{10}$').hasMatch(cleanValue)) {
                  return '''
                        Caractères non autorisés

                        Le code ne doit contenir que :
                        • Lettres majuscules (A-Z)
                        • Chiffres (0-9)

                        Caractères interdits :
                        • Lettres minuscules
                        • Espaces, symboles, accents
                        • Caractères spéciaux

                        Veuillez corriger votre saisie.
                        ''';
                }

                return null;
              },
              onChanged: (value) {
                // Convertir automatiquement en majuscules
                if (value.isNotEmpty && value != value.toUpperCase()) {
                  final cursorPos = identifiant.selection.base.offset;
                  identifiant.value = identifiant.value.copyWith(
                    text: value.toUpperCase(),
                    selection: TextSelection.collapsed(offset: cursorPos),
                  );
                }
              },
            ),
            const SizedBox(height: 10),

            CustomTextField(
              controller: name,
              label: 'Nom & Prénom',
              keyboardType: TextInputType.text,
              validator: (value) => value == null || value.isEmpty
                  ? 'Le champs ne peut pas être vide!'
                  : null,
            ),
            const SizedBox(height: 10),
          ],

          // --- IMAGE POUR DJAMO ---
          if (widget.item['name'] == 'Djamo') ...[
            ImageSelector(
              label: 'Image code QR',
              image: _image,
              onTap: _showImageSourceDialog,
            ),
            const SizedBox(height: 10),
          ],

          // --- MONTANT ---
          CustomTextField(
            controller: montant,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: TextInputType.number,
            onChanged: (value) {
              _debounce?.cancel();

              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  frais1 = 0.0;
                  _isCalculating = false;
                  _hasAmountError = false;
                });
                return;
              }

              _debounce = Timer(const Duration(milliseconds: 500), () {
                if (!mounted) return;
                if (widget.item['name'] == 'Push') {
                  searchForPush();
                } else if (widget.item['name'] == 'Djamo') {
                  searchForDjamo();
                } else {
                  search();
                }
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty)
                return 'Le champs ne peut pas être vide!';
              if (int.parse(value) < 2000)
                return 'Minimum 2000 ${combineProvider.currencie} !';
              return null;
            },
          ),
          const SizedBox(height: 10),

          // --- MONTANT A RECEVOIR ---
          Stack(
            children: [
              CustomTextField(
                controller: montantRecevoir,
                label: 'Montant à recevoir',
                readOnly: true,
                keyboardType: Decimal().keyboardType,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez d\'abord saisir un montant';
                  }
                  if (_hasAmountError) {
                    return _amountErrorText;
                  }
                  return null;
                },
              ),
              if (_isCalculating)
                Positioned(
                  right: 16,
                  top: 16,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.purpleColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // --- FEES PUSH ---
          if (widget.item['name'] == 'Push') ...[
            _buildFeesPushDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          // --- FEES DJAMO ---
          if (widget.item['name'] == 'Djamo') ...[
            _buildFeesDjamoDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          if (widget.item['name'] != 'Push' &&
              widget.item['name'] != 'Djamo') ...[
            _buildFeesDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          if (widget.item['name'] == 'Djamo') ...[
            CustomPaymentButton(
              onPressed: _submitDjamo,
              label: widget.item['name'] == 'Djamo'
                  ? 'Recharger Djamo'
                  : widget.item['name'] == 'Push'
                  ? 'Envoyer avec Push'
                  : 'Recharger maintenant',
              icon: widget.item['name'] == 'Djamo'
                  ? Icons.account_balance_wallet
                  : widget.item['name'] == 'Push'
                  ? Icons.send
                  : Icons.payment,
            ),
          ],

          if (widget.item['name'] != 'Djamo') ...[
            CustomPaymentButton(
              onPressed: widget.item['name'] == 'Push' ? _submitPush : _submit,
              label: widget.item['name'] == 'Djamo'
                  ? 'Recharger Djamo'
                  : widget.item['name'] == 'Push'
                  ? 'Envoyer avec Push'
                  : 'Recharger maintenant',
              icon: widget.item['name'] == 'Djamo'
                  ? Icons.account_balance_wallet
                  : widget.item['name'] == 'Push'
                  ? Icons.send
                  : Icons.payment,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeesDjamoDetails(CombineProvider combineProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          FeeRow(
            label: "Frais d'operation : ",
            value: '$frais ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildFeesPushDetails(CombineProvider combineProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          FeeRow(
            label: "Frais d'operation : ",
            value: '$frais ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildFeesDetails(CombineProvider combineProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          FeeRow(
            label: "Frais d'operation : ",
            value: '$frais ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
