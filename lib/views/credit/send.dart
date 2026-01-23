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
import 'package:robus/widets/solde.dart';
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
  TextEditingController phone = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  double frais = 0.0;
  double frais1 = 0.0;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;

  Future<void> search({isReceived = false}) async {
    setState(() {
      _isCalculating = true;
      _hasAmountError = false;
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_credit' : 'credit',
        isReceived ? montantRecevoir.text : montant.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');
      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        montant.text = '${data['data']['amount_receive']}';
      }
    } catch (e) {
      _hasAmountError = true;
      _amountErrorText = 'Erreur de connexion';
    } finally {
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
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
          type: 'Credit',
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
          phoneCredit: phone.text,
          montantCredit: montant.text,
          providerCreditId: widget.item['id'],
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

              // En-tête de la page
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
                                'Recharge mobile',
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

              // Formulaire de recharge
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(24),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Numéro de téléphone
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: CustomTextField(
                          controller: phone,
                          label: 'Numéro de téléphone',
                          prefix: '${combineProvider.user['indicative']} ',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                      
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer un numéro';
                            }
                            return null;
                          },
                        ),
                      ),

                      // Montant à envoyer
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: CustomTextField(
                          controller: montant,
                          label: 'Montant à envoyer',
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

                            _debounce = Timer(
                              const Duration(milliseconds: 500),
                              () {
                                if (!mounted) return;
                                search();
                              },
                            );
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer un montant';
                            }
                            if (_hasAmountError) {
                              return _amountErrorText;
                            }
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Montant à recevoir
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

                      const SizedBox(height: 20),

                      _buildFeesDetails(combineProvider),

                      const SizedBox(height: 24),

                      // Bouton de recharge
                      CustomPaymentButton(
                        onPressed: (_isCalculating || _hasAmountError)
                            ? null
                            : _submit,
                        label: 'Recharger maintenant',
                        icon: Icons.bolt_rounded,
                      ),
                    ],
                  ),
                ),
              ),

              // Espace en bas
              const SizedBox(height: 20),
            ],
          ),
        ),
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
