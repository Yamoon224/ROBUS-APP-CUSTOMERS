// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:io';

import 'package:auto_size_text/auto_size_text.dart';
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
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../providers/combine.dart';
import '../../widets/decimal.dart';
import '../../widets/lock.dart';

class SendRechargementOperatorPage extends StatefulWidget {
  final item;
  final userCountry;
  final countryId;
  final indicatif;
  final currencie;

  const SendRechargementOperatorPage({
    super.key,
    required this.item,
    this.userCountry,
    this.currencie,
    this.countryId,
    this.indicatif,
  });

  @override
  State<SendRechargementOperatorPage> createState() =>
      _SendRechargementOperatorPageState();
}

class _SendRechargementOperatorPageState
    extends State<SendRechargementOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController identifiant = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();

  double frais = 0.0;
  double frais1 = 0.0;
  double commission = 0.0;
  late List itemsPays;
  late String userCountry = 'Pays du destinataire';
  var indicatif;
  late int countryId;
  // ===================== GETTERS =====================
  int? get selectedCountryId => widget.countryId ?? _countryId;

  int? _countryId;
  XFile? _image;

  Future<void> search({isReceived = false}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_inter-rechargement' : 'inter-rechargement',
        isReceived ? montantRecevoir.text : montant.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      commission = double.parse('${data['data']['amount_commission']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']} ${widget.currencie}';
      else
        montant.text = '${data['data']['amount_receive']} ${widget.currencie}';
      setState(() {});
    } else {
      frais = 0.0;
      commission = 0.0;
      montant.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> searchForPush({isReceived = false, String name = ''}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final cid = selectedCountryId;
      if (cid == null) return;
      final data = await _databaseHelper.search(
        isReceived ? 'search_inter_push' : 'push_inter',
        isReceived ? montantRecevoir.text : montant.text,
        country: cid.toString(),
      );

      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_commission']}');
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
      final cid = selectedCountryId;
      if (cid == null) return;

      final data = await _databaseHelper.search(
        isReceived ? 'received_inter_djamo' : 'djamo_inter',
        isReceived ? montantRecevoir.text : montant.text,
        country: cid.toString(),
      );
      frais = double.parse('${data['data']['amount_pay']}');
      frais1 = double.parse('${data['data']['amount_commission']}');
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

  Future<void> choiceActionCountry(String choice) async {
    setState(() {
      userCountry = choice;
      for (var element in itemsPays) {
        if (element['name'] == choice) {
          indicatif = element['indecative'];
          countryId = element['id'];
        }
      }
    });
  }

  Future<void> _submit() async {
    if (userCountry != 'Pays du destinataire' &&
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Transfert Rechargement',
          phoneEnvoyer: phone.text,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: null,
          rectoCommander: null,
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
          versoCommander: null,
          providerCommander: null,
          phoneCredit: null,
          montantCredit: null,
          providerCreditId: null,
          countryCommanderId: null,
          countryCreditId: null,
          countryEnvoyerId: null,
          countryFactureId: null,
          countryRechargementId: countryId,
          countryVirementId: null,
        ),
      );
    } else
      Toast().errorToast(context, 'Oups ! tous les champs sont requis');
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
          type: 'Djamo Inter',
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
          countryRechargementId: countryId,
          countryVirementId: null,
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
          type: 'Push Inter',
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
          nomRechargement: name.text,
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
          countryRechargementId: countryId,
          countryVirementId: null,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    getPays();

    if (widget.userCountry != null &&
        widget.countryId != null &&
        widget.indicatif != null) {
      userCountry = widget.userCountry;
      countryId = widget.countryId;
      _countryId = widget.countryId;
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
                      Expanded(
                        // <--- AJOUT ESSENTIEL
                        child: Row(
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

                            Expanded(
                              // <--- AJOUT ESSENTIEL POUR LE TEXTE
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AutoSizeText(
                                    widget.item['name'] ?? 'Opérateur',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onSurface,
                                    ),
                                    maxLines: 1,
                                    minFontSize: 14,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Rechargement de carte à l'international",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildTransactionForm(CombineProvider combineProvider) {
    final size = MediaQuery.of(context).size;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCountrySelector(),

          if (widget.item['name'] == 'Push' ||
              widget.item['name'] == 'Djamo') ...[
            CustomTextField(
              controller: phone,
              label: 'Numéro de téléphone',
              prefix: '$indicatif',
              keyboardType: TextInputType.text,
              validator: (value) => value == null || value.isEmpty
                  ? 'Le champs ne peut pas être vide !'
                  : null,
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

          if (widget.item['name'] != 'Push' &&
              widget.item['name'] != 'Djamo') ...[
            CustomTextField(
              controller: identifiant,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              label: 'ID (10 chiffres au dos de la carte)',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                } else if (value.length < 10 || value.length > 10) {
                  return '10 chiffres obligatoires';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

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

          const SizedBox(height: 10),

          CustomTextField(
            controller: montant,
            label: 'Montant à envoyer (${combineProvider.currencie})',
            keyboardType: Decimal().keyboardType,
            inputFormatters: Decimal().inputFormatters,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  commission = 0.0;
                });
                return;
              }

              if (widget.item['name'] == 'Push') {
                searchForPush();
              } else if (widget.item['name'] == 'Djamo') {
                searchForDjamo();
              } else {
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

          const SizedBox(height: 12),

          if (widget.item['name'] == 'Djamo') ...[
            ImageSelector(
              label: 'Image code QR',
              image: _image,
              onTap: _showImageSourceDialog,
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 12),

          CustomTextField(
            controller: montantRecevoir,
            label: 'Montant à recevoir',
            keyboardType: TextInputType.number,
            readOnly: true,

            onChanged: (value) => value.isEmpty
                ? setState(() {
                    montant.text = '';
                    frais = 0.0;
                    commission = 0.0;
                  })
                : search(isReceived: true),
            validator: (value) {
              if (value!.isEmpty) return 'Champs obligatoire !';
              return null;
            },
          ),

          // Détails des frais
          const SizedBox(height: 12),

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
          const SizedBox(height: 32),

          if (widget.item['name'] == 'Djamo') ...[
            CustomPaymentButton(
              onPressed: _submitDjamo,
              label: 'Recharger Djamo maintenant',
              icon: Icons.payment,
            ),
          ],

          if (widget.item['name'] == 'Push') ...[
            CustomPaymentButton(
              onPressed: _submitPush,
              label: 'Recharger Push maintenant',
              icon: Icons.payment,
            ),
          ],

          if (widget.item['name'] != 'Push' &&
              widget.item['name'] != 'Djamo') ...[
            CustomPaymentButton(
              onPressed: _submit,
              label: 'Recharger maintenant',
              icon: Icons.payment,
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
}
