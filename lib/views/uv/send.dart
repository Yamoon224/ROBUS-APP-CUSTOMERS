// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/solde.dart';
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
  TextEditingController phone = TextEditingController();
  TextEditingController montant = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  double frais = 0.0;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;

  Future<void> search({isReceived = false}) async {
    _debounce?.cancel();
    _isCalculating = false;

    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _isCalculating = true);
      }
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_wave' : 'wave',
        isReceived ? montantRecevoir.text : montant.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');

      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        montant.text = '${data['data']['amount_receive']}';
      }

      _hasAmountError = false;
    } catch (e) {
      _hasAmountError = true;
      _amountErrorText = 'Erreur de connexion';
    } finally {
      _debounce?.cancel();
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (montant.text.isEmpty || montantRecevoir.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez saisir un montant valide'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (_hasAmountError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_amountErrorText),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      Helper.nextPage(
        context,
        Lock(
          img: widget.item['image'] ?? '',
          name: widget.item['name'],
          type: 'Wave',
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
          addressCommander: null,
          rectoCommander: null,
          versoCommander: null,
          providerCommander: null,
          phoneCredit: phone.text,
          montantCredit: montant.text,
          providerCreditId: widget.item['id'],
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

    return Scaffold(
      appBar: const NavBar(back: true),
      body: SingleChildScrollView(
        child: SizedBox(
          width: size.width,
          height: size.height / 1.2,
          child: Column(
            children: [
              const Solde(),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 40, 10, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          '${CommonVariable.imgRoute}phone-call.png',
                          width: 30,
                          height: 30,
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Crédit téléphonique',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Roboto-Bold',
                            ),
                          ),
                        ),
                      ],
                    ),
                    Image.network(
                      '${widget.item['image']}',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              ),
              Card(
                elevation: 0,
                color: Colors.grey.shade200,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Container(
                  width: size.width,
                  height: size.height / 2.6,
                  padding: const EdgeInsets.fromLTRB(5, 20, 5, 5),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: phone,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Numéro de téléphone',
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(15),
                              ),
                            ),
                            fillColor: Colors.grey.shade200,
                            filled: true,
                            // focusedBorder: const OutlineInputBorder(),
                            // enabledBorder: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 5,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Le champs ne peut pas être vide!';
                            }
                            return null;
                          },
                          style: const TextStyle(color: Colors.black),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          child: TextFormField(
                            controller: montant,
                            keyboardType: Decimal().keyboardType,
                            inputFormatters: Decimal().inputFormatters,
                            decoration: InputDecoration(
                              labelText:
                                  'Montant (${combineProvider.currencie})',
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(15),
                                ),
                              ),
                              fillColor: Colors.grey.shade200,
                              filled: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                            ),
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
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                        TextFormField(
                          controller: montantRecevoir,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Montant à recevoir',
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(15),
                              ),
                            ),
                            fillColor: Colors.grey.shade200,
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 5,
                            ),
                          ),
                          onChanged: (value) => value.isEmpty
                              ? setState(() {
                                  montant.text = '';
                                  frais = 0.0;
                                })
                              : search(isReceived: true),
                          validator: (value) {
                            if (value!.isEmpty) return 'Champs obligatoire !';
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: Text(
                            "* Frais: $frais ${combineProvider.currencie}",
                            style: const TextStyle(fontFamily: 'Roboto-Bold'),
                          ),
                        ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2.0,
                            ),
                            child: ElevatedButton(
                              onPressed: () => _submit(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CommonVariable.color,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 15,
                                  horizontal: 5,
                                ),
                                child: Text(
                                  'Recharger',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
