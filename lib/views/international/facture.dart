// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, prefer_is_empty, curly_braces_in_flow_control_structures
import 'dart:math';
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
import 'package:robus/widets/custom_type_selector.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/decimal.dart';
import '../../widets/lock.dart';

class SendFactureOperatorPage extends StatefulWidget {
  final item;
  final userCountry;
  final countryId;
  final indicatif;
  final currencie;

  const SendFactureOperatorPage({
    super.key,
    required this.item,
    this.userCountry,
    this.countryId,
    this.indicatif,
    this.currencie,
  });

  @override
  State<SendFactureOperatorPage> createState() =>
      _SendFactureOperatorPageState();
}

class _SendFactureOperatorPageState extends State<SendFactureOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController nom = TextEditingController();
  TextEditingController identifiant = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController numero = TextEditingController();
  late String selected;
  late int selectedId;
  late String selectedCanal;
  late int selectedIdCanal;
  double frais = 0.0;
  double commission = 0.0;
  late List itemsPays;
  late String userCountry = 'Pays du destinataire';
  var indicatif;
  late int countryId;
  int _groupValue = 0;
  int canalAmount = 0;
  double canalAmountConversion = 0;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  bool _isPageReady = false;
  bool _isLoadingData = false;
  bool _isAmountNegative = false;
  Timer? _debounce;
  double fraisNegatif = 0.0;

  late List<FocusNode> _focusNodes;
  List facturesItem = [
    {'id': 1, 'name': CommonVariable.prepaye},
    {'id': 2, 'name': CommonVariable.normal},
  ];
  List canalItem = [
    {'id': 1, 'name': CommonVariable.telephone},
    {'id': 2, 'name': CommonVariable.decodeur},
  ];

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

  Future<void> search({
    isReceived = false,
    String name = '',
    int offerId = 0,
  }) async {
    setState(() {
      _isCalculating = true;
      _hasAmountError = false;
      _isAmountNegative = false;
    });

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {
      if (name == 'CANAL' ||
          montant.text.isNotEmpty ||
          montantRecevoir.text.isNotEmpty) {
        if (!isReceived) {
          final data = await _databaseHelper.search(
            name == 'CANAL' ? 'inter-payment-canal' : 'inter-payment-other',
            offerId != 0 ? offerId : montant.text,
          );
          frais = double.parse('${data['data']['amount_pay']}');
          canalAmountConversion = double.parse(
            '${data['data']['amount_conversion']}',
          );
          commission = double.parse('${data['data']['amount_commission']}');
          if (!isReceived)
            montantRecevoir.text =
                '${data['data']['amount_receive']} ${widget.currencie}';
          else
            montant.text =
                '${data['data']['amount_receive']} ${widget.currencie}';
          fraisNegatif = double.parse('${data['data']['amount_receive']}');

          if (fraisNegatif < 0) {
            setState(() {
              _isAmountNegative = true;
              _amountErrorText =
                  'Le montant à recevoir ne peut pas être négatif';
              _hasAmountError = true;
            });
          }
        } else {
          final data = await _databaseHelper.search(
            name == 'CANAL'
                ? 'received_inter-payment-canal'
                : 'received_inter-payment-other',
            offerId != 0 ? offerId : montantRecevoir.text,
          );
          frais = double.parse('${data['data']['amount_pay']}');
          commission = double.parse('${data['data']['amount_commission']}');
          canalAmountConversion = double.parse(
            '${data['data']['amount_conversion']}',
          );
          if (!isReceived)
            montantRecevoir.text = '${data['data']['amount_receive']}';
          else
            montant.text = '${data['data']['amount_receive']}';
          fraisNegatif = double.parse('${data['data']['amount_receive']}');

          if (fraisNegatif < 0) {
            setState(() {
              _isAmountNegative = true;
              _amountErrorText =
                  'Le montant à recevoir ne peut pas être négatif';
              _hasAmountError = true;
            });
          }
        }
      } else {
        frais = 0.0;
        commission = 0.0;
        montant.text = '';
        montantRecevoir.text = '';
        _hasAmountError = true;
        _amountErrorText = 'Erreur lors de la récupération des données';
        _isAmountNegative = false;
        setState(() {});
      }
    } catch (e) {
      setState(() {
        _hasAmountError = true;
        _amountErrorText = 'Erreur lors de la récupération des données';
        _isAmountNegative = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  void choiceTypeFacture(String choice) {
    setState(() {
      selected = choice;
      selectedId = choice == CommonVariable.prepaye ? 1 : 2;
    });
  }

  void choiceTypeCanal(String choice) {
    setState(() {
      selectedCanal = choice;
      selectedIdCanal = choice == CommonVariable.telephone ? 1 : 2;
    });
  }

  Future<void> _submit() async {
    if ((selected == CommonVariable.prepaye ||
            selected == CommonVariable.normal) &&
        userCountry != 'Pays du destinataire' &&
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Transfert Facture',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: nom.text,
          identifiantFacture: identifiant.text,
          montantFacture: widget.item['name'] == 'CANAL'
              ? canalAmountConversion
              : montant.text,
          offreFacture: _groupValue,
          typeChoixFacture: selectedId,
          providerFactureId: widget.item['id'],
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
          countryFactureId: countryId,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    } else if ((selectedCanal == CommonVariable.telephone ||
            selectedCanal == CommonVariable.decodeur) &&
        userCountry != 'Pays du destinataire' &&
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Transfert Facture',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: nom.text,
          identifiantFacture: identifiant.text,
          montantFacture: widget.item['name'] == 'CANAL'
              ? canalAmountConversion
              : montant.text,
          offreFacture: _groupValue,
          typeChoixFacture: selectedIdCanal,
          providerFactureId: widget.item['id'],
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
          countryFactureId: countryId,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    } else if (widget.item['name'] == 'SODECI' &&
        userCountry != 'Pays du destinataire' &&
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Transfert Facture',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: nom.text,
          identifiantFacture: identifiant.text,
          montantFacture: montant.text,
          offreFacture: 0,
          typeChoixFacture: 0,
          providerFactureId: widget.item['id'],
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
          countryFactureId: countryId,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    } else
      Toast().errorToast(context, 'Oups ! tous les champs sont requis');
  }

  @override
  void initState() {
    super.initState();
    getPays();
    selected = 'Type de facture';
    selectedCanal = 'Type de choix';
    _focusNodes = Iterable<int>.generate(3).map((e) => FocusNode()).toList();
    _focusNodes[0].requestFocus();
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
      body: Container(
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
                                'Paiement de facture a international',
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

              Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCountrySelector(),
                    // Sélecteur de type de facture (conditionnel)
                    if (widget.item['name'] == 'CIE')
                      CustomTypeSelector(
                        size: size,
                        selected: selected,
                        items: List<Map<String, dynamic>>.from(facturesItem),
                        onSelected: choiceTypeFacture,
                        label: 'Type de facture',
                      ),

                    if (widget.item['name'] == 'CANAL')
                      CustomTypeSelector(
                        size: size,
                        selected: selectedCanal,
                        items: List<Map<String, dynamic>>.from(canalItem),

                        onSelected: choiceTypeCanal,
                        label: 'Type d\'abonnement',
                      ),

                    const SizedBox(height: 20),

                    Form(
                      key: _formKey,
                      child: widget.item['name'] != 'CANAL'
                          ? _buildElectricityForm(combineProvider)
                          : _buildCanalForm(combineProvider),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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

  // Formulaire pour l'électricité
  Widget _buildElectricityForm(CombineProvider combineProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nom de la facture
        CustomTextField(
          controller: nom,
          label: 'Nom de la facture',
          keyboardType: TextInputType.text,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le champs ne peut pas être vide!';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Identifiant
        CustomTextField(
          controller: identifiant,
          label: selected == CommonVariable.prepaye
              ? 'Identifiant prépayé'
              : 'Identifiant standard',
          hintText: selected == CommonVariable.prepaye
              ? 'Ex: 05612345678 (11 chiffres)'
              : 'Ex: 012345678 (9 chiffres)',
          maxLength: selected == CommonVariable.prepaye ? 11 : 9,
          showCounter: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(
              selected == CommonVariable.prepaye ? 11 : 9,
            ),
          ],
          isRequired: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'L\'identifiant est obligatoire';
            }

            final isPrepaye = selected == CommonVariable.prepaye;
            final requiredLength = isPrepaye ? 11 : 9;

            if (value.length != requiredLength) {
              return isPrepaye
                  ? 'Identifiant prépayé invalide (11 chiffres requis)'
                  : 'Identifiant standard invalide (9 chiffres requis)';
            }
            return null;
          },
        ),
        const SizedBox(height: 10),

        // Montant
        CustomTextField(
          controller: montant,
          label: 'Montant (${combineProvider.currencie})',
          keyboardType: Decimal().keyboardType,
          inputFormatters: Decimal().inputFormatters,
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
              search(name: widget.item['name']);
            });
          },
        ),
        const SizedBox(height: 20),

        // Montant à traiter
        CustomTextField(
          controller: montantRecevoir,
          label: 'Montant à traiter',
          readOnly: true,
          onChanged: (value) => value.isEmpty
              ? setState(() {
                  montant.text = '';
                  frais = 0.0;
                  frais = 0.0;
                  _hasAmountError = false;
                })
              : search(name: widget.item['name'], isReceived: true),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Champs obligatoire !';
            }
            if (_hasAmountError) {
              return _amountErrorText;
            }
            return null;
          },
        ),
        const SizedBox(height: 10),

        // Détails des frais
        _buildFeesDetails(combineProvider),
        const SizedBox(height: 32),

        // Bouton de paiement
        CustomPaymentButton(
          onPressed: (_hasAmountError || _isAmountNegative) ? null : _submit,
          label: _isAmountNegative ? 'Montant invalide' : 'Payer maintenant',
          icon: Icons.payment,
        ),
      ],
    );
  }

  // Formulaire pour CANAL
  Widget _buildCanalForm(CombineProvider combineProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Numéro d'identifiant
        CustomTextField(
          controller: identifiant,
          label: selectedCanal == CommonVariable.decodeur
              ? 'Numéro du décodeur'
              : CommonVariable.telephone,
          hintText: selectedCanal == CommonVariable.decodeur
              ? 'Saisir 14 chiffres'
              : 'Saisir 10 chiffres',
          maxLength: selectedCanal == CommonVariable.decodeur ? 14 : 10,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          isRequired: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Champ obligatoire';
            }

            final cleanValue = value.trim();
            final isDecodeur = selectedCanal == CommonVariable.decodeur;
            final requiredLength = isDecodeur ? 14 : 10;

            if (cleanValue.length != requiredLength) {
              return isDecodeur
                  ? '14 chiffres requis (${cleanValue.length} saisis)'
                  : '10 chiffres requis (${cleanValue.length} saisis)';
            }

            // Pour téléphone, vérifier le format
            if (!isDecodeur) {
              if (!cleanValue.startsWith('0')) {
                return 'Le numéro doit commencer par 0';
              }
              if (cleanValue.length >= 2 && cleanValue[1] == '0') {
                return 'Le deuxième chiffre ne peut pas être 0';
              }
            }

            return null;
          },
          onChanged: (value) {
            // Auto-format pour téléphone
            if (selectedCanal != CommonVariable.decodeur) {
              final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
              if (cleanValue != value) {
                final cursorPos = identifiant.selection.base.offset;
                identifiant.value = identifiant.value.copyWith(
                  text: cleanValue,
                  selection: TextSelection.collapsed(
                    offset: max(
                      0,
                      cursorPos - (value.length - cleanValue.length),
                    ),
                  ),
                );
              }
            }
          },
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: nom,
          label: 'Nom & Prénom demandeur',
          keyboardType: TextInputType.text,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le champs ne peut pas être vide!';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),

        // Section Offres
        Text(
          'Sélectionnez une offre',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(height: 12),

        // Grille d'offres
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3,
          ),
          itemCount: combineProvider.offers.length,
          itemBuilder: (context, index) {
            final offer = combineProvider.offers[index];
            return _buildOfferCard(offer, index);
          },
        ),
        const SizedBox(height: 10),

        // Détails des frais
        _buildFeesDetails(combineProvider),
        const SizedBox(height: 32),

        // Bouton de paiement
        CustomPaymentButton(
          onPressed: _submit,
          label: 'Payer maintenant',
          icon: Icons.payment,
        ),
      ],
    );
  }

  // Widget pour une carte d'offre
  Widget _buildOfferCard(offer, int index) {
    return GestureDetector(
      onTap: () {
        search(name: widget.item['name'], offerId: offer.id);
        setState(() {
          _groupValue = offer.id;
          canalAmount = offer.amount;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: _groupValue == offer.id
              ? CommonVariable.color.withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _groupValue == offer.id
                ? CommonVariable.color
                : Colors.grey.shade300,
            width: _groupValue == offer.id ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _groupValue == offer.id
                    ? CommonVariable.color
                    : Colors.transparent,
                border: Border.all(
                  color: _groupValue == offer.id
                      ? CommonVariable.color
                      : Colors.grey.shade400,
                ),
              ),
              child: _groupValue == offer.id
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                offer.name,
                style: TextStyle(
                  fontWeight: _groupValue == offer.id
                      ? FontWeight.w600
                      : FontWeight.normal,
                  color: Colors.black87,
                  fontFamily: 'Roboto',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget pour les détails des frais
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
            label: widget.item['name'] == 'CANAL'
                ? 'Montant à payer:'
                : 'Frais d\'operation :',
            value: '$frais ${combineProvider.currencie}',
            isTotal: widget.item['name'] == 'CANAL',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
