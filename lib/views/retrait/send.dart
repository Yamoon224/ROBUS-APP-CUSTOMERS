// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pinput/pinput.dart';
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
  bool _isPageReady = false;
  bool _isLoadingData = false;
  bool _isLoadingContact = false;

  Future<void> search({isReceived = false, String name = ''}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        'robus',
        walletId: phone.text,
        montant.text,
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

  Future<void> searchMoney({isReceived = false, String name = ''}) async {
    if (montant.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        'drawal_transaction',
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
      if (step == 1) {
        Toast().loading();
        final data = await _databaseHelper.retraitFirstStep(
          montant.text,
          walletId,
        );
        if (data['success']) {
          EasyLoading.dismiss();
          codeIsSend = true;
          step = 2;
          setState(() {});
        } else {
          EasyLoading.dismiss();
          Toast().errorToast(context, data['message']);
        }
      } else {
        if (code.isNotEmpty) {
          return Helper.nextPage(
            context,
            Lock(
              img: '${CommonVariable.imgRoute}retrait.png',
              name: 'Retrait de fond',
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
              addressCommander: reference.text,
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
        } else
          Toast().errorToast(context, 'Veuillez saisir le code otp reçu');
      }
    }
  }

  Future<void> _submitMooney() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Mooney drawal',
          phoneEnvoyer: phone.text,
          montantEnvoyer: null,
          providerEnvoiId: widget.item['id'],
          nameFacture: null,
          fullName: name.text,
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
  void initState() {
    super.initState();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    final firstName = combineProvider.user['firstname'] ?? '';
    final lastName = combineProvider.user['lastname'] ?? '';
    name = TextEditingController(text: '$firstName $lastName'.trim());
    _initializePageData();
  }

  @override
  void dispose() {
    phone.dispose();
    montant.dispose();
    montantRecevoir.dispose();
    super.dispose();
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
                    'Après le retrait, le client doit communiquer la référence du retrait MOOV au sous-distributeur afin de valider l\'opération dans ROBUS.',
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
          ],
          const SizedBox(height: 12),

          // --- NUMÉRO DE RETRAIT / WALLET ---
          if (widget.item['id'] == 128) ...[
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

          if (widget.item['id'] != 128) ...[
            _buildPhoneFieldWithContact(combineProvider),

            const SizedBox(height: 16),
            CustomTextField(
              controller: name
                ..text = widget.item['name'] == 'Robus' ? wallet : name.text,
              readOnly: true,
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

          if (widget.item['id'] == 128) ...[
            CustomTextField(
              controller: name
                ..text = widget.item['name'] == 'Robus' ? wallet : name.text,
              readOnly: widget.item['name'] == 'Robus',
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

          // --- IMAGE QR (ID:142) ---
          if (widget.item['id'] == 142) ...[
            ImageSelector(
              label: 'Image code QR',
              image: _image,
              onTap: _showImageSourceDialog,
            ),

            const SizedBox(height: 12),
          ],

          // --- MONTANT (conditionnel) ---
          if (![128, 142, 143, 144].contains(widget.item['id'])) ...[
            CustomTextField(
              controller: montant,
              label: 'Montant à retirer ${combineProvider.currencie}',
              keyboardType: Decimal().keyboardType,
              isRequired: true,

              onChanged: (value) {
                if (value.isEmpty) {
                  setState(() {
                    montantRecevoir.text = '';
                    frais = 0.0;
                    _showPieceFields = false;
                  });
                  return;
                }
                searchMoney();
              },

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champ ne peut pas être vide!';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),
          ],

          // --- MONTANT pour ID:128 ---
          if (widget.item['id'] == 128) ...[
            CustomTextField(
              controller: montant,
              label: 'Montant à retirer ${combineProvider.currencie}',
              keyboardType: Decimal().keyboardType,
              inputFormatters: Decimal().inputFormatters,
              onEditingComplete: () {
                if (montant.text.isNotEmpty) {
                  search(name: widget.item['name']);
                }
              },
              onChanged: (value) {
                if (value.isEmpty) {
                  setState(() => montantRecevoir.text = '');
                  return;
                }
                search(name: widget.item['name']);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champ ne peut pas être vide!';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
          ],

          // --- MONTANT pour ID:142,143,144 ---
          if ([142, 143, 144].contains(widget.item['id'])) ...[
            CustomTextField(
              controller: montant,
              readOnly: widget.item['name'] == 'Robus' && walletId.isEmpty,
              label: 'Montant à retirer ${combineProvider.currencie}',
              keyboardType: Decimal().keyboardType,
              inputFormatters: Decimal().inputFormatters,
              onEditingComplete: () {
                if (montant.text.isNotEmpty) {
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
                if (widget.item['id'] == 142) {
                  searchForDjamo();
                } else if (widget.item['id'] == 143) {
                  searchForPush();
                } else if (widget.item['id'] == 144) {
                  searchForTresortMoney();
                } else {
                  search();
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champ ne peut pas être vide!';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),
          ],

          // --- MONTANT À RECEVOIR ---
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
          const SizedBox(height: 12),

          // --- PIÈCE D'IDENTITÉ (conditionnel) ---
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
            const SizedBox(height: 8),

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
              ],
              onChanged: (value) =>
                  setState(() => pieceTypeController.text = value ?? ''),
              validator: (value) {
                if (_showPieceFields && (value == null || value.isEmpty)) {
                  return 'Le type de pièce est obligatoire !';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            CustomTextField(
              controller: pieceNumberController,
              label: 'Numéro de la pièce',
              isRequired: true,
              keyboardType: TextInputType.text,
              validator: (value) {
                if (_showPieceFields && (value == null || value.isEmpty)) {
                  return 'Le numéro de la pièce est obligatoire !';
                }
                if (value != null && value.length < 4) {
                  return 'Numéro de pièce invalide !';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
          ],

          // --- CODE DE VALIDATION ---
          if (codeIsSend) ...[
            if (codeIsSend) ...[
              // Section de saisie du code
              const SizedBox(height: 20),

              // En-tête avec icône
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.security_rounded,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Code de validation",
                        style: TextStyle(
                          fontFamily: 'Roboto-Bold',
                          fontSize: 18,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Message d'instruction
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  "Veuillez saisir le code de validation reçu par le client",
                  style: TextStyle(
                    fontFamily: 'Roboto-Medium',
                    fontSize: 15,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.8),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 24),

              // Champ PIN avec label flottant
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Label flottant

                    // Champ PIN
                    Center(
                      child: Pinput(
                        onCompleted: (pin) => setState(() => code = pin),
                        onChanged: (value) => setState(() => code = value),
                        length: 4, // Spécifiez la longueur du code
                        obscureText: false,
                        defaultPinTheme: PinTheme(
                          width: 56,
                          height: 56,
                          textStyle: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withOpacity(0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        focusedPinTheme: PinTheme(
                          width: 56,
                          height: 56,
                          textStyle: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                        submittedPinTheme: PinTheme(
                          width: 56,
                          height: 56,
                          textStyle: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                        ),
                        errorPinTheme: PinTheme(
                          width: 56,
                          height: 56,
                          textStyle: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.error.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.error,
                              width: 1.5,
                            ),
                          ),
                        ),
                        cursor: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          width: 2,
                          height: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        errorTextStyle: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontFamily: 'Roboto-Medium',
                          fontSize: 14,
                        ),
                        showCursor: true,
                        hapticFeedbackType: HapticFeedbackType.lightImpact,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Indicateur de nombre de caractères
                    Center(
                      child: Text(
                        "4 chiffres requis",
                        style: TextStyle(
                          fontFamily: 'Roboto-Regular',
                          fontSize: 13,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ],

          // --- DÉTAILS DES FRAIS ---
          _buildFeesDetails(combineProvider),
          const SizedBox(height: 32),

          // --- BOUTON DE PAIEMENT ---
          if ([125, 126, 127].contains(widget.item['id'])) ...[
            CustomPaymentButton(
              onPressed: _submitMooney,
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
                  ? 'Numéro du wallet'
                  : widget.item['id'] == 142
                  ? 'Numéro de téléphone'
                  : 'Numéro de retrait',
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
