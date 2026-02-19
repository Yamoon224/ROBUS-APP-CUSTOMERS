// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/contact_helper.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/lock.dart';
import 'package:robus/widets/solde.dart';
import '../../constant.dart';
import '../../widets/decimal.dart';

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
  TextEditingController full_name_push = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  String walletId = '';
  String wallet = '';
  String message = '';
  double frais = 0.0;
  double frais1 = 0.0;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;
  bool _isPageReady = false;
  bool _isLoadingData = false;
  bool _isLoadingContact = false;

  Future<void> search({isReceived = false, String name = ''}) async {
    setState(() {
      _isCalculating = true;
      _hasAmountError = false;
    });

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {

      final data = await _databaseHelper.search(
        name == 'Robus' ? 'robus' : 'envoi',
        montantEnvoyer.text,
        walletId: walletId,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');

      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        montantEnvoyer.text = '${data['data']['amount_receive']}';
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

  Future<void> searchForTresortMoney({
    isReceived = false,
    String name = '',
  }) async {
    setState(() {
      _isCalculating = true;
      _hasAmountError = false;
    });

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {
      final data = await _databaseHelper.search(
        'tresort',
        montantEnvoyer.text,
        walletId: walletId,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');
      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        final data = await _databaseHelper.search(
          'received_tresort',
          montantRecevoir.text,
          walletId: walletId,
        );
        frais = double.parse('${data['data']['amount_pay']}');
        frais1 = double.parse('${data['data']['amount_send']}');
        if (!isReceived)
          montantRecevoir.text = '${data['data']['amount_receive']}';
        else
          montantEnvoyer.text = '${data['data']['amount_receive']}';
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

  @override
  void initState() {
    super.initState();
    _initializePageData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
        phone.dispose();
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

void _selectContact() {
  pickContact(
    context: context,
    onPhoneSelected: (number) {
      setState(() {
        phone.text = number;
      });
    },
    onError: (message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    },
    onLoading: (loading) {
      setState(() => _isLoadingContact = loading);
    },
  );
}


  Future<void> _search(String search) async {
    setState(() => walletId = search);
    final data = await _databaseHelper.searchUser(widget.item['name'], search);
    setState(() {
      wallet = data['success'] == true ? data['data']['name'] : '';
      message = search != '' && data['success'] == false ? data['message'] : '';
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (montantEnvoyer.text.isEmpty || montantRecevoir.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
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
          type: 'Envoi',
          phoneEnvoyer: phone.text,
          montantEnvoyer: montantEnvoyer.text,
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

  Future<void> _submitTresort() async {
    if (_formKey.currentState!.validate()) {
      if (montantEnvoyer.text.isEmpty || montantRecevoir.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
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
          type: 'Tresort',
          phoneEnvoyer: phone.text,
          montantEnvoyer: montantEnvoyer.text,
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
                                'Transfert',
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
                  child: _buildTransactionForm(combineProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.item['id'] == 9) ...[
            CustomTextField(
              controller: phone,
              keyboardType: TextInputType.text,
              label: 'Numéro du wallet',
              isRequired: true,
              onChanged: (value) => _search(value),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
          ],

          if (widget.item['id'] != 9) ...[
           _buildPhoneFieldWithContact(combineProvider),
            const SizedBox(height: 12),
          ],

          if (widget.item['id'] == 9) ...[
            CustomTextField(
              controller: full_name_push
                ..text = widget.item['id'] == 9 ? wallet : full_name_push.text,
              readOnly: widget.item['id'] == 9,
              label: 'Nom & Prénom',
              isRequired: true,
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ce champ est obligatoire !';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),
          ],
          if (widget.item['name'] == 'Tresort Money')
            CustomTextField(
              controller: full_name_push,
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
            readOnly: widget.item['name'] == 'Robus' && walletId.isEmpty,
            label: 'Montant à envoyer ${combineProvider.currencie}',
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
                if (widget.item['name'] == 'Tresort Money') {
                  searchForTresortMoney();
                } else {
                  search(name: widget.item['name']);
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

          if (widget.item['name'] == 'Tresort Money') ... [
             _buildFeesTresortDetails(combineProvider),
              const SizedBox(height: 32),
          ],
            // Détails des frais

          if (widget.item['name'] != 'Tresort Money') ... [
                    _buildFeesDetails(combineProvider),

              const SizedBox(height: 32),
          ],

          // Bouton de paiement
          CustomPaymentButton(
            onPressed: widget.item['name'] == 'Tresort Money'
                ? _submitTresort
                : _submit,
            label: widget.item['name'] == 'Robus'
                ? 'Payer maintenant'
                : widget.item['name'] == 'Tresort Money'
                ? 'Envoyer avec Tresort Money'
                : 'Recharger maintenant',
            icon: widget.item['name'] == 'Robus'
                ? Icons.account_balance_wallet
                : widget.item['name'] == 'Tresort Money'
                ? Icons.send
                : Icons.payment,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionNewForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: phone,
            label: widget.item['name'] == 'Robus'
                ? 'N° de compte'
                : 'Numéro de téléphone',
            prefix: widget.item['name'] == 'Robus'
                ? ''
                : '${combineProvider.user['indicative']} ',
            sufix: widget.item['name'] == 'Robus' ? wallet : '',
            keyboardType: TextInputType.text,

            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide !';
              } else if (widget.item['name'] == 'Robus' &&
                  (value.length < 8 || value.length > 8)) {
                return '8 caractères obligatoire !';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          if (widget.item['name'] == 'Tresort Money')
            CustomTextField(
              controller: full_name_push,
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
            readOnly: widget.item['name'] == 'Robus' && walletId.isEmpty,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            inputFormatters: Decimal().inputFormatters,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                });
                return;
              }

              if (widget.item['name'] == 'Tresort Money') {
                searchForTresortMoney();
              } else {
                search(name: widget.item['name']);
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          CustomTextField(
            controller: montantRecevoir,
            label: 'Montant à recevoir',
            readOnly: true,
            keyboardType: Decimal().keyboardType,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                });
                return;
              }

              if (widget.item['name'] == 'Tresort Money') {
                searchForTresortMoney();
              } else {
                search(name: widget.item['name']);
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          if (widget.item['name'] == 'Tresort Money')
            // Détails des frais
            _buildFeesTresortDetails(combineProvider),

          _buildFeesDetails(combineProvider),

          const SizedBox(height: 32),

          // Bouton de paiement
          CustomPaymentButton(
            onPressed: widget.item['name'] == 'Tresort Money'
                ? _submitTresort
                : _submit,
            label: widget.item['name'] == 'Robus'
                ? 'Payer maintenant'
                : widget.item['name'] == 'Tresort Money'
                ? 'Envoyer avec Tresort Money'
                : 'Recharger maintenant',
            icon: widget.item['name'] == 'Robus'
                ? Icons.account_balance_wallet
                : widget.item['name'] == 'Tresort Money'
                ? Icons.send
                : Icons.payment,
          ),
        ],
      ),
    );
  }

Widget _buildPhoneFieldWithContact(CombineProvider combineProvider) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: phone,
              label: widget.item['name'] == 'Robus'
                    ? 'N° de compte'
                    : 'Numéro de téléphone',
                // prefix: widget.item['name'] == 'Robus'
                //     ? ''
                //     : '${combineProvider.user['indicative']} ',
              sufix: widget.item['name'] == 'Robus' ? wallet : '',
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer un numéro';
                }
                return null;
              },
            ),
          ),
          Container(width: 1, height: 50, color: Colors.grey.shade300),
          InkWell(
            onTap: _isLoadingContact ? null : _selectContact,
            child: Container(
              width: 60,
              height: 60,
              child: _isLoadingContact
                  ? Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.purpleColor,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.contacts_rounded,
                      color: AppColors.purpleColor,
                      size: 28,
                    ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildFeesTresortDetails(CombineProvider combineProvider) {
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
