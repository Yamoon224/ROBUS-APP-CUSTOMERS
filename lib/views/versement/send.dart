// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, curly_braces_in_flow_control_structures
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/debug.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/decimal.dart';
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
  TextEditingController firstname = TextEditingController();
  TextEditingController bank_code = TextEditingController();
  TextEditingController guichet_code = TextEditingController();
  TextEditingController num_authers = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController compte = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController numero = TextEditingController();
  late List itemsPays;
  late String userCountry;
  late int countryId;
  String indicatif = '+225';
  double frais = 0.0;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;
  bool _isPageReady = false;
  bool _isLoadingData = false;

  Future<void> search({isReceived = false}) async {
    _debounce?.cancel();
    _isCalculating = false;

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_versement' : 'versement',
        isReceived ? montantRecevoir.text : montantEnvoyer.text,
      );

      frais = double.parse('${data['data']['amount_pay']}');
      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        montantEnvoyer.text = '${data['data']['amount_receive']}';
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

  bool get _isAmountMessage {
    if (montantRecevoir.text.isEmpty) return true;

    return double.tryParse(montantRecevoir.text.replaceAll(',', '.')) == null;
  }

  Future<void> searchVersment({isReceived = false}) async {
    _debounce?.cancel();
    _isCalculating = false;

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_versment' : 'versment',
        isReceived ? montantRecevoir.text : montantEnvoyer.text,
        providerId: widget.item['id'],
      );

      frais = double.parse('${data['data']['amount_pay']}');
      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        montantEnvoyer.text = '${data['data']['amount_receive']}';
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

  Future<void> getPays() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    if (combineProvider.user['country'] == "Côte d'Ivoire") {
      final data = await _databaseHelper.getCountryWhenUserInCI();
      setState((() => itemsPays = data));
    } else {
      final data = await _databaseHelper.getCountryWhenUserNotInCI();
      setState((() => itemsPays = data));
    }
  }

  Future<void> choiceActionCountry(String choice) async {
    setState(() {
      userCountry = choice;
      itemsPays.forEach((element) {
        if (element['name'] == choice) {
          indicatif = element['indecative'];
          countryId = element['id'];
        }
      });
    });
  }

  _submit() async {
    if (_formKey.currentState!.validate()) {
      if (montantEnvoyer.text.isEmpty || montantRecevoir.text.isEmpty) {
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
          type: 'Tresort versement',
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
          phoneVirement: '$indicatif${numero.text}',
          numeroCompteVirement: compte.text,
          firstnameVirement: firstname.text,
          lastnameVirement: lastname.text,
          montantVirement: montantEnvoyer.text,
          providerVirementId: widget.item['id'],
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

  Future<void> _submitVersment() async {
    if (_formKey.currentState!.validate()) {
      if (montantEnvoyer.text.isEmpty || montantRecevoir.text.isEmpty) {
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
          type: 'VersementTwo',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: null,
          bankCode: bank_code.text,
          guichetCode: guichet_code.text,
          numeberAuthers: num_authers.text,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          phoneTransfert: null,
          montantEnvoyerTransfert: null,
          countryTransfertId: null,
          providerTransfertId: null,
          phoneVirement: '$indicatif${numero.text}',
          numeroCompteVirement: compte.text,
          firstnameVirement: firstname.text,
          lastnameVirement: lastname.text,
          montantVirement: montantEnvoyer.text,
          providerVirementId: widget.item['id'],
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

  Future<void> _submitVersement() async {
    if (_formKey.currentState!.validate()) {
      if (montantEnvoyer.text.isEmpty || montantRecevoir.text.isEmpty) {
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
          type: 'VersmentTwo',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: null,
          bankCode: null,
          guichetCode: null,
          numeberAuthers: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          phoneTransfert: null,
          montantEnvoyerTransfert: null,
          countryTransfertId: null,
          providerTransfertId: null,
          phoneVirement: '$indicatif${numero.text}',
          numeroCompteVirement: compte.text,
          firstnameVirement: firstname.text,
          lastnameVirement: lastname.text,
          montantVirement: montantEnvoyer.text,
          providerVirementId: widget.item['id'],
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

  @override
  void initState() {
    super.initState();
    getPays();
    userCountry = 'Pays du destinataire';
    compte = TextEditingController();
    firstname = TextEditingController();
    lastname = TextEditingController();
    numero = TextEditingController();
    montantEnvoyer = TextEditingController();
    montantRecevoir = TextEditingController();
    _initializePageData();
  }

  @override
  void dispose() {
    compte.dispose();
    firstname.dispose();
    lastname.dispose();
    _debounce?.cancel();
    numero.dispose();
    montantEnvoyer.dispose();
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
                const SizedBox(height: 20),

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
                                Icons.phone_android_rounded,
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
                                  'Versement bancaire',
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
                    child: widget.item['id'] != 11
                        ? _buildVersementForm(combineProvider)
                        : _buildVirementForm(combineProvider),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Formulaire pour les versements
  Widget _buildVersementForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.item['id'] == 108 ||
              widget.item['id'] == 109 ||
              widget.item['id'] == 110 ||
              widget.item['id'] == 111 ||
              widget.item['id'] == 112 ||
              widget.item['id'] == 113 ||
              widget.item['id'] == 114 ||
              widget.item['id'] == 115 ||
              widget.item['id'] == 116 ||
              widget.item['id'] == 117 ||
              widget.item['id'] == 118 ||
              widget.item['id'] == 119 ||
              widget.item['id'] == 11 ||
              widget.item['id'] == 12 ||
              widget.item['id'] == 120) ...[
            CustomTextField(
              controller: compte,
              label: 'N° du compte',
              hintText: 'Ex: AB1234567890',
              maxLength: 12,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
                LengthLimitingTextInputFormatter(12),
              ],
              isRequired: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez saisir le numéro de compte';
                }

                final cleanValue = value.replaceAll(' ', '').toUpperCase();

                if (cleanValue.length != 12) {
                  return 'Le numéro de compte doit contenir exactement 12 caractères\n(actuellement: ${cleanValue.length})';
                }

                return null;
              },
              onChanged: (value) {
                // Optionnel : formater en temps réel
                if (value.length <= 12) {
                  setState(() {
                    // Mettre à jour l'affichage si nécessaire
                  });
                }
              },
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: bank_code,
              label: 'Code banque',
              hintText: 'Ex: CI30001',
              maxLength: 5,
              showCounter: true,
              keyboardType: TextInputType.text,
              isRequired: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le code banque est obligatoire';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),

            CustomTextField(
              controller: guichet_code,
              label: 'Code Guichet',
              hintText: 'Ex: 30001 (5 chiffres)',
              maxLength: 5,
              showCounter: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              isRequired: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le code Guichet est obligatoire';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: num_authers, // Renommez pour plus de clarté
              label: 'Clé RIB',
              hintText: 'Ex: 01, 25, 89 (2 chiffres)',
              maxLength: 2,
              showCounter: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2), // Corrigé: 2 au lieu de 5
              ],
              isRequired: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La clé RIB est obligatoire';
                }

                final cleanValue = value.trim();

                // La clé RIB doit être entre 1 et 2 chiffres, et être un nombre valide
                if (cleanValue.isEmpty || cleanValue.length > 2) {
                  return 'La clé RIB doit contenir 1 ou 2 chiffres';
                }

                // Vérifier que c'est un nombre entre 1 et 97 (clé RIB valide)
                try {
                  final keyValue = int.parse(cleanValue);
                  if (keyValue < 1 || keyValue > 97) {
                    return 'La clé RIB doit être comprise entre 01 et 97';
                  }
                } catch (e) {
                  return 'La clé RIB doit être un nombre valide';
                }

                return null;
              },
              onChanged: (value) {
                // Formatage automatique : ajouter un 0 devant si un seul chiffre
                if (value.length == 1 && value != '0') {
                  final intValue = int.tryParse(value);
                  if (intValue != null && intValue < 10) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      num_authers.value = num_authers.value.copyWith(
                        text: '0$value',
                        selection: TextSelection.collapsed(offset: 2),
                      );
                    });
                  }
                }
              },
            ),
          ],

          const SizedBox(height: 10),

          CustomTextField(
            controller: firstname,
            label: 'Nom & Prénom',
            keyboardType: TextInputType.text,
            // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),

          if (widget.item['id'] != 108 &&
              widget.item['id'] != 109 &&
              widget.item['id'] != 110 &&
              widget.item['id'] != 111 &&
              widget.item['id'] != 112 &&
              widget.item['id'] != 113 &&
              widget.item['id'] != 114 &&
              widget.item['id'] != 115 &&
              widget.item['id'] != 116 &&
              widget.item['id'] != 117 &&
              widget.item['id'] != 118 &&
              widget.item['id'] != 119 &&
              widget.item['id'] != 11 &&
              widget.item['id'] != 12 &&
              widget.item['id'] != 120) ...[
            CustomTextField(
              controller: numero,
              label: 'Numéro de téléphone',
              isRequired: true,
              keyboardType: TextInputType.number,
              prefix: '${combineProvider.user['indicative']} ',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
          ],

          const SizedBox(height: 10),

          CustomTextField(
            controller: montantEnvoyer,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            isRequired: true,
            onChanged: (value) {
              _debounce?.cancel();

              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  _isCalculating = false;
                  _hasAmountError = false;
                });
                return;
              }

              _debounce = Timer(const Duration(milliseconds: 500), () {
                if (!mounted) return;
                if (widget.item['id'] == 108 ||
                    widget.item['id'] == 109 ||
                    widget.item['id'] == 110 ||
                    widget.item['id'] == 111 ||
                    widget.item['id'] == 112 ||
                    widget.item['id'] == 113 ||
                    widget.item['id'] == 114 ||
                    widget.item['id'] == 115 ||
                    widget.item['id'] == 116 ||
                    widget.item['id'] == 117 ||
                    widget.item['id'] == 118 ||
                    widget.item['id'] == 119 ||
                    widget.item['id'] == 11 ||
                    widget.item['id'] == 12 ||
                    widget.item['id'] == 120) {
                  searchVersment();
                } else {
                  search();
                }
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),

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

          if (widget.item['id'] != 108 &&
              widget.item['id'] != 109 &&
              widget.item['id'] != 110 &&
              widget.item['id'] != 111 &&
              widget.item['id'] != 112 &&
              widget.item['id'] != 113 &&
              widget.item['id'] != 114 &&
              widget.item['id'] != 115 &&
              widget.item['id'] != 116 &&
              widget.item['id'] != 117 &&
              widget.item['id'] != 118 &&
              widget.item['id'] != 119 &&
              widget.item['id'] != 11 &&
              widget.item['id'] != 12 &&
              widget.item['id'] != 120) ...[
            _buildFeesDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          if (widget.item['id'] == 108 ||
              widget.item['id'] == 109 ||
              widget.item['id'] == 110 ||
              widget.item['id'] == 111 ||
              widget.item['id'] == 112 ||
              widget.item['id'] == 113 ||
              widget.item['id'] == 114 ||
              widget.item['id'] == 115 ||
              widget.item['id'] == 116 ||
              widget.item['id'] == 117 ||
              widget.item['id'] == 118 ||
              widget.item['id'] == 11 ||
              widget.item['id'] == 12 ||
              widget.item['id'] == 119 ||
              widget.item['id'] == 120) ...[
            _buildFeesVersmentDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          CustomPaymentButton(
            onPressed: (_isAmountMessage)
                ? null
                : widget.item['id'] == 108 ||
                      widget.item['id'] == 109 ||
                      widget.item['id'] == 110 ||
                      widget.item['id'] == 111 ||
                      widget.item['id'] == 112 ||
                      widget.item['id'] == 113 ||
                      widget.item['id'] == 114 ||
                      widget.item['id'] == 115 ||
                      widget.item['id'] == 116 ||
                      widget.item['id'] == 117 ||
                      widget.item['id'] == 118 ||
                      widget.item['id'] == 119 ||
                      widget.item['id'] == 11 ||
                      widget.item['id'] == 12 ||
                      widget.item['id'] == 120
                ? _submitVersment
                : _submit,
            label: _isAmountMessage
                ? 'Montant invalide'
                : 'Recharger maintenant',
            icon: Icons.payment,
          ),
        ],
      ),
    );
  }

  Widget _buildVirementForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: compte,
            label: 'N° du compte',
            hintText: 'Ex: AB1234567890',
            maxLength: 12,
            keyboardType: TextInputType.text,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
              LengthLimitingTextInputFormatter(12),
            ],
            isRequired: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez saisir le numéro de compte';
              }

              final cleanValue = value.replaceAll(' ', '').toUpperCase();

              if (cleanValue.length != 12) {
                return 'Le numéro de compte doit contenir exactement 12 caractères\n(actuellement: ${cleanValue.length})';
              }

              return null;
            },
            onChanged: (value) {
              // Optionnel : formater en temps réel
              if (value.length <= 12) {
                setState(() {
                  // Mettre à jour l'affichage si nécessaire
                });
              }
            },
          ),

          const SizedBox(height: 15),

          CustomTextField(
            controller: firstname,
            label: 'Nom',
            keyboardType: TextInputType.text,
            // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 15),

          CustomTextField(
            controller: lastname,
            label: 'Prénom',
            keyboardType: TextInputType.text,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 15),

          CustomTextField(
            controller: numero,
            label: 'Numéro de téléphone',
            isRequired: true,
            keyboardType: TextInputType.number,
            prefix: '${combineProvider.user['indicative']} ',
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 15),

          CustomTextField(
            controller: montantEnvoyer,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            isRequired: true,
            onChanged: (value) {
              _debounce?.cancel();

              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  _isCalculating = false;
                  _hasAmountError = false;
                });
                return;
              }

              _debounce = Timer(const Duration(milliseconds: 500), () {
                if (!mounted) return;
                search();
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),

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

          _buildFeesDetails(combineProvider),

          const SizedBox(height: 32),

          CustomPaymentButton(
            onPressed: _submitVersement,
            label: 'Recharger maintenant',
            icon: Icons.payment,
          ),
        ],
      ),
    );
  }

  Widget _buildFeesVersmentDetails(CombineProvider combineProvider) {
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
