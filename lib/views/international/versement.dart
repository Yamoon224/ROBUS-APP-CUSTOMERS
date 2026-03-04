// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, curly_braces_in_flow_control_structures
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/decimal.dart';
import '../../widets/lock.dart';

class SendVersementOperatorPage extends StatefulWidget {
  final item;
  final userCountry;
  final countryId;
  final indicatif;

  const SendVersementOperatorPage({
    super.key,
    required this.item,
    this.userCountry,
    this.countryId,
    this.indicatif,
  });

  @override
  State<SendVersementOperatorPage> createState() =>
      _SendVersementOperatorPageState();
}

class _SendVersementOperatorPageState extends State<SendVersementOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController bank_code = TextEditingController();
  TextEditingController guichet_code = TextEditingController();
  TextEditingController num_authers = TextEditingController();
  TextEditingController compte = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController numero = TextEditingController();
  late List itemsPays;
  late String userCountry;
  late int countryId;
  var indicatif;
  double frais = 0.0;
  double frais1 = 0.0;
  double commission = 0.0;
  int? _countryId;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;
  int? get selectedCountryId => widget.countryId ?? _countryId;
  Timer? _popupDebounce;
  bool _shouldShowPopup = false;

  Future<void> search({isReceived = false}) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_inter-versement' : 'inter-versement',
        isReceived ? montantRecevoir.text : montantEnvoyer.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      commission = double.parse('${data['data']['amount_commission']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montantEnvoyer.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      commission = 0.0;
      montantEnvoyer.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> searchForVersement({
    isReceived = false,
    String name = '',
  }) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final cid = selectedCountryId;
      if (cid == null) return;

      setState(() {
        _isCalculating = true;
        _hasAmountError = false;
        _amountErrorText = '';
      });

      try {
        final data = await _databaseHelper.search(
          isReceived ? 'received_inter_versment' : 'versment_inter',
          isReceived ? montantRecevoir.text : montantEnvoyer.text,
          country: cid.toString(),
        );

        if (data['success'] == true && data['data'] != null) {
          final amountReceive = data['data']['amount_receive'];

          if (amountReceive is String &&
              (amountReceive.contains('minimum') ||
                  amountReceive.contains('maximum') ||
                  amountReceive.contains('min') ||
                  amountReceive.contains('max'))) {
            setState(() {
              _hasAmountError = true;
              _amountErrorText = amountReceive;
              montantRecevoir.text = '';
              frais1 = 0.0;
              commission = 0.0;
              _isCalculating = false;
            });

            // Afficher un toast avec le message d'erreur
            _popupDebounce = Timer(const Duration(milliseconds: 1000), () {
              if (mounted && _shouldShowPopup) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(amountReceive),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            });

            return;
          }

          // Sinon, traiter normalement
          setState(() {
            montantRecevoir.text = amountReceive.toString();
            frais1 = double.parse('${data['data']['amount_pay']}');
            commission = double.parse('${data['data']['amount_commission']}');
            _hasAmountError = false;
            _isCalculating = false;
          });

          if (!isReceived) {
            montantRecevoir.text = amountReceive.toString();
          } else {
            montantEnvoyer.text = amountReceive.toString();
          }
        } else {
          setState(() {
            _hasAmountError = true;
            _amountErrorText = 'Erreur de calcul du montant';
            _isCalculating = false;
          });
        }
      } catch (e) {
        print('Erreur dans searchForVersement: $e');
        setState(() {
          _hasAmountError = true;
          _amountErrorText = 'Une erreur est survenue';
          _isCalculating = false;
        });
      }

      setState(() {});
    } else {
      setState(() {
        frais1 = 0.0;
        commission = 0.0;
        montantEnvoyer.text = '';
        montantRecevoir.text = '';
        _hasAmountError = false;
        _isCalculating = false;
      });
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

  bool get _isAmountMessage {
    if (montantRecevoir.text.isEmpty) return true;

    return double.tryParse(montantRecevoir.text.replaceAll(',', '.')) == null;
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

  Future<void> _submitVersement() async {
    if (_formKey.currentState!.validate() &&
        userCountry != 'Pays du destinataire') {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Transfert Versement',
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
          countryVirementId: countryId,
        ),
      );
    } else
      Toast().errorToast(context, 'Oups ! tous les champs sont requis');
  }

  Future<void> _submitVersment() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Versement inter',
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
          countryVirementId: countryId,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    getPays();
    userCountry = 'Pays du destinataire';
    indicatif = '';
    if (widget.userCountry != null &&
        widget.countryId != null &&
        widget.indicatif != null) {
      userCountry = widget.userCountry;
      countryId = widget.countryId;
      indicatif = widget.indicatif;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                  margin: const EdgeInsets.symmetric(horizontal: 10),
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
                    padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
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
                                Icons.send,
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
                                  'Transfert international',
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
                    child: widget.item['id'] != 59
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

  Widget _buildVersementForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCountrySelector(),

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
          ),
          const SizedBox(height: 10),

          CustomTextField(
            controller: firstname,
            label: 'Nom & Prénom',
            keyboardType: TextInputType.text,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          CustomTextField(
            controller: montantEnvoyer,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            isRequired: true,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais1 = 0.0;
                  commission = 0.0;
                  _hasAmountError = false;
                  _shouldShowPopup = false;
                  _popupDebounce?.cancel();
                });
                return;
              }

              searchForVersement();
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

          _buildFeesVersmentDetails(combineProvider),

          const SizedBox(height: 24),

          CustomPaymentButton(
            onPressed: _hasAmountError ? null : _submitVersment,
            label: _hasAmountError
                ? 'Montant non valide'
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
          _buildCountrySelector(),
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
                setState(() {});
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
            prefix: '$indicatif',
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

  Widget _buildCountrySelector() {
    final isDisabled =
        widget.userCountry != null &&
        widget.countryId != null &&
        widget.indicatif != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pays de destination',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: isDisabled ? Colors.grey.shade100 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDisabled ? Colors.grey.shade300 : Colors.grey.shade300,
                width: 1,
              ),
              boxShadow: isDisabled
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isDisabled
                    ? null
                    : () {
                        // Optionnel: vous pouvez ajouter une action au clic
                      },
                borderRadius: BorderRadius.circular(12),
                child: PopupMenuButton<String>(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  enabled: !isDisabled,
                  onSelected: choiceActionCountry,
                  itemBuilder: (BuildContext context) {
                    return itemsPays.map((choice) {
                      return PopupMenuItem<String>(
                        value: choice['name'],
                        height: 48,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: CommonVariable.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.flag_rounded,
                                  color: CommonVariable.color,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      choice['name'],
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.black87,
                                        fontFamily: 'Roboto',
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (choice['indecative'] != null)
                                      Text(
                                        'Indicatif: ${choice['indecative']}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                          fontFamily: 'Roboto',
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDisabled
                                ? Colors.grey.shade200
                                : CommonVariable.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.flag_rounded,
                            color: isDisabled
                                ? Colors.grey.shade500
                                : CommonVariable.color,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userCountry,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDisabled
                                      ? Colors.grey.shade600
                                      : Colors.black87,
                                  fontFamily: 'Roboto',
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (widget.indicatif != null &&
                                  widget.countryId != null &&
                                  widget.userCountry != null)
                                Text(
                                  'Indicatif: ${widget.indicatif}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                    fontFamily: 'Roboto',
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (!isDisabled)
                          Icon(
                            Icons.arrow_drop_down_rounded,
                            color: CommonVariable.color,
                            size: 28,
                          )
                        else
                          Icon(
                            Icons.lock_outline_rounded,
                            color: Colors.grey.shade500,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (isDisabled)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                'Le pays a été prédéfini pour cette transaction',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontFamily: 'Roboto',
                  fontStyle: FontStyle.italic,
                ),
              ),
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
            value: '$frais1 ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
