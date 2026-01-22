// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, curly_braces_in_flow_control_structures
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
import 'package:robus/widets/toast.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/decimal.dart';
import '../../widets/lock.dart';

class SendVersementOperatorPage extends StatefulWidget {
  final item;
  final userCountry;
  final countryId;
  final indicatif;

  const SendVersementOperatorPage({
    super.key,
    required this.item,
    this.userCountry,
    this.countryId,
    this.indicatif,
  });

  @override
  State<SendVersementOperatorPage> createState() =>
      _SendVersementOperatorPageState();
}

class _SendVersementOperatorPageState extends State<SendVersementOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController bank_code = TextEditingController();
  TextEditingController guichet_code = TextEditingController();
  TextEditingController num_authers = TextEditingController();
  TextEditingController compte = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController numero = TextEditingController();
  late List itemsPays;
  late String userCountry;
  late int countryId;
  var indicatif;
  double frais = 0.0;
  double frais1 = 0.0;
  double commission = 0.0;
  int? _countryId;
  int? get selectedCountryId => widget.countryId ?? _countryId;

  Future<void> search({isReceived = false}) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_inter-versement' : 'inter-versement',
        isReceived ? montantRecevoir.text : montantEnvoyer.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      commission = double.parse('${data['data']['amount_commission']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montantEnvoyer.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      commission = 0.0;
      montantEnvoyer.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> searchForVersement({
    isReceived = false,
    String name = '',
  }) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final cid = selectedCountryId;
      if (cid == null) return;
      final data = await _databaseHelper.search(
        isReceived ? 'received_inter_versment' : 'versment_inter',
        isReceived ? montantRecevoir.text : montantEnvoyer.text,
        country: cid.toString(),
      );

      frais1 = double.parse('${data['data']['amount_pay']}');
      commission = double.parse('${data['data']['amount_commission']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montantEnvoyer.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais1 = 0.0;
      commission = 0.0;
      montantEnvoyer.text = '';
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
    if (_formKey.currentState!.validate() &&
        userCountry != 'Pays du destinataire') {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Transfert Versement',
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
          phoneVirement: '$indicatif${numero.text}',
          numeroCompteVirement: compte.text,
          firstnameVirement: firstname.text,
          lastnameVirement: lastname.text,
          montantVirement: montantEnvoyer.text,
          providerVirementId: widget.item['id'],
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
          countryVirementId: countryId,
        ),
      );
    } else
      Toast().errorToast(context, 'Oups ! tous les champs sont requis');
  }

  Future<void> _submitVersment() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Versement inter',
          phoneEnvoyer: null,
          montantEnvoyer: null,
          providerEnvoiId: null,
          nameFacture: null,
          bankCode: bank_code.text,
          guichetCode: guichet_code.text,
          numeberAuthers: num_authers.text,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          phoneTransfert: null,
          montantEnvoyerTransfert: null,
          countryTransfertId: null,
          providerTransfertId: null,
          phoneVirement: '$indicatif${numero.text}',
          numeroCompteVirement: compte.text,
          firstnameVirement: firstname.text,
          lastnameVirement: lastname.text,
          montantVirement: montantEnvoyer.text,
          providerVirementId: widget.item['id'],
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
          countryVirementId: countryId,
        ),
      );
    }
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
            controller: compte,
            label: 'N° du compte',
            keyboardType: TextInputType.text,
            inputFormatters: Decimal().inputFormatters,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              } else if (value.length < 12 || value.length > 12) {
                return '12 caractères obligatoire';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

          if (widget.item['name'] == 'Remittance Money') ...[
            CustomTextField(
              label: 'Nom',
              controller: firstname,
              keyboardType: TextInputType.text,

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: lastname,
              label: 'Prénoms',
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: numero,
              label: 'Numéro de téléphone',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
          ],

          if (widget.item['name'] != 'Remittance Money' &&
              widget.item['id'] != 129 &&
              widget.item['id'] != 130 &&
              widget.item['id'] != 131 &&
              widget.item['id'] != 132 &&
              widget.item['id'] != 134 &&
              widget.item['id'] != 135 &&
              widget.item['id'] != 136 &&
              widget.item['id'] != 137 &&
              widget.item['id'] != 138 &&
              widget.item['id'] != 139 &&
              widget.item['id'] != 140 &&
              widget.item['id'] != 141) ...[
            CustomTextField(
              label: 'Nom',
              controller: firstname,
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
              controller: lastname,
              label: 'Prénoms',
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
              controller: numero,
              label: 'Numéro de téléphone',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
          ],

          const SizedBox(height: 10),

          CustomTextField(
            controller: montantEnvoyer,
            keyboardType: Decimal().keyboardType,
            inputFormatters: Decimal().inputFormatters,
            label: 'Montant à envoyer (${combineProvider.currencie})',
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  commission = 0.0;
                });
                return;
              }

              if (widget.item['id'] == 129 ||
                  widget.item['id'] == 130 ||
                  widget.item['id'] == 131 ||
                  widget.item['id'] == 132 ||
                  widget.item['id'] == 134 ||
                  widget.item['id'] == 135 ||
                  widget.item['id'] == 136 ||
                  widget.item['id'] == 137 ||
                  widget.item['id'] == 138 ||
                  widget.item['id'] == 139 ||
                  widget.item['id'] == 140 ||
                  widget.item['id'] == 141) {
                searchForVersement();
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
          const SizedBox(height: 10),
          if (widget.item['id'] == 129 ||
              widget.item['id'] == 130 ||
              widget.item['id'] == 131 ||
              widget.item['id'] == 132 ||
              widget.item['id'] == 134 ||
              widget.item['id'] == 135 ||
              widget.item['id'] == 136 ||
              widget.item['id'] == 137 ||
              widget.item['id'] == 138 ||
              widget.item['id'] == 139 ||
              widget.item['id'] == 140 ||
              widget.item['id'] == 141) ...[
            CustomTextField(
              controller: bank_code,
              label: 'Code de la banque',
              isRequired: true,

              keyboardType: TextInputType.text,
              validator: (value) => value == null || value.isEmpty
                  ? 'Le champs ne peut pas être vide !'
                  : null,
            ),
            const SizedBox(height: 10),

            CustomTextField(
              controller: guichet_code,
              label: 'Code Guichet',
              isRequired: true,

              keyboardType: TextInputType.text,
              validator: (value) => value == null || value.isEmpty
                  ? 'Le champs ne peut pas être vide!'
                  : null,
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: num_authers,
              label: 'Cle RIB',
              isRequired: true,

              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champ ne peut pas être vide!';
                }
                if (value.length < 27 || value.length > 28) {
                  return 'La clé RIB doit comporter entre 27 et 28 caractères';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),

          CustomTextField(
            controller: montantRecevoir,
            label: 'Montant à recevoir',
            readOnly: true,
            keyboardType: Decimal().keyboardType,
            onChanged: (value) => value.isEmpty
                ? setState(() {
                    montantEnvoyer.text = '';
                    frais = 0.0;
                    commission = 0.0;
                  })
                : search(isReceived: true),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),
          // Détails des frais
          const SizedBox(height: 10),

          if (widget.item['id'] == 129 ||
              widget.item['id'] == 130 ||
              widget.item['id'] == 131 ||
              widget.item['id'] == 132 ||
              widget.item['id'] == 134 ||
              widget.item['id'] == 135 ||
              widget.item['id'] == 136 ||
              widget.item['id'] == 137 ||
              widget.item['id'] == 138 ||
              widget.item['id'] == 139 ||
              widget.item['id'] == 140 ||
              widget.item['id'] == 141) ...[
            _buildFeesVersmentDetails(combineProvider),
          ],

          if (widget.item['id'] != 129 &&
              widget.item['id'] != 130 &&
              widget.item['id'] != 131 &&
              widget.item['id'] != 132 &&
              widget.item['id'] != 134 &&
              widget.item['id'] != 135 &&
              widget.item['id'] != 136 &&
              widget.item['id'] != 137 &&
              widget.item['id'] != 138 &&
              widget.item['id'] != 139 &&
              widget.item['id'] != 140 &&
              widget.item['id'] != 141) ...[
            _buildFeesDetails(combineProvider),

            const SizedBox(height: 10),
          ],

          const SizedBox(height: 20),

          CustomPaymentButton(
            onPressed:
                widget.item['id'] == 129 ||
                    widget.item['id'] == 130 ||
                    widget.item['id'] == 131 ||
                    widget.item['id'] == 132 ||
                    widget.item['id'] == 134 ||
                    widget.item['id'] == 135 ||
                    widget.item['id'] == 136 ||
                    widget.item['id'] == 137 ||
                    widget.item['id'] == 138 ||
                    widget.item['id'] == 139 ||
                    widget.item['id'] == 140 ||
                    widget.item['id'] == 141
                ? _submitVersment
                : _submit,
            label: 'Recharger maintenant',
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
            label: "Frais d'operation : ",
            value: '$frais ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildFeesVersmentDetails(CombineProvider combineProvider) {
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
            value: '$frais1 ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
