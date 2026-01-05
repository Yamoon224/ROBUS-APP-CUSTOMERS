// ignore_for_file: prefer_typing_uninitialized_variables, prefer_is_empty, curly_braces_in_flow_control_structures
import 'dart:math';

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

  const SendFactureOperatorPage({super.key, required this.item});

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
  double frais1 = 0.0;
  int _groupValue = 0;
  int canalAmount = 0;
  String _formatPhoneNumber(String digits) {
    if (digits.isEmpty) return '';

    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  Future<void> search({
    isReceived = false,
    String name = '',
    int offerId = 0,
  }) async {
    if (name == 'CANAL' ||
        montant.text.isNotEmpty ||
        montantRecevoir.text.isNotEmpty) {
      if (!isReceived) {
        final data = await _databaseHelper.search(
          name == 'CANAL' ? 'offer' : 'payment',
          offerId != 0 ? offerId : montant.text,
        );
        frais = double.parse('${data['data']['amount_pay']}');
        if (name == 'CANAL')
          frais1 = double.parse('${data['data']['amount_receive']}');
        else
          frais1 = double.parse('${data['data']['amount_send']}');
        if (!isReceived)
          montantRecevoir.text = '${data['data']['amount_receive']}';
        else
          montant.text = '${data['data']['amount_receive']}';
        setState(() {});
      } else {
        final data = await _databaseHelper.search(
          name == 'CANAL' ? 'received_offer' : 'received_payment',
          offerId != 0 ? offerId : montantRecevoir.text,
        );
        frais = double.parse('${data['data']['amount_pay']}');
        if (name == 'CANAL')
          frais1 = double.parse('${data['data']['amount_receive']}');
        else
          frais1 = double.parse('${data['data']['amount_send']}');
        if (!isReceived)
          montantRecevoir.text = '${data['data']['amount_receive']}';
        else
          montant.text = '${data['data']['amount_receive']}';
        setState(() {});
      }
    } else {
      frais = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
    }
  }

  List facturesItem = [
    {'id': 1, 'name': CommonVariable.prepaye},
    {'id': 2, 'name': CommonVariable.normal},
  ];
  List canalItem = [
    {'id': 1, 'name': CommonVariable.telephone},
    {'id': 2, 'name': CommonVariable.decodeur},
  ];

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
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Facture',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: nom.text,
          identifiantFacture: identifiant.text,
          montantFacture: montant.text,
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
          countryFactureId: null,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    } else if ((selectedCanal == CommonVariable.telephone ||
            selectedCanal == CommonVariable.decodeur) &&
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Facture',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: nom.text,
          identifiantFacture: identifiant.text,
          montantFacture: canalAmount,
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
          countryFactureId: null,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    } else if (widget.item['name'] == 'SODECI' &&
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Facture',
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
          countryFactureId: null,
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
    selected = 'Type de facture';
    selectedCanal = 'Type de choix';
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
            stops: const [0.0, 0.3, 1.0],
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
                                'Paiement de facture',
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
                    const SizedBox(height: 20),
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
            if (value == null || value.trim().isEmpty) {
              return 'L\'identifiant est obligatoire';
            }

            final cleanValue = value.trim();
            final isPrepaye = selected == CommonVariable.prepaye;
            final requiredLength = isPrepaye ? 11 : 9;

            if (cleanValue.length != requiredLength) {
              final diff = (cleanValue.length - requiredLength).abs();
              final direction = cleanValue.length < requiredLength
                  ? 'manque'
                  : 'en trop';
              final directionCapitalized =
                  direction[0].toUpperCase() + direction.substring(1);

              return '''
              Identifiant ${isPrepaye ? 'prépayé' : 'standard'} incorrect

              Longueur requise : $requiredLength chiffres
              Longueur saisie : ${cleanValue.length} chiffres
              $directionCapitalized : $diff chiffre${diff > 1 ? 's' : ''}

              ${isPrepaye ? 'Format prépayé : 056XXXXXXXX (11 chiffres)' : 'Format standard : 0XXXXXXXXX (9 chiffres)'}
              ''';
            }

            // Validation spécifique selon le type
            if (isPrepaye && !cleanValue.startsWith('056')) {
              return 'L\'identifiant prépayé doit commencer par 056';
            } else if (!isPrepaye && !cleanValue.startsWith('0')) {
              return 'L\'identifiant standard doit commencer par 0';
            }

            return null;
          },
          onChanged: (value) {
            // Optionnel : formater pour la lisibilité
            final cleanValue = value.replaceAll(' ', '');
            if (cleanValue.length >= 3 &&
                cleanValue.length <=
                    (selected == CommonVariable.prepaye ? 11 : 9)) {
              // Formater par groupes de 3 chiffres
              final formatted = _formatPhoneNumber(cleanValue);
              if (formatted != value) {
                final cursorPos = identifiant.selection.base.offset;
                identifiant.value = identifiant.value.copyWith(
                  text: formatted,
                  selection: TextSelection.collapsed(
                    offset: cursorPos + (formatted.length - value.length),
                  ),
                );
              }
            }
          },
        ),
        const SizedBox(height: 10),

        // Montant
        CustomTextField(
          controller: montant,
          label: 'Montant (${combineProvider.currencie})',
          keyboardType: Decimal().keyboardType,
          inputFormatters: Decimal().inputFormatters,
          onChanged: (value) => value.isEmpty
              ? setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  frais1 = 0.0;
                })
              : search(name: widget.item['name']),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le champs ne peut pas être vide!';
            }
            return null;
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
                  frais1 = 0.0;
                })
              : search(name: widget.item['name'], isReceived: true),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Champs obligatoire !';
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
          onPressed: _submit,
          label: 'Payer maintenant',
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
            label: 'Montant à payer:',
            value: '$frais ${combineProvider.currencie}',
            isTotal: widget.item['name'] == 'CANAL',
          ),
        ],
      ),
    );
  }
}
