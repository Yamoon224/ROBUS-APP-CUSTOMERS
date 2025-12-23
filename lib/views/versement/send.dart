// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, curly_braces_in_flow_control_structures
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/debug.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/decimal.dart';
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
  TextEditingController firstname = TextEditingController();
  TextEditingController bank_code = TextEditingController();
  TextEditingController guichet_code = TextEditingController();
  TextEditingController num_authers = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController compte = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController numero = TextEditingController();
  late List itemsPays;
  late String userCountry;
  late int countryId;
  String indicatif = '+225';
  double frais = 0.0;

  Future<void> search({isReceived = false}) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_versement' : 'versement',
        isReceived ? montantRecevoir.text : montantEnvoyer.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montantEnvoyer.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      montantEnvoyer.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> searchVersment({isReceived = false}) async {
    if (montantEnvoyer.text.isNotEmpty || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_versment' : 'versment',
        isReceived ? montantRecevoir.text : montantEnvoyer.text,
        providerId: widget.item['id'],
      );
      frais = double.parse('${data['data']['amount_pay']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        montantEnvoyer.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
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
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Versement',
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
          countryVirementId: null,
        ),
      );
    }
  }

  Future<void> _submitVersment() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'VersementTwo',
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
          countryVirementId: null,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    getPays();
    userCountry = 'Pays du destinataire';
    compte = TextEditingController();
    firstname = TextEditingController();
    lastname = TextEditingController();
    numero = TextEditingController();
    montantEnvoyer = TextEditingController();
    montantRecevoir = TextEditingController();
  }

  @override
  void dispose() {
    compte.dispose();
    firstname.dispose();
    lastname.dispose();
    numero.dispose();
    montantEnvoyer.dispose();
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
                const SizedBox(height: 20),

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
                                Icons.phone_android_rounded,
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
                                  'Versement bancaire',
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
                    child: _buildVersementForm(combineProvider),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Formulaire pour les versements
  Widget _buildVersementForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: compte,
            label: 'N° du compte',
            keyboardType: TextInputType.text,
            isRequired: true,

            // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              } else if (value.length != 12) {
                return '12 caractères obligatoire';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),

          if (widget.item['id'] == 108 ||
              widget.item['id'] == 109 ||
              widget.item['id'] == 110 ||
              widget.item['id'] == 111 ||
              widget.item['id'] == 112 ||
              widget.item['id'] == 113 ||
              widget.item['id'] == 114 ||
              widget.item['id'] == 115 ||
              widget.item['id'] == 116 ||
              widget.item['id'] == 117 ||
              widget.item['id'] == 118 ||
              widget.item['id'] == 119 ||
              widget.item['id'] == 120) ...[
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

          if (widget.item['id'] != 108 &&
              widget.item['id'] != 109 &&
              widget.item['id'] != 110 &&
              widget.item['id'] != 111 &&
              widget.item['id'] != 112 &&
              widget.item['id'] != 113 &&
              widget.item['id'] != 114 &&
              widget.item['id'] != 115 &&
              widget.item['id'] != 116 &&
              widget.item['id'] != 117 &&
              widget.item['id'] != 118 &&
              widget.item['id'] != 119 &&
              widget.item['id'] != 120) ...[
            CustomTextField(
              controller: firstname,
              label: 'Nom',
              keyboardType: TextInputType.text,
              // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
              isRequired: true,
              keyboardType: TextInputType.text,
              // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
              isRequired: true,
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
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            isRequired: true,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() => montantRecevoir.text = '');
                return;
              }

              if (widget.item['id'] == 108 ||
                  widget.item['id'] == 109 ||
                  widget.item['id'] == 110 ||
                  widget.item['id'] == 111 ||
                  widget.item['id'] == 112 ||
                  widget.item['id'] == 113 ||
                  widget.item['id'] == 114 ||
                  widget.item['id'] == 115 ||
                  widget.item['id'] == 116 ||
                  widget.item['id'] == 117 ||
                  widget.item['id'] == 118 ||
                  widget.item['id'] == 119 ||
                  widget.item['id'] == 120) {
                searchVersment();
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

          CustomTextField(
            controller: montantRecevoir,
            label: 'Montant à recevoir',
            readOnly: true,
            keyboardType: Decimal().keyboardType,
            onChanged: (value) => value.isEmpty
                ? setState(() {
                    montantRecevoir.text = '';
                    frais = 0.0;
                  })
                : search(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          if (widget.item['id'] != 108 &&
              widget.item['id'] != 109 &&
              widget.item['id'] != 110 &&
              widget.item['id'] != 111 &&
              widget.item['id'] != 112 &&
              widget.item['id'] != 113 &&
              widget.item['id'] != 114 &&
              widget.item['id'] != 115 &&
              widget.item['id'] != 116 &&
              widget.item['id'] != 117 &&
              widget.item['id'] != 118 &&
              widget.item['id'] != 119 &&
              widget.item['id'] != 120) ...[
            _buildFeesDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          if (widget.item['id'] == 108 ||
              widget.item['id'] == 109 ||
              widget.item['id'] == 110 ||
              widget.item['id'] == 111 ||
              widget.item['id'] == 112 ||
              widget.item['id'] == 113 ||
              widget.item['id'] == 114 ||
              widget.item['id'] == 115 ||
              widget.item['id'] == 116 ||
              widget.item['id'] == 117 ||
              widget.item['id'] == 118 ||
              widget.item['id'] == 119 ||
              widget.item['id'] == 120) ...[
            _buildFeesVersmentDetails(combineProvider),
            const SizedBox(height: 32),
          ],

          CustomPaymentButton(
            onPressed:
                widget.item['id'] == 108 ||
                    widget.item['id'] == 109 ||
                    widget.item['id'] == 110 ||
                    widget.item['id'] == 111 ||
                    widget.item['id'] == 112 ||
                    widget.item['id'] == 113 ||
                    widget.item['id'] == 114 ||
                    widget.item['id'] == 115 ||
                    widget.item['id'] == 116 ||
                    widget.item['id'] == 117 ||
                    widget.item['id'] == 118 ||
                    widget.item['id'] == 119 ||
                    widget.item['id'] == 120
                ? _submitVersment
                : _submit,
            label: 'Recharger maintenant',
            icon: Icons.payment,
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
