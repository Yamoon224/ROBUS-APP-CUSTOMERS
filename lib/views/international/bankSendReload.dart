// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:async';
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
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../providers/combine.dart';
import '../../widets/decimal.dart';
import '../../widets/lock.dart';

class SendBankSendOperatorPage extends StatefulWidget {
  final item;
  final userCountry;
  final countryId;
  final indicatif;

  const SendBankSendOperatorPage({
    super.key,
    required this.item,
    this.userCountry,
    this.countryId,
    this.indicatif,
  });

  @override
  State<SendBankSendOperatorPage> createState() =>
      _SendBankSendOperatorPageState();
}

class _SendBankSendOperatorPageState extends State<SendBankSendOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController identifiant = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController phoneBenef = TextEditingController();
  TextEditingController numAccount = TextEditingController();
  TextEditingController nameExpe = TextEditingController();
  TextEditingController phoneExpe = TextEditingController();
  TextEditingController numberPiece = TextEditingController();
  TextEditingController swift = TextEditingController();
  TextEditingController datePiece = TextEditingController();
  TextEditingController nameBank = TextEditingController();
  String? _lastErrorMessage;
  Timer? _debounceTimer;
  double frais = 0.0;
  double frais1 = 0.0;
  double commission = 0.0;
  late List itemsPays;
  late String userCountry = 'Pays du destinataire';
  var indicatif;
  late int countryId;
  // ===================== GETTERS =====================
  int? get selectedCountryId => widget.countryId ?? _countryId;
  late CombineProvider combineProvider;
  int? _countryId;
  XFile? _image;
  XFile? _image1;
  String selectedPieceType = 'Type de pièce';
  String? selectedPieceTypeValue;
  Map<String, dynamic>? selectedPieceTypeInfo;
  bool showVersoField = false;
  String wallet = '';
  String message = '';

  _search(String search) async {
    final data = await _databaseHelper.searchUserInternational(search);
    setState(() {
      wallet = data['success'] == true ? data['data']['name'] : '';
      message = search != '' && data['success'] == false ? data['message'] : '';
    });
  }

  searchForBank({isReceived = false, String name = ''}) async {
    if (montant.text.isEmpty && montantRecevoir.text.isEmpty) {
      setState(() {
        frais = 0.0;
        frais1 = 0.0;
        montant.text = '';
        montantRecevoir.text = '';
      });
      return;
    }

    final cid = selectedCountryId;
    if (cid == null) return;

    final data = await _databaseHelper.search(
      isReceived ? 'received_bank_send_inter' : 'bank_send_inter',
      montant.text,
      country: cid.toString(),
    );

    // 🔴 CAS ERREUR (min / max / autre)
    if (data['success'] == false) {
      setState(() {
        frais = 0.0;
        frais1 = 0.0;
      });

      // Si le message d'erreur est le même que le précédent, ne pas afficher
      if (_lastErrorMessage != data['message']) {
        _lastErrorMessage = data['message'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
        );
      }
      return;
    }

    // 🟢 CAS SUCCÈS
    final responseData = data['data'];
    // Réinitialiser le message d'erreur en cas de succès
    _lastErrorMessage = null;

    setState(() {
      frais = double.parse('${responseData['amount_pay']}');
      frais1 = frais;

      if (!isReceived) {
        montantRecevoir.text = '${responseData['amount_receive']}';
      } else {
        montant.text = '${responseData['amount_receive']}';
      }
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

  Widget _buildPieceImagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre de la section
        Text(
          selectedPieceTypeValue == CommonVariable.cni
              ? 'Photos de la CNI'
              : 'Photo du passeport',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(height: 8),

        // Photo unique ou recto
        ImageSelector(
          label: selectedPieceTypeValue == CommonVariable.cni
              ? 'Recto de la CNI'
              : 'Page principale du passeport',
          description: selectedPieceTypeValue == CommonVariable.cni
              ? 'Photo du recto (côté avec photo)'
              : 'Photo de la page avec photo et informations',
          image: _image,
          onTap: _showImageSourceDialog,
          isRequired: true,
        ),

        // Verso uniquement pour CNI
        if (showVersoField) ...[
          const SizedBox(height: 12),
          ImageSelector(
            label: 'Verso de la CNI',
            description: 'Photo du verso (côté avec signature)',
            image: _image1,
            onTap: _showImageSourceDialog1,
            isRequired: true,
          ),
        ],

        // Aide visuelle
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade100),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  selectedPieceTypeValue == CommonVariable.cni
                      ? 'Prenez des photos nettes du recto et verso de votre CNI. Assurez-vous que tous les détails sont visibles.'
                      : 'Prenez une photo nette de la page principale de votre passeport. La photo et les informations doivent être clairement visibles.',
                  style: TextStyle(fontSize: 12, color: Colors.blue.shade800),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Méthodes helpers simplifiées
  String _getPieceNumberLabel() {
    if (selectedPieceTypeValue == null) return 'Numéro de la pièce';

    return selectedPieceTypeValue == CommonVariable.cni
        ? 'Numéro de la CNI'
        : 'Numéro du passeport';
  }

  String? _getPieceNumberHint() {
    switch (selectedPieceTypeValue) {
      case CommonVariable.cni:
        return 'Ex: CNI114567890123 (11 ou plus caractère)';
      case CommonVariable.passeport:
        return 'Ex: AB123456 (2 lettres + 6 chiffres)';
      default:
        return 'Saisir le numéro';
    }
  }

  int? _getPieceNumberMaxLength() {
    switch (selectedPieceTypeValue) {
      case CommonVariable.cni:
        return 13; // CNI française: 13 chiffres
      case CommonVariable.passeport:
        return 9; // Passeport français: 2 lettres + 7 chiffres
      default:
        return null;
    }
  }

  List<TextInputFormatter>? _getPieceNumberInputFormatters() {
    switch (selectedPieceTypeValue) {
      case CommonVariable.cni:
        return [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]'))];
      case CommonVariable.passeport:
        return [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]'))];
      default:
        return null;
    }
  }

  String? _validatePieceNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire';
    }

    final cleanValue = value.trim().toUpperCase();

    // Validation spécifique selon le type de pièce
    switch (selectedPieceTypeValue) {
      case CommonVariable.cni:
        if (cleanValue.length < 11 || cleanValue.length > 13) {
          return 'La CNI doit contenir entre 11 et 13 caractères';
        }

        break;

      case CommonVariable.passeport:
        if (!RegExp(r'^[A-Z]{1,2}\d{6,7}$').hasMatch(cleanValue)) {
          return 'Format: 1-2 lettres suivies de 6-7 chiffres (ex: AB123456)';
        }
        break;
    }

    return null;
  }

  String _getDateLabel() {
    if (selectedPieceTypeValue == CommonVariable.passeport) {
      return 'Date d\'expiration du passeport';
    } else if (selectedPieceTypeValue == CommonVariable.cni) {
      return 'Date de validité de la CNI';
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

        // Vérifier si valide plus de 6 mois
        final sixMonthsFromNow = DateTime(now.year, now.month + 6, now.day);
        if (date.isBefore(sixMonthsFromNow)) {
          return 'Le passeport doit être valide au moins 6 mois';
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    combineProvider = Provider.of<CombineProvider>(context);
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

      // Réinitialiser les champs spécifiques
      phoneBenef.text = '';
      datePiece.text = '';
    });
  }

  choiceActionCountry(String choice) async {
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

  @override
  void dispose() {
    montant.dispose();
    montantRecevoir.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  _submit() async {
    if (_formKey.currentState!.validate()) {
      if (selectedPieceTypeValue == null) {
        Toast().errorToast(context, 'Veuillez sélectionner le type de pièce');
        return;
      }

      // Validation des images selon le type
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

      final combineProvider = Provider.of<CombineProvider>(
        context,
        listen: false,
      );
      final firstname = combineProvider?.user?['firstname'];
      final lastname = combineProvider?.user?['lastname'];

      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Bank send',
          phoneEnvoyer: phone.text,
          rectoCommander: _image != null ? File(_image!.path) : null,
          versoCommander: _image1 != null ? File(_image1!.path) : null,
          montantEnvoyer: montant.text,
          providerEnvoiId: widget.item['id'],
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: selectedPieceTypeValue,
          nameFacture: selectedPieceType,
          providerFactureId: null,
          fullName: name.text,
          phoneTransfert: phoneBenef.text,
          montantEnvoyerTransfert: null,
          countryTransfertId: null,
          providerTransfertId: null,
          phoneVirement: combineProvider.user?['phone'],
          numeroCompteVirement: numAccount.text,
          firstnameVirement: null,
          lastnameVirement: null,
          montantVirement: null,
          providerVirementId: null,
          identifiantRechargement: swift.text,
          montantRechargement: null,
          nomRechargement: [
            firstname,
            lastname,
          ].where((e) => e != null && e.toString().trim().isNotEmpty).join(' '),
          providerRechargementId: null,
          numeroCommander: numberPiece.text,
          emailCommander: nameBank.text,
          addressCommander: datePiece.text,
          // versoCommander: nameBank.text,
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
                                      color: colorScheme.onBackground,
                                    ),
                                    maxLines: 1,
                                    minFontSize: 14,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Rechargement bank send à l'international",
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
          const SizedBox(height: 8),
          CustomTextField(
            controller: name,
            label: 'Nom & prénom du bénéficiaire',
            keyboardType: TextInputType.text,
            validator: (value) => value == null || value.isEmpty
                ? 'Le champs ne peut pas être vide !'
                : null,
          ),
          const SizedBox(height: 10),

          CustomTextField(
            controller: phone,
            label: 'Numero de telephone du bénéficiaire',
            prefix: '${widget.indicatif} ',
            keyboardType: TextInputType.text,
            validator: (value) => value == null || value.isEmpty
                ? 'Le champs ne peut pas être vide !'
                : null,
          ),
          const SizedBox(height: 10),
          CustomTextField(
            controller: numAccount,
            keyboardType: TextInputType.text,
            label: 'Numero du compte du bénéficiaire',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          CustomTextField(
            controller: nameBank,
            label: 'Nom de la banque',
            keyboardType: TextInputType.text,
            validator: (value) => value == null || value.isEmpty
                ? 'Le champs ne peut pas être vide!'
                : null,
          ),

          const SizedBox(height: 10),

          CustomTextField(
            controller: swift,
            label: 'Code swift/IFSC/Bic Code',
            keyboardType: TextInputType.text,
            validator: (value) => value == null || value.isEmpty
                ? 'Le champs ne peut pas être vide!'
                : null,
          ),

          const SizedBox(height: 10),

          if (widget.item['name'] != 'ROBUS') _buildPieceTypeSelector(),
          const SizedBox(height: 12),
          if (widget.item['name'] != 'ROBUS' && selectedPieceTypeValue != null)
            CustomTextField(
              controller: numberPiece,
              keyboardType: TextInputType.text,
              label: _getPieceNumberLabel(),
              hintText: _getPieceNumberHint(),
              maxLength: _getPieceNumberMaxLength(),
              inputFormatters: _getPieceNumberInputFormatters(),
              onChanged: (value) => _search(value),
              validator: _validatePieceNumber,
            ),

          const SizedBox(height: 10),
          if (widget.item['name'] != 'ROBUS' && selectedPieceTypeValue != null)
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
          if (widget.item['name'] != 'ROBUS' &&
              selectedPieceTypeValue != null) ...[
            const SizedBox(height: 12),
            _buildPieceImagesSection(),
            const SizedBox(height: 12),
          ],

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

              searchForBank();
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
            keyboardType: TextInputType.number,
            readOnly: true,

            onChanged: (value) => value.isEmpty
                ? setState(() {
                    montant.text = '';
                    frais = 0.0;
                    commission = 0.0;
                  })
                : searchForBank(isReceived: true),
            validator: (value) {
              if (value!.isEmpty) return 'Champs obligatoire !';
              return null;
            },
          ),

          // Détails des frais
          const SizedBox(height: 12),

          // --- FEES DJAMO ---
          _buildFeesDjamoDetails(combineProvider),
          const SizedBox(height: 32),

          CustomPaymentButton(
            onPressed: _submit,
            label: 'Recharger maintenant',
            icon: Icons.payment,
          ),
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
            label: "* Frais d'envoi : ",
            value: '$frais ${combineProvider.currencie}',
          ),
        ],
      ),
    );
  }
}
