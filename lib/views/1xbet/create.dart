// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/decimal.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/solde.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../helpers/navigate.dart';
import '../../providers/combine.dart';
import '../../widets/lock.dart';

class Create1xbet extends StatefulWidget {
  final title;

  const Create1xbet({super.key, required this.title});

  @override
  State<Create1xbet> createState() => CreatedSubDistributorState();
}

class CreatedSubDistributorState extends State<Create1xbet> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  TextEditingController identifiant = TextEditingController();
  TextEditingController amount = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  TextEditingController fullname = TextEditingController();
  TextEditingController code = TextEditingController();
  TextEditingController country = TextEditingController();
  TextEditingController city = TextEditingController();
  double frais = 0.0;
  String IdTransactionOneXBet = '';
  String AccoumpteOneXBet = '';
  bool _isLoading = true;

  Future<void> search({isReceived = false}) async {
    if (amount.text != '' || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_1xbet' : '1xbet',
        isReceived ? montantRecevoir.text : amount.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        amount.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      amount.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> searchDrawal({isReceived = false}) async {
    if (amount.text != '' || montantRecevoir.text.isNotEmpty) {
      final data = await _databaseHelper.search(
        isReceived ? 'received_1xbet_drawal' : '1xbetDrawal',
        isReceived ? montantRecevoir.text : amount.text,
      );
      frais = double.parse('${data['data']['amount_pay']}');
      if (!isReceived)
        montantRecevoir.text = '${data['data']['amount_receive']}';
      else
        amount.text = '${data['data']['amount_receive']}';
      setState(() {});
    } else {
      frais = 0.0;
      amount.text = '';
      montantRecevoir.text = '';
      setState(() {});
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      Helper.nextPage(
        context,
        Lock(
          img: '${CommonVariable.imgRoute}xbet.png',
          name: widget.title,
          type: widget.title,
          idGame: identifiant.text,
          amountGame: amount.text,
          fullnameGame: fullname.text,
          codeGame: code.text,
          countryGame: widget.title == 'Retrait 1XBET' ? country.text : '',
          cityGame: widget.title == 'Retrait 1XBET' ? city.text : '',
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
  }

  Future<void> _loadMenuItems() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 1️⃣ Récupération du dashboard
      final dashboardData = await _databaseHelper.getDashboard(context);
      final walletId = dashboardData['wallet_user']['wallet_id'];

      // 2️⃣ Recherche des transactions
      final searchResult = await _databaseHelper.search(
        'xbet_depot_transaction',
        walletId,
      );

      AccoumpteOneXBet = searchResult['num_acompte']?.toString() ?? '';

      // ✅ PRÉ-REMPLISSAGE AUTOMATIQUE
      if (AccoumpteOneXBet.isNotEmpty) {
        identifiant.text = AccoumpteOneXBet;
      }
    } catch (e, stack) {
      debugPrintStack(stackTrace: stack);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final imageSend = '${CommonVariable.imgRoute}xbet.png';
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
                                'Opérateur',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.title,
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
                          child: Image.asset(
                            imageSend,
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
                  child: _buildXbetForm(combineProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildXbetForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: identifiant,
            keyboardType: TextInputType.text,
            readOnly: AccoumpteOneXBet.isNotEmpty, // 🔒 verrouillé si existant
            label: widget.title == 'Retrait 1XBET'
                ? 'ID du compte 1XBET'
                : 'Identifiant du compte',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          if (widget.title != 'Retrait 1XBET') ...[
            CustomTextField(
              controller: fullname,
              label: 'Nom Complet',
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le champs ne peut pas être vide!';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
          ],

          if (widget.title == 'Retrait 1XBET') ...[
            CustomTextField(
              controller: city,
              label: 'Ville',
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
              controller: country,
              label: 'Rue',
              isRequired: true,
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
              controller: code,
              label: 'Code demande de retrait',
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
          ],

          CustomTextField(
            controller: amount,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            isRequired: true,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() => montantRecevoir.text = '');
                return;
              }
              if (widget.title == 'Retrait 1XBET') {
                searchDrawal();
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
          const SizedBox(height: 10),
          _buildFeesDetails(combineProvider),
          const SizedBox(height: 24),

          CustomPaymentButton(
            onPressed: _submit,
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
}
