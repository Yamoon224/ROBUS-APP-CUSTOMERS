// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, curly_braces_in_flow_control_structures, unrelated_type_equality_checks, use_build_context_synchronously
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:robus/debug.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/contact_helper.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/image_selector.dart';
import 'package:robus/widets/piece_help.dart';
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../helpers/navigate.dart';
import '../../providers/combine.dart';
import '../../widets/decimal.dart';
import '../../widets/lock.dart';

class SendMobileMoneyOperatorPage extends StatefulWidget {
  final item;
  final userCountry;
  final countryId;
  final indicatif;

  const SendMobileMoneyOperatorPage({
    super.key,
    required this.item,
    this.userCountry,
    this.countryId,
    this.indicatif,
  });

  @override
  State<SendMobileMoneyOperatorPage> createState() =>
      _SendMobileMoneyOperatorPageState();
}

class _SendMobileMoneyOperatorPageState
    extends State<SendMobileMoneyOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController phone = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController nameCustomer = TextEditingController();
  TextEditingController numberCustomer = TextEditingController();
  TextEditingController datePiece = TextEditingController();
  TextEditingController nameReceiver = TextEditingController();
  TextEditingController numberReceiver = TextEditingController();
  TextEditingController bankName = TextEditingController();
  TextEditingController full_name_push = TextEditingController();
  late List itemsPays;
  late String userCountry;
  late int countryId;
  var indicatif;
  String wallet = '';
  String walletId = '';
  String message = '';
  double frais = 0.0;
  double commission = 0.0;
  XFile? _image;
  XFile? _image1;
  String selectedPieceType = 'Type de pièce';
  String? selectedPieceTypeValue;
  Map<String, dynamic>? selectedPieceTypeInfo;
  bool showVersoField = false;
  late CombineProvider combineProvider;
  bool _isLoadingContact = false;

  Future<void> search({isReceived = false, String name = ''}) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final combineProvider = Provider.of<CombineProvider>(
        context,
        listen: false,
      );
      if (!isReceived) {
        if (userCountry != 'Pays du destinataire' &&
            combineProvider.user['country'] == "Côte d'Ivoire") {
          final data = await _databaseHelper.searchRobusWhenUserInCI(
            name == 'Robus' ? 'inter-robus' : 'inter-money',
            countryId,
            widget.userCountry,
            montantEnvoyer.text,
            widget.item['id'],
          );
          frais = double.parse('${data['data']['amount_pay']}');
          commission = double.parse('${data['data']['amount_commission']}');
          if (!isReceived)
            montantRecevoir.text = '${data['data']['amount_receive']}';
          else
            montantEnvoyer.text = '${data['data']['amount_receive']}';
          setState(() {});
        } else if (combineProvider.user['country'] != "Côte d'Ivoire") {
          final data = await _databaseHelper.search(
            name == 'Robus' ? 'inter-robus' : 'inter-money',
            montantEnvoyer.text,
            country: widget.userCountry,
            providerId: widget.item['id'],
          );
          frais = double.parse('${data['data']['amount_pay']}');
          commission = double.parse('${data['data']['amount_commission']}');
          if (!isReceived)
            montantRecevoir.text = '${data['data']['amount_receive']}';
          else
            montantEnvoyer.text = '${data['data']['amount_receive']}';
          setState(() {});
        } else
          Toast().errorToast(
            context,
            'Veuillez sélectionnez le pays du destinataire',
          );
      } else {
        if (userCountry != 'Pays du destinataire' &&
            combineProvider.user['country'] == "Côte d'Ivoire") {
          final data = await _databaseHelper.searchRobusWhenUserInCI(
            name == 'Robus' ? 'received_inter-robus' : 'received_inter-money',
            countryId,
            widget.userCountry,
            montantRecevoir.text,
            widget.item['id'],
          );
          frais = double.parse('${data['data']['amount_pay']}');
          commission = double.parse('${data['data']['amount_commission']}');
          if (!isReceived)
            montantRecevoir.text = '${data['data']['amount_receive']}';
          else
            montantEnvoyer.text = '${data['data']['amount_receive']}';
          setState(() {});
        } else if (combineProvider.user['country'] != "Côte d'Ivoire") {
          final data = await _databaseHelper.search(
            name == 'Robus' ? 'received_inter-robus' : 'received_inter-money',
            montantRecevoir.text,
            country: widget.userCountry,
            providerId: widget.item['id'],
          );
          frais = double.parse('${data['data']['amount_pay']}');
          commission = double.parse('${data['data']['amount_commission']}');
          if (!isReceived)
            montantRecevoir.text = '${data['data']['amount_receive']}';
          else
            montantEnvoyer.text = '${data['data']['amount_receive']}';
          setState(() {});
        } else
          Toast().errorToast(
            context,
            'Veuillez sélectionnez le pays du destinataire',
          );
      }
    } else {
      frais = 0.0;
      commission = 0.0;
      montantEnvoyer.text = '';
      montantRecevoir.text = '';
      setState(() {});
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


  @override
  void dispose() {
    phone.dispose();
    montantEnvoyer.dispose();
    montantRecevoir.dispose();
    nameCustomer.dispose();
    numberCustomer.dispose();
    datePiece.dispose();
    nameReceiver.dispose();
    numberReceiver.dispose();
    bankName.dispose();
    full_name_push.dispose();
    super.dispose();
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

  Future<void> _selectImage1(ImageSource source) async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (pickedImage != null) {
      setState(() => _image1 = pickedImage);
    }
  }

  Map<String, dynamic>? get selectedPieceConfig {
    return CommonVariable.typePieceOptions.firstWhere(
      (e) => e['value'] == selectedPieceTypeValue,
      orElse: () => {},
    );
  }

  String get pieceNumberLabel {
    return selectedPieceConfig?['numberLabel'] ?? 'Numéro de la pièce';
  }

  String? get pieceNumberHint {
    return selectedPieceConfig?['numberHint'] ?? 'Saisir le numéro';
  }

  int? get pieceNumberMaxLength {
    return selectedPieceConfig?['maxLength'];
  }

  List<TextInputFormatter>? get pieceNumberInputFormatters {
    return [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]'))];
  }

  String? validatePieceNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire';
    }

    final config = selectedPieceConfig;
    if (config == null || config.isEmpty) return null;

    final cleanValue = value.trim().toUpperCase();
    final regex = RegExp(config['numberRegex']);
    final min = config['minLength'];
    final max = config['maxLength'];

    if (cleanValue.length < min || cleanValue.length > max) {
      return 'Le numéro doit contenir entre $min et $max caractères';
    }

    if (!regex.hasMatch(cleanValue)) {
      return config['numberHint'];
    }

    return null;
  }

  String _getDateLabel() {
    if (selectedPieceTypeValue == CommonVariable.passeport) {
      return 'Date d\'expiration du passeport';
    } else if (selectedPieceTypeValue == CommonVariable.cni) {
      return 'Date de validité de la CNI';
    } else if (selectedPieceTypeValue == CommonVariable.permis) {
      return 'Date de validité du permis';
    } else if (selectedPieceTypeValue == CommonVariable.carte) {
      return 'Date de validité de la carte';
    }
    return 'Date de validité de la pièce';
  }

  String? _validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ce champ est obligatoire';
    }

    // Validation de base du format
    try {
      final parts = value.split('/');
      if (parts.length != 3) return 'Format invalide (JJ/MM/AAAA)';

      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);

      if (day < 1 || day > 31) return 'Jour invalide';
      if (month < 1 || month > 12) return 'Mois invalide';
      if (year < 1900 || year > 2100) return 'Année invalide';

      final date = DateTime(year, month, day);
      final now = DateTime.now();

      // Validation spécifique pour passeport
      if (selectedPieceTypeValue == CommonVariable.passeport) {
        if (date.isBefore(now)) {
          return 'Le passeport est expiré';
        }
      }

      if (selectedPieceTypeValue == CommonVariable.permis) {
        if (date.isBefore(now)) {
          return 'Le permis est expiré';
        }
      }

      if (selectedPieceTypeValue == CommonVariable.carte) {
        if (date.isBefore(now)) {
          return 'La carte consulaire est expirée';
        }
      }

      // Validation pour CNI
      if (selectedPieceTypeValue == CommonVariable.cni && date.isBefore(now)) {
        return 'La CNI est expirée';
      }
    } catch (e) {
      return 'Date invalide (format JJ/MM/AAAA)';
    }

    return null;
  }

  Widget _buildPieceTypeSelector() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Type de pièce d\'identité',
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
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300, width: 1),
              boxShadow: [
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
                borderRadius: BorderRadius.circular(12),
                child: PopupMenuButton<Map<String, dynamic>>(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  onSelected: (pieceInfo) {
                    choiceTypePiece(pieceInfo['label'], pieceInfo);
                  },
                  itemBuilder: (BuildContext context) {
                    return CommonVariable.typePieceOptions.map((piece) {
                      return PopupMenuItem<Map<String, dynamic>>(
                        value: piece,
                        height: 56,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: CommonVariable.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  piece['icon'],
                                  color: CommonVariable.color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      piece['label'],
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                        fontFamily: 'Roboto',
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      piece['description'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                        fontFamily: 'Roboto',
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
                      );
                    }).toList();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: selectedPieceTypeValue != null
                                ? CommonVariable.color.withOpacity(0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            selectedPieceTypeInfo?['icon'] ??
                                Icons.badge_outlined,
                            color: selectedPieceTypeValue != null
                                ? CommonVariable.color
                                : Colors.grey.shade500,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedPieceType,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: selectedPieceTypeValue != null
                                      ? Colors.black87
                                      : Colors.grey.shade600,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                              if (selectedPieceTypeInfo?['description'] != null)
                                Text(
                                  selectedPieceTypeInfo!['description'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontFamily: 'Roboto',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          color: CommonVariable.color,
                          size: 28,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieceImagesSection() {
    final config = selectedPieceConfig;

    if (config == null || config.isEmpty) {
      return const SizedBox.shrink();
    }

    final int photosRequired = config['photosRequired'] ?? 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre
        Text(
          'Photos de ${config['label']}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 8),

        // Recto ou photo unique
        ImageSelector(
          label: config['rectoLabel'] ?? config['photoLabel'],
          description: photosRequired == 1
              ? 'Photo claire et lisible'
              : 'Photo du recto (côté principal)',
          image: _image,
          onTap: _showImageSourceDialog,
          isRequired: true,
        ),

        // Verso si requis
        if (photosRequired == 2) ...[
          const SizedBox(height: 12),
          ImageSelector(
            label: config['versoLabel'],
            description: 'Photo du verso',
            image: _image1,
            onTap: _showImageSourceDialog1,
            isRequired: true,
          ),
        ],

        // Aide visuelle
        const SizedBox(height: 8),
        PieceHelp(config: config),
      ],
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

  Future<void> _showImageSourceDialog1() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sélectionner une image'),
        content: const Text('Choisissez la source de l\'image'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _selectImage1(ImageSource.gallery);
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
              _selectImage1(ImageSource.camera);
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

  Future<void> _search(String search) async {
    setState(() => walletId = search);
    final data = await _databaseHelper.searchUserInternational(search);
    setState(() {
      wallet = data['success'] == true ? data['data']['name'] : '';
      message = search != '' && data['success'] == false ? data['message'] : '';
    });
  }

  getPays() async {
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

    if (widget.item['name'] != 'Robus') {
      
      if (selectedPieceTypeValue == null) {
        Toast().errorToast(context, 'Veuillez sélectionner le type de pièce');
        return;
      }

      if (_image == null) {
        Toast().errorToast(
          context,
          selectedPieceTypeValue == CommonVariable.cni
              ? 'Veuillez ajouter le recto de la CNI'
              : 'Veuillez ajouter la photo du passeport',
        );
        return;
      }

      if (selectedPieceTypeValue == CommonVariable.cni && _image1 == null) {
        Toast().errorToast(context, 'Veuillez ajouter le verso de la CNI');
        return;
      }

    }

    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    final firstname = combineProvider?.user?['firstname'];
    final lastname = combineProvider?.user?['lastname'];

    if (userCountry != 'Pays du destinataire' &&
        _formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Transfert Money',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          rectoCommander: _image != null ? File(_image!.path) : null,
          versoCommander: _image1 != null ? File(_image1!.path) : null,
          nameCustomer: [
            firstname,
            lastname,
          ].where((e) => e != null && e.toString().trim().isNotEmpty).join(' '),
          numberCustomer: numberCustomer.text,
          datePiece: datePiece.text,
          typeChoixFacture: selectedPieceTypeValue,
          nameFacture: selectedPieceType,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          providerFactureId: null,
          phoneTransfert: phone.text,
          fullName: full_name_push.text,
          montantEnvoyerTransfert: montantEnvoyer.text,
          countryTransfertId: countryId,
          providerTransfertId: widget.item['id'],
          nameReceiver: nameReceiver.text,
          numberReceiver: numberReceiver.text,
          bankName: bankName.text,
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
          providerCommander: null,
          phoneCredit: null,
          montantCredit: null,
          providerCreditId: null,
          countryCommanderId: null,
          countryCreditId: null,
          countryEnvoyerId: countryId,
          countryFactureId: null,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    } else {
      Toast().errorToast(context, 'Veuillez remplir tous les champs requis');
    }
  }

  void choiceTypePiece(String choice, Map<String, dynamic>? pieceInfo) {
    setState(() {
      selectedPieceType = choice;
      selectedPieceTypeValue = choice;
      selectedPieceTypeInfo = pieceInfo;

      // Gérer l'affichage du verso
      showVersoField = (selectedPieceTypeValue == CommonVariable.cni);

      // Réinitialiser les images si changement de type
      if (_image != null || _image1 != null) {
        _image = null;
        _image1 = null;
      }

      datePiece.text = '';
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    combineProvider = Provider.of<CombineProvider>(context);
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
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCountrySelector(),
          if (widget.item['name'] == 'Robus') ...[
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

            CustomTextField(
              controller: full_name_push
                ..text = widget.item['name'] == 'Robus'
                    ? wallet
                    : full_name_push.text,
              readOnly: widget.item['name'] == 'Robus',
              label: 'Nom & Prénom du béneficiaire',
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
          if (widget.item['name'] != 'Robus') ...[
           _buildPhoneFieldWithContact(combineProvider),
            const SizedBox(height: 12),

            CustomTextField(
              controller: full_name_push,
              keyboardType: TextInputType.text,
              label: 'Nom et prénoms du bénéficiaire',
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

          if (widget.item['name'] == 'Remittance Money') ...[
            const SizedBox(height: 15),
            CustomTextField(
              controller: nameReceiver,
              keyboardType: TextInputType.text,
              label: 'Nom et prénoms du bénéficiaire',
              onChanged: (value) => _search(value),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: numberReceiver,
              keyboardType: TextInputType.text,
              label: 'Numéro de compte du bénéficiaire',
              onChanged: (value) => _search(value),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: bankName,
              keyboardType: TextInputType.text,
              label: 'Nom de la banque',
              onChanged: (value) => _search(value),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 12),
          CustomTextField(
            controller: montantEnvoyer,
            keyboardType: Decimal().keyboardType,
            inputFormatters: Decimal().inputFormatters,
            label: 'Montant à envoyer (${combineProvider.currencie})',
            onChanged: (value) => value.isEmpty
                ? setState(() {
                    montantRecevoir.text = '';
                    frais = 0.0;
                    commission = 0.0;
                  })
                : search(name: widget.item['name']),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: montantRecevoir,
            label: 'Montant à recevoir',
            readOnly: true,
            keyboardType: Decimal().keyboardType,
            onChanged: (value) => value.isEmpty
                ? setState(() {
                    montantRecevoir.text = '';
                    frais = 0.0;
                    commission = 0.0;
                  })
                : search(isReceived: true, name: widget.item['name']),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),
          if (widget.item['name'] != 'Robus') _buildPieceTypeSelector(),
          const SizedBox(height: 12),

          if (widget.item['name'] != 'Robus' && selectedPieceTypeValue != null)
            CustomTextField(
              controller: numberCustomer,
              keyboardType: TextInputType.text,
              label: pieceNumberLabel,
              hintText: pieceNumberHint,
              maxLength: pieceNumberMaxLength,
              onChanged: (value) => _search(value),
            ),
          const SizedBox(height: 12),
          if (widget.item['name'] != 'Robus' && selectedPieceTypeValue != null)
            CustomTextField(
              controller: datePiece,
              keyboardType: TextInputType.datetime,
              label: _getDateLabel(),
              readOnly: true,
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  locale: const Locale("fr", "FR"),
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );

                if (pickedDate != null) {
                  setState(() {
                    datePiece.text =
                        '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
                  });
                }
              },
              validator: _validateDate,
            ),
          // Section photos conditionnelle
          if (widget.item['name'] != 'Robus' &&
              selectedPieceTypeValue != null) ...[
            const SizedBox(height: 12),
            _buildPieceImagesSection(),
            const SizedBox(height: 12),
          ],
          // Détails des frais
          _buildFeesDetails(combineProvider),
          const SizedBox(height: 32),
          // Bouton de paiement
          CustomPaymentButton(
            onPressed: _submit,
            label: 'Envoyer maintenant',
            icon: Icons.payment,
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
                  ? 'N° de compte wallet'
                  : 'Numéro de téléphone du béneficiaire',
              prefix: widget.item['name'] == 'Robus' ? '' : '',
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
