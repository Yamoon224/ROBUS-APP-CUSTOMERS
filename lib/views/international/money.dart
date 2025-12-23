// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, curly_braces_in_flow_control_structures, unrelated_type_equality_checks, use_build_context_synchronously
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:robus/debug.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/image_selector.dart';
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
  late List itemsPays;
  late String userCountry;
  late int countryId;
  var indicatif;
  String wallet = '';
  String message = '';
  double frais = 0.0;
  double commission = 0.0;
  XFile? _image;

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
            name == 'ROBUS' ? 'inter-robus' : 'inter-money',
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
            name == 'ROBUS' ? 'inter-robus' : 'inter-money',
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
            name == 'ROBUS' ? 'received_inter-robus' : 'received_inter-money',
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
            name == 'ROBUS' ? 'received_inter-robus' : 'received_inter-money',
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

  Future<void> _search(String search) async {
    final data = await _databaseHelper.searchUserInternational(search);
    setState(() {
      wallet = data['success'] == true ? data['data']['name'] : '';
      message = search != '' && data['success'] == false ? data['message'] : '';
    });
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

  Future<void> _submit() async {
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
          rectoCommander: File(_image!.path),
          nameCustomer: nameCustomer.text,
          numberCustomer: numberCustomer.text,
          datePiece: datePiece.text,
          nameFacture: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          phoneTransfert: phone.text,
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
          versoCommander: null,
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
    } else
      Toast().errorToast(context, 'Oups ! tous les champs sont requis');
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
    final size = MediaQuery.of(context).size;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCountrySelector(),

          CustomTextField(
            controller: phone,
            label: widget.item['name'] == 'ROBUS'
                ? 'N° de compte'
                : 'Numéro de téléphone du béneficiaire',
            prefix: widget.item['name'] == 'ROBUS' ? '' : '$indicatif',
            sufix: widget.item['name'] == 'ROBUS' ? wallet : '',
            keyboardType: TextInputType.text,

            // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide !';
              } else if (widget.item['name'] == 'ROBUS' &&
                  (value.length < 8 || value.length > 8)) {
                return '8 caractères obligatoire !';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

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
          CustomTextField(
            controller: nameCustomer,
            keyboardType: TextInputType.text,
            label: userCountry == 'Nigeria'
                ? "Nom et prénoms de l'expéditeur"
                : 'Nom du deposant',

            onChanged: (value) => _search(value),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide !';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Visibility(
            visible: widget.item['name'] != 'ROBUS',
            child: CustomTextField(
              controller: numberCustomer,
              keyboardType: TextInputType.text,
              label: 'Numéro de la pièce',
              onChanged: (value) => _search(value),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide !';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 12),

          Visibility(
            visible: widget.item['name'] != 'ROBUS',
            child: TextFormField(
              controller: datePiece,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: 'Date de validité de la pièce',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                ),
                fillColor: Colors.grey.shade200,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 5),
              ),
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  locale: const Locale("fr", "FR"),
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  cancelText: 'Retour',
                );

                if (pickedDate != null) {
                  setState(
                    () => datePiece.text =
                        '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}',
                  );
                } else {}
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide !';
                }
                return null;
              },
              style: const TextStyle(color: Colors.black),
            ),
          ),

          const SizedBox(height: 12),

          ImageSelector(
            label: 'Image de la piece',
            image: _image,
            onTap: _selectImage,
          ),
          const SizedBox(height: 12),
          // Détails des frais
          const SizedBox(height: 12),

          _buildFeesDetails(combineProvider),
          const SizedBox(height: 32),

          // Bouton de paiement
          CustomPaymentButton(
            onPressed: _submit,
            label: 'Envoiyer maintenant',
            icon: Icons.payment,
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
              label: "* Frais d'envoi : ",
              value: '$frais ${combineProvider.currencie}',
            ),
        ],
      ),
    );
  }
}
