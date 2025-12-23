// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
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

  Future<void> search({isReceived = false}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_rechargement' : 'rechargement',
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

  Future<void> searchForPush({isReceived = false, String name = ''}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_push' : 'push',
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
        isReceived ? 'received_djamo' : 'djamo',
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

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Rechargement',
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
  }

  @override
  void dispose() {
    identifiant.dispose();
    montant.dispose();
    name.dispose();
    montantRecevoir.dispose();
    super.dispose();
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
          if (widget.item['name'] == 'PUSH' ||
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
          if (widget.item['name'] != 'PUSH' &&
              widget.item['name'] != 'Djamo') ...[
            CustomTextField(
              controller: identifiant,
              label: 'ID (10 chiffres au dos de la carte)',
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty)
                  return 'Le champs ne peut pas être vide!';
                if (value.length != 10) return '10 chiffres obligatoires';
                return null;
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
              onTap: _selectImage,
            ),
            const SizedBox(height: 10),
          ],

          // --- MONTANT ---
          CustomTextField(
            controller: montant,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: TextInputType.number,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() => montantRecevoir.text = '');
                return;
              }

              if (widget.item['name'] == 'PUSH') {
                searchForPush();
              } else if (widget.item['name'] == 'Djamo') {
                searchForDjamo();
              } else {
                search();
              }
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
          CustomTextField(
            controller: montantRecevoir,
            label: 'Montant à recevoir',
            readOnly: true,
            keyboardType: TextInputType.number,
            validator: (value) => value == null || value.isEmpty
                ? 'Le champs ne peut pas être vide!'
                : null,
          ),
          const SizedBox(height: 24),

          // --- FEES PUSH ---
          if (widget.item['name'] == 'PUSH') ...[
            _buildFeesPushDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          // --- FEES DJAMO ---
          if (widget.item['name'] == 'Djamo') ...[
            _buildFeesDjamoDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          if (widget.item['name'] != 'PUSH' &&
              widget.item['name'] != 'Djamo') ...[
            _buildFeesDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          if (widget.item['name'] == 'Djamo') ...[
            CustomPaymentButton(
              onPressed: _submitDjamo,
              label: widget.item['name'] == 'Djamo'
                  ? 'Recharger Djamo'
                  : widget.item['name'] == 'PUSH'
                  ? 'Envoyer avec Push'
                  : 'Recharger maintenant',
              icon: widget.item['name'] == 'Djamo'
                  ? Icons.account_balance_wallet
                  : widget.item['name'] == 'PUSH'
                  ? Icons.send
                  : Icons.payment,
            ),
          ],

          if (widget.item['name'] != 'Djamo') ...[
            CustomPaymentButton(
              onPressed: providerName == 'PUSH' ? _submitPush : _submit,
              label: widget.item['name'] == 'Djamo'
                  ? 'Recharger Djamo'
                  : widget.item['name'] == 'PUSH'
                  ? 'Envoyer avec Push'
                  : 'Recharger maintenant',
              icon: widget.item['name'] == 'Djamo'
                  ? Icons.account_balance_wallet
                  : widget.item['name'] == 'PUSH'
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
            label: "* Frais d'envoi: ",
            value: '$frais ${combineProvider.currencie}',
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
            label: "* Frais d'envoi: ",
            value: '$frais ${combineProvider.currencie}',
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
            label: 'Frais d\'envoi:',
            value: '$frais ${combineProvider.currencie}',
          ),
        ],
      ),
    );
  }
}
