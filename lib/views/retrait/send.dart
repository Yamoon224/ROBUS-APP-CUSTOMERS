// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/image_selector.dart';
import 'package:robus/widets/lock.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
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
  TextEditingController montant = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController reference = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController pieceTypeController = TextEditingController();
  TextEditingController pieceNumberController = TextEditingController();
  String walletId = '';
  String wallet = '';
  String message = '';
  double frais = 0.0;
  double frais1 = 0.0;
  int step = 1;
  XFile? _image;
  String code = '';
  bool _showPieceFields = false;
  bool codeIsSend = false;
  bool get _isMoovWithdrawal => widget.item['id'] == 127;
  final excludedIds = [144, 125, 126, 127, 142, 143, 144];

  Future<void> search({isReceived = false, String name = ''}) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      if (!isReceived) {
        final data = await _databaseHelper.search(
          name == 'ROBUS' ? 'robus' : 'envoi',
          montantEnvoyer.text,
          walletId: walletId,
        );
        frais = double.parse('${data['data']['amount_pay']}');
        frais1 = double.parse('${data['data']['amount_send']}');
        if (!isReceived)
          montantRecevoir.text = '${data['data']['amount_receive']}';
        else
          montantEnvoyer.text = '${data['data']['amount_receive']}';
        setState(() {});
      } else {
        final data = await _databaseHelper.search(
          name == 'ROBUS' ? 'received_robus' : 'received_envoi',
          montantRecevoir.text,
          walletId: walletId,
        );
        frais = double.parse('${data['data']['amount_pay']}');
        frais1 = double.parse('${data['data']['amount_send']}');
        if (!isReceived)
          montantRecevoir.text = '${data['data']['amount_receive']}';
        else
          montantEnvoyer.text = '${data['data']['amount_receive']}';
        setState(() {});
      }
    } else {
      frais = 0.0;
      frais1 = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
      walletId = '';
      wallet = '';
      setState(() {});
    }
  }

  Future<void> _selectImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (pickedImage != null) {
      setState(() => _image = pickedImage);
    }
  }

  Future<void> searchMoney({isReceived = false, String name = ''}) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      if (!isReceived) {
        final data = await _databaseHelper.search(
          name != 'ROBUS' ? 'drawal_transaction' : 'envoi',
          montantEnvoyer.text,
          walletId: walletId,
          providerId: widget.item['id'],
        );
        frais = double.parse('${data['data']['amount_pay']}');
        frais1 = double.parse('${data['data']['amount_send']}');
        if (!isReceived)
          montantRecevoir.text = '${data['data']['amount_receive']}';
        else
          montantEnvoyer.text = '${data['data']['amount_receive']}';
        setState(() {});
      } else {
        final data = await _databaseHelper.search(
          name == 'ROBUS' ? 'received_robus' : 'received_envoi',
          montantRecevoir.text,
          walletId: walletId,
        );
        frais = double.parse('${data['data']['amount_pay']}');
        frais1 = double.parse('${data['data']['amount_send']}');
        if (!isReceived)
          montantRecevoir.text = '${data['data']['amount_receive']}';
        else
          montantEnvoyer.text = '${data['data']['amount_receive']}';
        setState(() {});
      }
    } else {
      frais = 0.0;
      frais1 = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
      walletId = '';
      wallet = '';
      setState(() {});
    }
  }

  Future<void> searchForPush({isReceived = false, String name = ''}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        'push_drawal',
        isReceived ? montantRecevoir.text : montant.text,
        providerId: widget.item['id'],
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montant.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      frais1 = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> searchForTresortMoney({
    isReceived = false,
    String name = '',
  }) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        'tresort_drawal',
        isReceived ? montantRecevoir.text : montant.text,
        providerId: widget.item['id'],
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montant.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      frais1 = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> searchForDjamo({isReceived = false, String name = ''}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        'djamo_drawal',
        isReceived ? montantRecevoir.text : montant.text,
        providerId: widget.item['id'],
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_send']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montant.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      frais1 = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  bool _isAmountInRange(String amount) {
    try {
      final amountValue = double.tryParse(amount.replaceAll(',', '.'));
      if (amountValue == null) return false;
      return amountValue >= 100000 && amountValue <= 2000000;
    } catch (e) {
      return false;
    }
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
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Retrait',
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
          addressCommander: reference.text,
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
          walletId: walletId,
          amountRetrait: montant.text,
          codeRetrait: code,
        ),
      );
    }
  }

  Future<void> _submitPush() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Push drawal',
          phoneEnvoyer: phone.text,
          montantEnvoyer: montant.text,
          providerEnvoiId: widget.item['id'],
          nameFacture: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          fullName: name.text,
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
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Djamo drawal',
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
          fullName: name.text,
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

  Future<void> _submitTresort() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Tresort drawal',
          phoneEnvoyer: phone.text,
          montantEnvoyer: montant.text,
          providerEnvoiId: widget.item['id'],
          nameFacture: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          fullName: name.text,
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
                              Icons.account_balance_wallet,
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
                                'Retrait',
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
          // --- DESCRIPTION POUR RETRAIT MOOV (ID:127) ---
          if (_isMoovWithdrawal) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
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
                      Icon(Icons.info_outline, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Information importante',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pour les retraits MOOV, le client doit composer la syntaxe suivante :',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: SelectableText(
                      '*155*2*1*01 71 03 12 60 *Montant*CodeSecret#',
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: 'RobotoMono',
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Apres le retrait le client doit communique la reference du retrait MOOV au sous distributeur Afin de valider l\'operation dans ROBUS',
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            // Champ Référence pour MOOV
            CustomTextField(
              label: 'Référence du retrait MOOV',
              controller: reference,
              isRequired: true,
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'La référence est obligatoire !';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
          ],

          CustomTextField(
            controller: phone,
            isRequired: true,
            label: widget.item['name'] == 'ROBUS'
                ? 'Numéro du wallet'
                : 'Numéro de retrait',
            prefix: widget.item['name'] == 'ROBUS'
                ? ''
                : '${combineProvider.user['indicative']} ',
            sufix: widget.item['name'] == 'ROBUS' ? wallet : '',
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Ce champ est obligatoire !';
              } else if (widget.item['name'] == 'ROBUS' &&
                  (value.length < 8 || value.length > 8)) {
                return '8 caractères obligatoires !';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // --- CHAMP NOM & PRÉNOM ---
          CustomTextField(
            controller: name,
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

          if (widget.item['id'] == 142) ...[
            ImageSelector(
              label: 'Image code QR',
              image: _image,
              onTap: _selectImage,
            ),
          ],

          const SizedBox(height: 16),

          // --- CHAMP MONTANT ---
          CustomTextField(
            controller: montant,
            readOnly: widget.item['name'] == 'ROBUS' && walletId.isEmpty
                ? true
                : false,
            label: 'Montant à retirer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            inputFormatters: Decimal().inputFormatters,
            onEditingComplete: () {
              if (montant.text.isNotEmpty) {
                setState(() {
                  _showPieceFields = _isAmountInRange(montant.text);
                });
                search(name: widget.item['name']);
              }
            },
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  _showPieceFields = false;
                });
                return;
              }

              if (widget.item['id'] == 125 ||
                  widget.item['id'] == 126 ||
                  widget.item['id'] == 127) {
                searchMoney();
              } else if (widget.item['id'] == 142) {
                // Seach DJamo
                searchForDjamo();
              } else if (widget.item['id'] == 143) {
                // Push
                searchForPush();
              } else if (widget.item['id'] == 144) {
                // Tresort Money
                searchForTresortMoney();
              } else {
                setState(() {
                  _showPieceFields = _isAmountInRange(value);
                });
                search();
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // --- CHAMP MONTANT À RECEVOIR ---
          CustomTextField(
            controller: montantRecevoir,
            label: 'Montant à recevoir',
            readOnly: true,
            keyboardType: Decimal().keyboardType,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() {
                  montant.text = '';
                  frais = 0.0;
                  frais1 = 0.0;
                  _showPieceFields = false;
                });
              } else {
                search(isReceived: true);
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Ce champ est obligatoire !';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // --- CHAMPS PIÈCE D'IDENTITÉ (conditionnel) ---
          if (_showPieceFields) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pour les montants entre 100.000 et 2.000.000, une pièce d\'identité est requise',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Type de pièce d'identité
            DropdownButtonFormField<String>(
              initialValue: pieceTypeController.text.isNotEmpty
                  ? pieceTypeController.text
                  : null,
              decoration: InputDecoration(
                labelText: 'Type de pièce *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: CommonVariable.color, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'CNI',
                  child: Text('Carte Nationale d\'Identité (CNI)'),
                ),
                DropdownMenuItem(value: 'PASSPORT', child: Text('Passeport')),
                DropdownMenuItem(
                  value: 'PERMIS',
                  child: Text('Permis de conduire'),
                ),
                DropdownMenuItem(
                  value: 'CARTE_SEJOUR',
                  child: Text('Carte de séjour'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  pieceTypeController.text = value ?? '';
                });
              },
              validator: _showPieceFields
                  ? (value) {
                      if (value == null || value.isEmpty) {
                        return 'Le type de pièce est obligatoire !';
                      }
                      return null;
                    }
                  : null,
            ),
            const SizedBox(height: 16),

            // Numéro de la pièce
            CustomTextField(
              controller: pieceNumberController,
              label: 'Numéro de la pièce',
              isRequired: true,
              keyboardType: TextInputType.text,
              validator: _showPieceFields
                  ? (value) {
                      if (value == null || value.isEmpty) {
                        return 'Le numéro de la pièce est obligatoire !';
                      }
                      if (value.length < 4) {
                        return 'Numéro de pièce invalide !';
                      }
                      return null;
                    }
                  : null,
            ),
            const SizedBox(height: 24),
          ],

          // --- CODE DE VALIDATION ---
          if (codeIsSend) ...[
            Container(
              margin: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Code de validation",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Saisir le code de validation que le client a reçu",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Pinput(
                      length: 6,
                      onCompleted: (pin) => setState(() => code = pin),
                      obscureText: false,
                      defaultPinTheme: CommonVariable.blackPinTheme,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // --- DÉTAILS DES FRAIS ---
          _buildFeesDetails(combineProvider),
          const SizedBox(height: 32),

          // --- BOUTON DE PAIEMENT ---
          if (widget.item['id'] == 125 ||
              widget.item['id'] == 126 ||
              widget.item['id'] == 127) ...[
            CustomPaymentButton(
              onPressed: _submit,
              label: 'Lancer la demande',
              icon: _isMoovWithdrawal ? Icons.mobile_friendly : Icons.payment,
            ),
          ],
          if (widget.item['id'] == 142) ...[
            CustomPaymentButton(
              onPressed: _submitDjamo,
              label: 'Lancer la demande',
              icon: _isMoovWithdrawal ? Icons.mobile_friendly : Icons.payment,
            ),
          ],
          if (widget.item['id'] == 143) ...[
            CustomPaymentButton(
              onPressed: _submitPush,
              label: 'Lancer la demande',
              icon: _isMoovWithdrawal ? Icons.mobile_friendly : Icons.payment,
            ),
          ],
          if (widget.item['id'] == 144) ...[
            CustomPaymentButton(
              onPressed: _submitTresort,
              label: 'Retrait Tresort Money',
              icon: _isMoovWithdrawal ? Icons.mobile_friendly : Icons.payment,
            ),
          ],
          if (!excludedIds.contains(widget.item['id'])) ...[
            CustomPaymentButton(
              onPressed: _submit,
              label: 'Lancer la demande',
              icon: _isMoovWithdrawal ? Icons.mobile_friendly : Icons.payment,
            ),
          ],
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
          if (combineProvider.blacklistCommission.containsKey(
                'showRemonterRetraitButton',
              ) &&
              combineProvider.blacklistCommission['showRemonterRetraitButton'])
            FeeRow(
              label: widget.item['name'] == 'ROBUS'
                  ? "* Frais d'envoi : "
                  : "* Commission: ",
              value: '$frais ${combineProvider.currencie}',
            ),

          if (widget.item['name'] != 'ROBUS' &&
              combineProvider.user['country'] == "Maroc") ...[
            FeeRow(
              label: "* Commission: ",
              value: '$frais1 ${combineProvider.currencie}',
            ),
          ],
        ],
      ),
    );
  }
}
