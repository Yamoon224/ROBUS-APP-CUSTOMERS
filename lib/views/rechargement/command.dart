// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/image_selector.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
import '../../config.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/lock.dart';

class CommandeCarte extends StatefulWidget {
  final carte;

  const CommandeCarte({super.key, required this.carte});

  @override
  State<CommandeCarte> createState() => _CommandeCarteState();
}

class _CommandeCarteState extends State<CommandeCarte> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController contact = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController adress = TextEditingController();
  TextEditingController cardNumber = TextEditingController();
  int amount = 0;
  var selected;
  XFile? _image;
  XFile? _image1;
  double frais = 0.0;
  bool _isLoading = false;

  Future<void> search() async {
    if (amount > 0) {
      try {
        final data = await _databaseHelper.search('rechargement', '$amount');
        if (data['data'] != null) {
          setState(() {
            frais =
                double.tryParse(data['data']['amount_pay'].toString()) ?? 0.0;
          });
        }
      } catch (e) {
        print('Erreur lors de la recherche: $e');
      }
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      Toast().errorToast(context, 'Veuillez remplir tous les champs requis');
      return;
    }

    if (selected == null) {
      Toast().errorToast(context, 'Veuillez sélectionner une carte');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final transactionData = Lock(
        img: selected['image'],
        name: selected['name'],
        type: 'Commander sois',
        numeroCommander: contact.text,
        numeroCarteCommander: null,
        emailCommander: email.text,
        addressCommander: adress.text,
        rectoCommander: null,
        versoCommander: null,
        providerCommander: selected['id'],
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
        phoneCredit: null,
        montantCredit: null,
        providerCreditId: null,
        countryCommanderId: null,
        countryCreditId: null,
        countryEnvoyerId: null,
        countryFactureId: null,
        countryRechargementId: null,
        countryVirementId: null,
        nameCustomer: null,
        numberCustomer: null,
        datePiece: null,
        nameReceiver: null,
        numberReceiver: null,
        bankName: null,
        walletId: null,
        amountRetrait: null,
        codeRetrait: null,
        idGame: null,
        amountGame: null,
        fullnameGame: null,
        codeGame: null,
        countryGame: null,
        cityGame: null,
      );

      Helper.nextPage(context, transactionData);
    } catch (e) {
      Toast().errorToast(context, 'Une erreur est survenue');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartesDisponibles = widget.carte
        .where((c) => (c['amount'] ?? 0) != 0)
        .toList();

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
                const SizedBox(height: 15),

                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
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
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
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
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    "Commander une carte",
                                    style: TextStyle(
                                      fontSize: (size.width * 0.05).clamp(
                                        16,
                                        26,
                                      ),
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onBackground,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                Container(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sélection des cartes
                        Container(
                          height: 140,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: cartesDisponibles.length,
                            itemBuilder: (context, index) {
                              final carte = cartesDisponibles[index];
                              final isSelected =
                                  selected != null &&
                                  selected['id'] == carte['id'];

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selected = carte;
                                    amount = carte['amount'];
                                  });
                                  search();
                                },
                                child: Container(
                                  width: 120,
                                  margin: EdgeInsets.only(
                                    right: index < cartesDisponibles.length - 1
                                        ? 12
                                        : 0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? CommonVariable.color.withOpacity(0.1)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? CommonVariable.color
                                          : Colors.grey.shade200,
                                      width: isSelected ? 2 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Image.network(
                                          '${carte['image']}',
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) => Icon(
                                            Icons.credit_card,
                                            size: 40,
                                            color: Colors.grey.shade400,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: Text(
                                          carte['name'],
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${carte['amount']} ${combineProvider.currencie}',
                                        style: TextStyle(
                                          color: CommonVariable.color,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 15),

                        Form(
                          key: _formKey,
                          child: Container(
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
                            child: _buildOrderCardForm(combineProvider),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCardForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: email,
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Ce champ est requis';
              } else if (!value.contains('@')) {
                return 'Email invalide';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          CustomTextField(
            controller: adress,
            label: 'Adresse de résidence',
            keyboardType: TextInputType.text,
            validator: (value) =>
                value == null || value.isEmpty ? 'Ce champ est requis' : null,
          ),
          const SizedBox(height: 24),

          const SizedBox(height: 24),

          // Détails des frais
          if (selected != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Résumé de la commande',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FeeRow(label: 'Carte sélectionnée:', value: selected['name'] ,
                    iconColor: Colors.green,
                    isTotal: false,
                    icon: Icons.credit_card_outlined),
                  const SizedBox(height: 8),
                  FeeRow(
                    label: 'Coût de la carte:',
                    value: '${selected['amount']} ${combineProvider.currencie}',
                    iconColor: Colors.purple,
                    isTotal: false,
                    icon: Icons.credit_card_outlined,
                  ),
                  const SizedBox(height: 8),
                  FeeRow(
                    label: 'Total à payer:',
                    value:
                        '${(selected['amount'] + frais).toStringAsFixed(2)} ${combineProvider.currencie}',
                    isTotal: true,
                    icon: Icons.send_outlined,
                    iconColor: Colors.green,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],

          // Bouton de commande
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: CommonVariable.color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 18),
                elevation: 2,
                shadowColor: CommonVariable.color.withOpacity(0.3),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Commander la carte',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
