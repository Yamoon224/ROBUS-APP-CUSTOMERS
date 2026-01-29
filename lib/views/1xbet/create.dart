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
// ... imports restent les mêmes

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
  double frais1 = 0.0;
  String IdTransactionOneXBet = '';
  String AccoumpteOneXBet = '';
  String city_robus = '';
  String street_robus = '';
  bool _isLoading = true;
  bool _hasExistingAccount = false;
  bool _hasExistingCity = false;
  bool _hasExistingCountry = false;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;
  bool _isPageReady = false;
  bool _isLoadingData = false;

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
      // Vérifier que le compte est valide avant de continuer
      if (_hasExistingAccount && identifiant.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veuillez attendre le chargement du compte 1xBet'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (amount.text.isEmpty || montantRecevoir.text.isEmpty) {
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
    _initializePageData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _initializePageData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingData = true;
      _isPageReady = false;
    });

    try {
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

  Future<void> _loadMenuItems() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasExistingAccount = false;
      _hasExistingCity = false;
      _hasExistingCountry = false;
    });
    try {
      final dashboardData = await _databaseHelper.getDashboard(context);
      final walletId = dashboardData['wallet_user']['wallet_id'];

      // 2️⃣ Recherche des transactions
      final searchResult = await _databaseHelper.search(
        'xbet_depot_transaction',
        walletId,
      );

      AccoumpteOneXBet = searchResult['num_acompte']?.toString() ?? '';
      city_robus = searchResult['city_robus']?.toString() ?? '';
      street_robus = searchResult['street_robus']?.toString() ?? '';

      if (AccoumpteOneXBet.isNotEmpty) {
        _hasExistingAccount = true;
        identifiant.text = AccoumpteOneXBet;
      }

      if (city_robus.isNotEmpty) {
        _hasExistingCity = true;
        city.text = city_robus;
      }

      if (street_robus.isNotEmpty) {
        _hasExistingCountry = true;
        country.text = street_robus;
      }
      // ✅ PRÉ-REMPLISSAGE AUTOMATIQUE
      if (AccoumpteOneXBet.isNotEmpty ||
          city_robus.isNotEmpty ||
          street_robus.isNotEmpty) {
        _hasExistingAccount = true;
        _hasExistingCity = true;
        _hasExistingCountry = true;
        identifiant.text = AccoumpteOneXBet;
        city.text = city_robus;
        country.text = street_robus;

        // Afficher un message informatif
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Compte 1xBet trouvé: $AccoumpteOneXBet'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        });
      } else {
        _hasExistingAccount = false;
        _hasExistingCity = true;
        _hasExistingCountry = true;
        // Pour les retraits, on peut laisser l'utilisateur entrer son ID
        if (widget.title == 'Retrait 1XBET') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Aucun compte 1xBet trouvé. Veuillez saisir votre ID manuellement.',
                ),
                backgroundColor: Colors.blue,
                duration: Duration(seconds: 3),
              ),
            );
          });
        }
      }
    } catch (e, stack) {
      debugPrintStack(stackTrace: stack);
      // En cas d'erreur, permettre la saisie manuelle
      _hasExistingAccount = false;
      _hasExistingAccount = false;
      _hasExistingCity = false;
      _hasExistingCountry = false;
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
                'Préparation de la recharge Xbet}',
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

              // Afficher un indicateur de chargement
              if (_isLoading)
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppColors.purpleColor),
                      const SizedBox(height: 16),
                      Text(
                        'Recherche de votre compte 1xBet...',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                )
              else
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
          // Indicateur visuel pour le compte existant
          if (_hasExistingAccount)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Compte 1xBet détecté et pré-rempli',
                      style: TextStyle(
                        color: Colors.green.shade800,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 8),

          Text(
            '✅ Veuillez utiliser les informations suivantes :',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.green.shade700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          // Ligne Ville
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
          const SizedBox(height: 8),

          if (widget.title == 'Retrait 1XBET') ...[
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
                        const TextSpan(text: 'Rue : '),
                        TextSpan(
                          text: 'Bar Namende 2',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 20),

          ],

          // Ligne Rue

          CustomTextField(
            controller: identifiant,
            keyboardType: TextInputType.text,
            readOnly: _hasExistingAccount,
            label: widget.title == 'Retrait 1XBET'
                ? 'ID du compte 1XBET'
                : 'Identifiant du compte',
            hintText: _hasExistingAccount
                ? 'Compte chargé automatiquement'
                : 'Entrez votre identifiant 1xBet',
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
            // CustomTextField(
            //   controller: city,
            //   label: 'Ville',
            //   keyboardType: TextInputType.text,
            //   readOnly: _hasExistingCity,

            //   validator: (value) {
            //     if (value == null || value.isEmpty) {
            //       return 'Le champs ne peut pas être vide!';
            //     }
            //     return null;
            //   },
            // ),
            // const SizedBox(height: 10),
            // CustomTextField(
            //   controller: country,
            //   label: 'Rue',
            //   keyboardType: TextInputType.text,
            //   readOnly: _hasExistingCountry,

            //   validator: (value) {
            //     if (value == null || value.isEmpty) {
            //       return 'Le champs ne peut pas être vide!';
            //     }
            //     return null;
            //   },
            // ),
            const SizedBox(height: 10),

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
            const SizedBox(height: 10),
          ],

          CustomTextField(
            controller: amount,
            label: 'Montant à envoyer ${combineProvider.currencie}',
            keyboardType: Decimal().keyboardType,
            isRequired: true,
            onChanged: (value) {
              _debounce?.cancel();

              if (value.isEmpty) {
                setState(() {
                  montantRecevoir.text = '';
                  frais = 0.0;
                  _isCalculating = false;
                  _hasAmountError = false;
                });
                return;
              }

              _debounce = Timer(const Duration(milliseconds: 500), () {
                if (!mounted) return;

                if (widget.title == 'Retrait 1XBET') {
                  searchDrawal();
                } else {
                  search();
                }
              });
            },

            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le champs ne peut pas être vide!';
              }
              if (_hasAmountError) {
                return _amountErrorText;
              }
              return null;
            },
          ),
          const SizedBox(height: 10),

          Stack(
            children: [
              CustomTextField(
                controller: montantRecevoir,
                label: 'Montant à recevoir',
                readOnly: true,
                keyboardType: Decimal().keyboardType,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez d\'abord saisir un montant';
                  }
                  if (_hasAmountError) {
                    return _amountErrorText;
                  }
                  return null;
                },
              ),
              if (_isCalculating)
                Positioned(
                  right: 16,
                  top: 16,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.purpleColor,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          _buildFeesDetails(combineProvider),

          const SizedBox(height: 24),

          // Désactiver le bouton pendant le chargement
          CustomPaymentButton(
            onPressed: (_isLoading || _isCalculating || _hasAmountError)
                ? null
                : _submit,
            label: 'Recharger maintenant',
            icon: Icons.payment,
            isLoading: _isCalculating,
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
            value: widget.title == 'Retrait 1XBET'
                ? '$frais ${combineProvider.currencie}'
                : '$frais1 ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
