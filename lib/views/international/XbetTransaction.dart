// ignore_for_file: prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures, use_build_context_synchronously
import 'dart:async';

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

class XbetTransaction extends StatefulWidget {
  final item;
  final userCountry;
  final countryId;
  final indicatif;
  final VoidCallback? onTap;

  const XbetTransaction({
    super.key,
    required this.item,
    this.userCountry,
    this.countryId,
    this.onTap,
    this.indicatif,
  });

  @override
  State<XbetTransaction> createState() => CreatedSubDistributorState();
}

class CreatedSubDistributorState extends State<XbetTransaction> {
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
  double fraiscommission = 0.0;
  bool _hasExistingCity = false;
  bool _hasExistingCountry = false;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;
  bool _isPageReady = false;
  bool _isLoadingData = false;
  double frais1 = 0.0;
  bool _isLoading = true;
  String IdTransactionOneXBet = '';
  String AccoumpteOneXBet = '';
  String city_robus = '';
  String street_robus = '';
  late List itemsPays;
  late String userCountry = 'Pays du destinataire';
  var indicatif;
  late int countryId;

  Future<void> search({isReceived = false}) async {
    setState(() {
      _isCalculating = true;
      _hasAmountError = false;
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_1xbet' : '1xbet',
        isReceived ? montantRecevoir.text : amount.text,
      );

      frais1 = double.parse('${data['data']['amount_pay']}');
      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        amount.text = '${data['data']['amount_receive']}';
      }
    } catch (e) {
      _hasAmountError = true;
      _amountErrorText = 'Erreur de connexion';
    } finally {
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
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

  Future<void> searchDrawal({isReceived = false}) async {
    setState(() {
      _isCalculating = true;
      _hasAmountError = false;
    });

    try {
      final data = await _databaseHelper.search(
        isReceived ? 'received_1xbet_drawal' : '1xbetDrawal',
        isReceived ? montantRecevoir.text : amount.text,
      );

      frais = double.parse('${data['data']['amount_pay']}');

      if (!isReceived) {
        montantRecevoir.text = '${data['data']['amount_receive']}';
      } else {
        amount.text = '${data['data']['amount_receive']}';
      }
    } catch (e) {
      _hasAmountError = true;
      _amountErrorText = 'Erreur de connexion';
    } finally {
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (amount.text.isEmpty || montantRecevoir.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez saisir un montant valide'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      Helper.nextPage(
        context,
        Lock(
          img: '${CommonVariable.imgRoute}xbet.png',
          name: widget.item['name'],
          type: widget.item['name'],
          idGame: identifiant.text,
          amountGame: amount.text,
          fullnameGame: fullname.text,
          codeGame: code.text,
          countryGame: widget.item['name'] == 'Retrait 1XBET'
              ? country.text
              : '',
          cityGame: widget.item['name'] == 'Retrait 1XBET' ? city.text : '',
          countryFactureId: countryId,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeXbetData();
    getPays();
    if (widget.userCountry != null &&
        widget.countryId != null &&
        widget.indicatif != null) {
      userCountry = widget.userCountry;
      countryId = widget.countryId;
      indicatif = widget.indicatif;
    }
  }

  Future<void> _initializeXbetData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final dashboardData = await _databaseHelper.getDashboard(context);
      final walletId = dashboardData['wallet_user']['wallet_id'];

      final searchResult = await _databaseHelper.search(
        'xbet_depot_transaction',
        walletId,
      );

      if (mounted) {
        setState(() {
          city_robus = searchResult['city_robus']?.toString() ?? '';
          street_robus = searchResult['street_robus']?.toString() ?? '';

          if (city_robus.isNotEmpty) {
            _hasExistingCity = true;
            city.text = city_robus;
          }

          if (street_robus.isNotEmpty) {
            _hasExistingCountry = true;
            country.text = street_robus;
          }

          // Initialiser userCountry si widget.userCountry est fourni
          if (widget.userCountry != null) {
            userCountry = widget.userCountry;
          }
        });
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
  void dispose() {
    _debounce?.cancel();
    identifiant.dispose();
    amount.dispose();
    montantRecevoir.dispose();
    fullname.dispose();
    code.dispose();
    country.dispose();
    city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoading) {
      return Scaffold(
        appBar: const NavBar(back: true),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.purpleColor),
              const SizedBox(height: 20),
              Text(
                'Chargement...',
                style: TextStyle(color: Colors.grey.shade600),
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
                                widget.item['name'],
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
                            '${CommonVariable.imgRoute}xbet.png',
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
          _buildCountrySelector(),

          CustomTextField(
            controller: identifiant,
            keyboardType: TextInputType.text,
            label:
                'Identifiant ${widget.item['name'] == 'Retrait 1XBET' ? '1xbet' : 'du compte'}',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          if (widget.item['name'] == 'Retrait 1XBET') ...[
            Text(
              '✅ Veuillez communiquer les informations suivantes au client afin d\'initié le retrait :',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.green.shade700,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade800,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'Ville : '),
                        TextSpan(
                          text: 'KAYA',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const TextSpan(text: ' ('),
                        TextSpan(
                          text: 'Centre-Nord',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const TextSpan(text: ')'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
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

          if (widget.item['name'] == 'Retrait 1XBET') ...[
            CustomTextField(
              controller: code,
              label: 'Code demande de retrait',
              isRequired: true,
              keyboardType: TextInputType.text,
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
            controller: amount,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            isRequired: true,
            onChanged: (value) {
              if (value.isEmpty) {
                setState(() => montantRecevoir.text = '');
                return;
              }
              if (widget.item['name'] == 'Retrait 1XBET') {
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
            label: 'Frais d\'operation :',
            value: '$frais ${combineProvider.currencie}',
            icon: Icons.credit_score_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
