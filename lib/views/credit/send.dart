import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/contact_helper.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/solde.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/decimal.dart';
import '../../widets/lock.dart';

// Nouveaux imports
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class SendOperatorPage extends StatefulWidget {
  final Map<String, dynamic> item;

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
  double frais1 = 0.0;
  bool _isCalculating = false;
  bool _hasAmountError = false;
  String _amountErrorText = '';
  Timer? _debounce;
  bool _isPageReady = false;
  bool _isLoadingData = false;

  // Nouvelle variable pour gérer le chargement des contacts
  bool _isLoadingContact = false;

  @override
  void initState() {
    super.initState();
    _initializePageData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    phone.dispose();
    montant.dispose();
    montantRecevoir.dispose();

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

      if (widget.item['default_phone'] != null) {
        phone.text = widget.item['default_phone'].toString();
      }
    } catch (e) {
      debugPrint('Erreur d\'initialisation: $e');
    } finally {
      if (mounted) {
        await Future.delayed(const Duration(milliseconds: 300));
        setState(() {
          _isLoadingData = false;
          _isPageReady = true;
        });
      }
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
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      },
      onLoading: (loading) {
        setState(() => _isLoadingContact = loading);
      },
    );
  }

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
        isReceived ? 'received_credit' : 'credit',
        isReceived ? montantRecevoir.text : montant.text,
      );

      if (data['success'] == true && data['data'] != null) {
        frais = double.parse('${data['data']['amount_pay']}');
        frais1 = double.parse('${data['data']['amount_send']}');

        if (!isReceived) {
          montantRecevoir.text = '${data['data']['amount_receive']}';
        } else {
          montant.text = '${data['data']['amount_receive']}';
        }

        _hasAmountError = false;
      } else {
        frais1 = 0.0;
        montantRecevoir.text = '';
        _hasAmountError = true;
        _amountErrorText = 'Erreur de connexion';
        setState(() {});
      }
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
    if (!_formKey.currentState!.validate()) return;

    if (montant.text.isEmpty || montantRecevoir.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir un montant valide'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_hasAmountError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_amountErrorText), backgroundColor: Colors.red),
      );
      return;
    }

    Helper.nextPage(
      context,
      Lock(
        img: widget.item['image'] ?? '',
        name: widget.item['name'],
        type: 'Credit',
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

  @override
  Widget build(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                'Préparation de la recharge ${widget.item['name']}',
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
              _buildHeader(colorScheme),
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(24),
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
                child: _buildForm(combineProvider),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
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
                      'Recharge mobile',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _buildOperatorLogo(colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildOperatorLogo(ColorScheme colorScheme) {
    final imageUrl = widget.item['image'] ?? '';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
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
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                      color: AppColors.purpleColor,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.phone_android_rounded,
                    color: colorScheme.primary,
                    size: 28,
                  );
                },
              )
            : Icon(
                Icons.phone_android_rounded,
                color: colorScheme.primary,
                size: 28,
              ),
      ),
    );
  }

  Widget _buildForm(CombineProvider combineProvider) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),

          // Numéro de téléphone AVEC BOUTON CONTACTS
          _buildPhoneFieldWithContact(combineProvider),

          const SizedBox(height: 20),

          // Montant à envoyer
          _buildAmountField(),

          const SizedBox(height: 20),

          // Montant à recevoir
          _buildAmountToReceiveField(),

          if (_hasAmountError)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                _amountErrorText,
                style: TextStyle(color: Colors.red.shade700, fontSize: 12),
              ),
            ),

          const SizedBox(height: 20),

          // Détails des frais
          _buildFeesDetails(combineProvider),

          const SizedBox(height: 24),

          // Bouton de recharge
          CustomPaymentButton(
            onPressed: (_isCalculating || _hasAmountError || !_isPageReady)
                ? null
                : _submit,
            label: 'Recharger maintenant',
            icon: Icons.bolt_rounded,
            isLoading: _isCalculating,
          ),
        ],
      ),
    );
  }

  // ✅ NOUVEAU WIDGET : Champ téléphone avec bouton contacts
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
              label: 'Numéro de téléphone',
              // prefix: '${combineProvider.user['indicative']} ',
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

  Widget _buildAmountField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: CustomTextField(
        controller: montant,
        label: 'Montant à envoyer',
        keyboardType: Decimal().keyboardType,
        inputFormatters: Decimal().inputFormatters,
        onChanged: (value) {
          _debounce?.cancel();

          if (value.isEmpty) {
            setState(() {
              montantRecevoir.text = '';
              frais = 0.0;
              frais1 = 0.0;
              _isCalculating = false;
              _hasAmountError = false;
            });
            return;
          }

          _debounce = Timer(const Duration(milliseconds: 500), () {
            if (!mounted) return;
            search();
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Veuillez entrer un montant';
          }
          if (_hasAmountError) {
            return _amountErrorText;
          }
          return null;
        },
      ),
    );
  }

  Widget _buildAmountToReceiveField() {
    return Stack(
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
            label: "Frais d'opération : ",
            value: '$frais ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
