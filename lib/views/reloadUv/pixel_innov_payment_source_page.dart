// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/payment_link_helper.dart';
import 'package:robus/helpers/pixel_confirm_helper.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/home.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';

/// Page de sélection de la source de paiement puis formulaire de transaction
/// pour Dépôt zone et International zone (Pixel Innov).
///
/// Écran 1 : choisir entre « UV Robus » ou Mobile Money
/// Écran 2 : formulaire adapté selon le choix
class PixelInnovPaymentSourcePage extends StatefulWidget {
  final Map<String, dynamic> service;

  const PixelInnovPaymentSourcePage({super.key, required this.service});

  @override
  State<PixelInnovPaymentSourcePage> createState() =>
      _PixelInnovPaymentSourcePageState();
}

class _PixelInnovPaymentSourcePageState
    extends State<PixelInnovPaymentSourcePage> {
  // ─── étape courante ───────────────────────────────────────────────────────
  // 0 = sélection source, 1 = formulaire
  int _step = 0;

  // source choisie : 'wallet' | 'mobile'
  String? _paymentSource;

  // ─── contrôleurs formulaire ───────────────────────────────────────────────
  final DatabaseHelper _db = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _destCtrl = TextEditingController();
  final TextEditingController _otpCtrl = TextEditingController();
  final TextEditingController _debitCtrl = TextEditingController();

  bool _isLoading = false;
  bool _isCalculating = false;
  Map<String, dynamic>? _calcResult;

  // Opérateur du numéro à débiter (même principe que « International zone »).
  List<Map<String, dynamic>> _debitOperators = [];
  Map<String, dynamic>? _debitOperator;
  bool _debitOperatorChosenByUser = false;
  String? _debitCountryIso2;
  Timer? _debounce;

  int get _serviceId => widget.service['service_id'] as int;

  String _operatorLabel(Map<String, dynamic>? op) =>
      op?['provider']?.toString() ??
      op?['operator']?.toString() ??
      op?['name']?.toString() ??
      '';

  int? _operatorServiceId(Map<String, dynamic>? op) {
    final id = op?['service_id'] ?? op?['pixel_gateway_service_id'];
    if (id is int) return id;
    return int.tryParse(id?.toString() ?? '');
  }

  /// Côte d'Ivoire : opérateur déduit du préfixe du numéro, comme sur le serveur.
  String? get _debitOperatorFromPrefix {
    final iso2 = (_debitCountryIso2 ?? widget.service['country_iso2'])
        ?.toString()
        .toUpperCase();
    if (iso2 != 'CI') return null;
    var number = _debitCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (number.length == 13 && number.startsWith('225')) {
      number = number.substring(3);
    }
    if (number.length != 10) return null;
    switch (number.substring(0, 2)) {
      case '01':
      case '02':
      case '03':
        return 'Moov';
      case '04':
      case '05':
      case '06':
        return 'Mtn';
      case '07':
      case '08':
      case '09':
        return 'Orange';
    }
    return null;
  }

  /// Opérateur du numéro à débiter : celui choisi, sinon celui déduit du préfixe.
  String? get _debitOperatorName {
    if (_paymentSource != 'mobile') return null;
    if (_debitOperator != null) return _operatorLabel(_debitOperator);
    return _debitOperatorFromPrefix;
  }

  /// Fournisseur, pays et type d'opération qui décident de la confirmation demandée au payeur.
  String? get _confirmProvider =>
      _debitOperatorName ?? widget.service['provider']?.toString();

  String? get _confirmCountryIso2 => _debitOperatorName != null
      ? (_debitCountryIso2 ?? widget.service['country_iso2']?.toString())
      : widget.service['country_iso2']?.toString();

  String? get _confirmOperationType => _debitOperatorName != null
      ? 'Cash Out'
      : widget.service['operation_type']?.toString();

  /// Wave n'utilise pas de code OTP.
  bool get _isWaveDebit =>
      (_debitOperatorName ?? '').toLowerCase().startsWith('wave');

  /// Tant que l'opérateur à débiter n'est pas déterminé (alors que la liste est
  /// proposée), aucune consigne OTP n'est affichée.
  PixelConfirmInfo? get _confirmInfo {
    if (_isWaveDebit) return null;
    if (_debitOperators.isNotEmpty && _debitOperatorName == null) return null;
    return PixelConfirmHelper.getInfo(
      _confirmProvider,
      _confirmCountryIso2,
      operationType: _confirmOperationType,
    );
  }

  bool get _requiresOtp =>
      _paymentSource == 'mobile' && (_confirmInfo?.requiresAppOtp ?? false);

  @override
  void initState() {
    super.initState();
    _refreshRobusBalance();
    _loadDebitOperators();
  }

  /// Opérateurs Cash Out du pays de l'utilisateur : même source que « International zone ».
  Future<void> _loadDebitOperators() async {
    try {
      final data =
          await _db.getMobileZoneTransferServices(operationType: 'Cash Out');
      if (!mounted) return;

      final countries = List<dynamic>.from(data['countries'] ?? []);
      final user = context.read<CombineProvider>().user;
      final userIso2 = user?['country_iso2']?.toString().toUpperCase();

      Map<String, dynamic>? matched;
      for (final c in countries) {
        if (userIso2 != null &&
            c['country_iso2']?.toString().toUpperCase() == userIso2) {
          matched = Map<String, dynamic>.from(c);
          break;
        }
      }
      matched ??= countries.isNotEmpty
          ? Map<String, dynamic>.from(countries.first)
          : null;
      if (matched == null) return;

      final raw = matched['providers'] ??
          matched['operators'] ??
          matched['operateurs'];
      final operators = raw is List
          ? raw
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .where((op) {
              final type = op['operation_type'] ?? op['pixel_operation_type'];
              return type == null || type.toString().toLowerCase() == 'cash out';
            }).toList()
          : <Map<String, dynamic>>[];

      setState(() {
        _debitOperators = operators;
        _debitCountryIso2 = matched!['country_iso2']?.toString();
        if (operators.length == 1) _debitOperator = operators.first;
      });
    } catch (_) {
      // Sans la liste, l'opérateur reste déduit du préfixe (Côte d'Ivoire).
    }
  }

  /// Sélectionne automatiquement l'opérateur correspondant au préfixe, tant que
  /// le client n'a pas choisi lui-même.
  void _autoSelectDebitOperator() {
    if (_debitOperatorChosenByUser || _debitOperators.isEmpty) return;
    final name = _debitOperatorFromPrefix?.toLowerCase();
    if (name == null) return;
    for (final op in _debitOperators) {
      if (_operatorLabel(op).toLowerCase().startsWith(name)) {
        _debitOperator = op;
        return;
      }
    }
  }

  /// Le solde arrive formaté par l'API (« 1 421,32 ») : espaces (y compris insécables)
  /// comme séparateurs de milliers et virgule décimale.
  double _parseAmount(dynamic value) {
    final cleaned = value
        .toString()
        .replaceAll(RegExp(r'[\s  ]'), '')
        .replaceAll(',', '.');
    return double.tryParse(cleaned) ?? 0.0;
  }

  /// Le solde de cette carte doit toujours être celui du wallet Robus connecté,
  /// même si l'accueil n'a pas encore rafraîchi son état partagé.
  Future<void> _refreshRobusBalance() async {
    final dashboard = await _db.getDashboard(context);
    if (!mounted || dashboard is! Map) return;

    final wallet = dashboard['wallet_user'];
    if (wallet is! Map || wallet['amount'] == null) return;

    final combine = context.read<CombineProvider>();
    combine.changeSolde(wallet['amount'].toString());

    final user = wallet['user'];
    if (user is Map && user['currencie'] != null) {
      combine.changeCurrencie(user['currencie'].toString());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _amountCtrl.dispose();
    _destCtrl.dispose();
    _otpCtrl.dispose();
    _debitCtrl.dispose();
    super.dispose();
  }

  // ─── calcul des frais ─────────────────────────────────────────────────────
  void _onAmountChanged(String value) {
    _debounce?.cancel();
    final amount = double.tryParse(value) ?? 0;
    if (amount <= 0) {
      setState(() => _calcResult = null);
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: 600),
      () => _calculate(amount),
    );
  }

  Future<void> _calculate(double amount) async {
    setState(() {
      _isCalculating = true;
      _calcResult = null;
    });
    final result = await _db.calculatePixelInnovAmount(
      pixelServiceId: _serviceId,
      amount: amount,
      currency: widget.service['currency']?.toString(),
      debitNumber: _paymentSource == 'mobile' ? _debitCtrl.text.trim() : null,
      debitServiceId:
          _paymentSource == 'mobile' ? _operatorServiceId(_debitOperator) : null,
    );
    if (mounted) {
      setState(() {
        _isCalculating = false;
        if (result['status'] == true) _calcResult = result;
      });
    }
  }

  // ─── soumission ───────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_paymentSource == 'mobile' &&
        _debitOperators.isNotEmpty &&
        _debitOperator == null) {
      Toast().errorToast(
          context, 'Sélectionnez l\'opérateur du numéro à débiter');
      return;
    }

    final amount = double.parse(_amountCtrl.text);
    final destination = _destCtrl.text.trim();
    final debitNumber = _debitCtrl.text.trim();
    final provider = widget.service['display_name'] ??
        widget.service['provider'] ??
        'Pixel Innov';

    if (_calcResult == null || _paymentSource == 'mobile') {
      await _calculate(amount);
      if (_calcResult == null) {
        Toast().errorToast(context, 'Impossible de calculer les frais');
        return;
      }
    }

    final confirmed = await _showConfirmationDialog(amount, destination, provider, debitNumber: debitNumber);
    if (!confirmed) return;

    setState(() => _isLoading = true);
    try {
      Map<String, dynamic> result;

      if (_paymentSource == 'wallet') {
        // Débit direct du wallet Robus — pas d'OTP nécessaire
        result = await _db.initiatePixelInnovWalletPayment(
          pixelServiceId: _serviceId,
          amount: amount,
          destination: destination,
        );
      } else {
        // Paiement via Mobile Money
        result = await _db.initiatePixelInnovPayment(
          pixelServiceId: _serviceId,
          amount: amount,
          destination: destination,
          debitNumber: debitNumber.isNotEmpty ? debitNumber : null,
          debitServiceId: _operatorServiceId(_debitOperator),
          omOtp: _requiresOtp ? _otpCtrl.text.trim() : null,
          currency: widget.service['currency']?.toString(),
        );
      }

      if (result['status'] == true) {
        final msg = result['message']?.toString().trim() ?? '';
        await _showResultDialog(
          message: msg.isNotEmpty ? msg : 'Transaction initiée avec succès',
          transactionId: result['transaction_id']?.toString(),
          smsLink: result['sms_link']?.toString(),
          fees: (result['fees'] as num?)?.toDouble(),
          amountReceived: (result['amount_received'] as num?)?.toDouble(),
          totalDebited: (result['total_debited'] as num?)?.toDouble(),
          provider: provider,
          recipientCurrency: result['recipient_currency'] as String? ??
              _calcResult?['recipient_currency'] as String?,
        );
      } else {
        final errMsg = (result['message']?.toString().trim() ?? '').isNotEmpty
            ? result['message'].toString()
            : (result['errors']?.toString().trim() ?? '').isNotEmpty
                ? result['errors'].toString()
                : "Erreur lors de l'initialisation";
        Toast().errorToast(context, errMsg);
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── UI — sélection source ────────────────────────────────────────────────
  Widget _buildSourceSelection(
      ColorScheme colorScheme, CombineProvider combine) {
    final walletSolde = _parseAmount(combine.solde);
    final currencie = combine.currencie;
    final amountMin = widget.service['amount_min'];
    final amountMax = widget.service['amount_max'];
    final provider = widget.service['display_name'] ??
        widget.service['provider'] ??
        'Pixel Innov';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choisir la source de paiement',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pour votre opération $provider',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Option 1 : Wallet Robus (en premier) ─────────────────────────
        _PaymentSourceCard(
          isSelected: _paymentSource == 'wallet',
          onTap: () => setState(() => _paymentSource = 'wallet'),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.purpleColor,
                  AppColors.purpleColor.withValues(alpha: 0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          title: 'UV Robus',
          subtitle: 'Débit instantané depuis votre solde Robus',
          // Card d'indicateur de solde
          extra: Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: walletSolde > 0
                  ? Colors.green.shade50
                  : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: walletSolde > 0
                    ? Colors.green.shade200
                    : Colors.orange.shade200,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.wallet,
                  size: 16,
                  color: walletSolde > 0
                      ? Colors.green.shade600
                      : Colors.orange.shade600,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Solde ROBUS',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      Text(
                        '${walletSolde.toStringAsFixed(0)} $currencie',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: walletSolde > 0
                              ? Colors.green.shade700
                              : Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (amountMin != null || amountMax != null)
                  Text(
                    amountMax != null
                        ? 'Max : ${(amountMax as num).toStringAsFixed(0)} $currencie'
                        : '',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
              ],
            ),
          ),
          colorScheme: colorScheme,
        ),

        const SizedBox(height: 14),

        // ── Option 2 : Mobile Money ────────────────────────────────────────
        _PaymentSourceCard(
          isSelected: _paymentSource == 'mobile',
          onTap: () => setState(() => _paymentSource = 'mobile'),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Icon(
              Icons.phone_android_rounded,
              color: Colors.blue.shade600,
              size: 22,
            ),
          ),
          title: 'Mobile Money',
          subtitle: 'Orange, MTN, Wave, Moov…',
          colorScheme: colorScheme,
        ),

        const SizedBox(height: 28),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _paymentSource == null
                ? null
                : () => setState(() => _step = 1),
            icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            label: const Text(
              'Continuer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              disabledBackgroundColor:
                  colorScheme.primary.withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── UI — formulaire ──────────────────────────────────────────────────────
  Widget _buildForm(ColorScheme colorScheme, CombineProvider combine) {
    final currencie = combine.currencie;
    final amountMin = widget.service['amount_min'];
    final amountMax = widget.service['amount_max'];
    final isWallet = _paymentSource == 'wallet';
    final walletSolde = _parseAmount(combine.solde);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rappel de la source choisie
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isWallet
                  ? AppColors.purpleColor.withValues(alpha: 0.08)
                  : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isWallet
                    ? AppColors.purpleColor.withValues(alpha: 0.25)
                    : Colors.blue.shade100,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isWallet
                      ? Icons.account_balance_wallet_rounded
                      : Icons.phone_android_rounded,
                  size: 18,
                  color: isWallet ? AppColors.purpleColor : Colors.blue.shade600,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isWallet ? 'UV Robus' : 'Mobile Money',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: isWallet
                              ? AppColors.purpleColor
                              : Colors.blue.shade700,
                        ),
                      ),
                      if (isWallet)
                        Text(
                          'Solde : ${walletSolde.toStringAsFixed(0)} $currencie',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() {
                    _step = 0;
                    _calcResult = null;
                    _amountCtrl.clear();
                    _destCtrl.clear();
                    _debitCtrl.clear();
                  }),
                  child: Text(
                    'Changer',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Numéro à débiter (Mobile Money uniquement) ──────────────────
          if (!isWallet) ...[
            if (_debitOperators.isNotEmpty) ...[
              _fieldLabel('Opérateur du numéro à débiter :', colorScheme),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _debitOperators.map((op) {
                  final selected = _debitOperator != null &&
                      _operatorServiceId(_debitOperator) ==
                          _operatorServiceId(op);
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    label: Text(_operatorLabel(op)),
                    labelStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? colorScheme.onPrimary
                          : Colors.grey.shade700,
                    ),
                    selectedColor: colorScheme.primary,
                    backgroundColor: Colors.grey.shade100,
                    side: BorderSide(
                      color: selected
                          ? colorScheme.primary
                          : Colors.grey.shade300,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _debitOperator = op;
                        _debitOperatorChosenByUser = true;
                        _otpCtrl.clear();
                        _calcResult = null;
                      });
                      final amount = double.tryParse(_amountCtrl.text) ?? 0;
                      if (amount > 0) _onAmountChanged(_amountCtrl.text);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
            _fieldLabel('Numéro à débiter :', colorScheme),
            const SizedBox(height: 10),
            TextFormField(
              controller: _debitCtrl,
              onChanged: (_) {
                setState(_autoSelectDebitOperator);
                final amount = double.tryParse(_amountCtrl.text) ?? 0;
                if (amount > 0) _onAmountChanged(_amountCtrl.text);
              },
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _inputDecor(
                hint: 'Ex: 0000000000',
                icon: Icons.phone_android_rounded,
                colorScheme: colorScheme,
                helper: 'Numéro Mobile Money qui sera débité',
              ),
              validator: (v) {
                if (!isWallet) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Veuillez entrer le numéro à débiter';
                  }
                  if (v.trim().length < 8) return 'Numéro invalide (min 8 chiffres)';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
          ],

          // ── Numéro de destination ────────────────────────────────────────
          _fieldLabel('Numéro de destination :', colorScheme),
          const SizedBox(height: 10),
          TextFormField(
            controller: _destCtrl,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _inputDecor(
              hint: 'Ex: 0000000000',
              icon: Icons.phone,
              colorScheme: colorScheme,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Veuillez entrer le numéro de destination';
              }
              if (v.trim().length < 8) return 'Numéro invalide (min 8 chiffres)';
              return null;
            },
          ),

          const SizedBox(height: 20),

          // ── Montant ──────────────────────────────────────────────────────
          _fieldLabel('Montant ($currencie) :', colorScheme),
          const SizedBox(height: 10),
          TextFormField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: _onAmountChanged,
            decoration: _inputDecor(
              hint: 'Ex: 5000',
              icon: Icons.money,
              colorScheme: colorScheme,
              helper: (amountMin != null && amountMax != null)
                  ? 'Min : $amountMin — Max : $amountMax $currencie'
                  : null,
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Veuillez entrer un montant';
              final amount = double.tryParse(v) ?? 0;
              if (amount <= 0) return 'Montant invalide';
              if (amountMin != null &&
                  amount < (amountMin as num).toDouble()) {
                return 'Montant minimum : $amountMin $currencie';
              }
              if (amountMax != null &&
                  amount > (amountMax as num).toDouble()) {
                return 'Montant maximum : $amountMax $currencie';
              }
              if (isWallet && amount > walletSolde) {
                return 'Solde Robus insuffisant (${walletSolde.toStringAsFixed(0)} $currencie)';
              }
              return null;
            },
          ),

          // Aperçu frais
          if (_isCalculating) ...[
            const SizedBox(height: 16),
            _calcPreviewLoading(),
          ] else if (_calcResult != null) ...[
            const SizedBox(height: 16),
            _calcPreview(currencie, isWallet),
          ],

          // Bannière OTP opérateur — uniquement pour Mobile Money
          if (!isWallet) ...[
            Builder(builder: (_) {
              final banner = _confirmInfo == null
                  ? const SizedBox.shrink()
                  : PixelConfirmHelper.buildFormBanner(
                      _confirmProvider,
                      _confirmCountryIso2,
                      context,
                      operationType: _confirmOperationType,
                    );
              return banner is SizedBox
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: banner,
                    );
            }),
            if (_debitOperatorName != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: Colors.blue.shade700, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _requiresOtp
                              ? 'Le numéro à débiter peut être sur un autre téléphone. Son titulaire compose le code USSD ci-dessus sur son téléphone, puis vous donne le code OTP à saisir ici.'
                              : 'Le numéro à débiter peut être sur un autre téléphone. Son titulaire recevra la demande de validation et devra la confirmer sur son téléphone.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_requiresOtp) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Colors.deepOrange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.dialpad,
                        size: 18, color: Colors.deepOrange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _confirmInfo?.instruction ?? '',
                        style: const TextStyle(fontSize: 12.5, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _fieldLabel(
                  'Code OTP (${_confirmInfo?.ussdCode ?? ''}) :', colorScheme),
              const SizedBox(height: 8),
              TextFormField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _inputDecor(
                  hint: 'Code reçu après composition du USSD',
                  icon: Icons.lock_outline,
                  colorScheme: colorScheme,
                ),
                validator: (v) {
                  if (_requiresOtp && (v == null || v.trim().isEmpty)) {
                    return 'Veuillez saisir le code OTP';
                  }
                  return null;
                },
              ),
            ],
          ],

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _submit,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white),
              label: Text(
                _isLoading ? 'Traitement...' : 'Envoyer',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                disabledBackgroundColor:
                    colorScheme.primary.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Dialogs ──────────────────────────────────────────────────────────────
  Future<bool> _showConfirmationDialog(
      double amount, String destination, String provider, {String debitNumber = ''}) async {
    final combine =
        Provider.of<CombineProvider>(context, listen: false);
    final currencie = combine.currencie;
    final fees = (_calcResult?['fees'] as num?)?.toDouble() ?? 0;
    final amountReceived =
        (_calcResult?['amount_received'] as num?)?.toDouble() ?? (amount - fees);
    final feePct = (_calcResult?['total_fee_pct'] as num?)?.toDouble() ?? 0;
    final recipientCurrency =
        _calcResult?['recipient_currency'] as String? ?? currencie;
    final isWallet = _paymentSource == 'wallet';

    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(Icons.payment,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                const Text('Confirmer'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _confirmRow(
                  Icons.wallet,
                  'Source',
                  isWallet ? 'UV Robus' : 'Mobile Money',
                  highlight: isWallet,
                  highlightColor: AppColors.purpleColor,
                ),
                const SizedBox(height: 8),
                _confirmRow(
                    Icons.phone_android, 'Opérateur', provider),
                const SizedBox(height: 8),
                if (!isWallet && debitNumber.isNotEmpty) ...[
                  _confirmRow(Icons.phone_android_rounded, 'N° à débiter', debitNumber),
                  const SizedBox(height: 8),
                ],
                _confirmRow(Icons.phone, 'N° destination', destination),
                const SizedBox(height: 8),
                _confirmRow(
                  Icons.money,
                  'Montant',
                  '${amount.toStringAsFixed(0)} $currencie',
                ),
                const SizedBox(height: 8),
                _confirmRow(
                  Icons.money_off,
                  'Frais (${feePct.toStringAsFixed(1)}%)',
                  '${fees.toStringAsFixed(0)} $currencie',
                ),
                const SizedBox(height: 8),
                _confirmRow(
                  Icons.account_balance_wallet,
                  'Montant reçu',
                  '${amountReceived.toStringAsFixed(0)} $recipientCurrency',
                  highlight: true,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Annuler',
                    style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Confirmer',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _showResultDialog({
    required String message,
    required String provider,
    String? transactionId,
    String? smsLink,
    double? fees,
    double? amountReceived,
    double? totalDebited,
    String? recipientCurrency,
  }) async {
    final combine =
        Provider.of<CombineProvider>(context, listen: false);
    final currencie = combine.currencie;
    final receivedCurrency = recipientCurrency ?? currencie;
    final isWallet = _paymentSource == 'wallet';

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        Timer? pollTimer;
        String pollStatus = 'pending';

        return StatefulBuilder(
          builder: (ctx, setS) {
            pollTimer ??= transactionId == null
                ? null
                : Timer.periodic(const Duration(seconds: 15), (_) async {
                    final res = await _db.checkPixelInnovStatus(
                        transactionId: transactionId);
                    final st =
                        res['local_status']?.toString().toUpperCase() ?? '';
                    if (st == 'SUCCESS') {
                      pollTimer?.cancel();
                      if (ctx.mounted) setS(() => pollStatus = 'success');
                    } else if (st == 'ERROR') {
                      pollTimer?.cancel();
                      if (ctx.mounted) setS(() => pollStatus = 'error');
                    }
                  });

            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        shape: BoxShape.circle),
                    child: Icon(Icons.check_circle,
                        color: Colors.green.shade600, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Transaction initiée',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Source utilisée
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isWallet
                          ? AppColors.purpleColor.withValues(alpha: 0.08)
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isWallet
                            ? AppColors.purpleColor.withValues(alpha: 0.2)
                            : Colors.blue.shade100,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isWallet
                              ? Icons.account_balance_wallet_rounded
                              : Icons.phone_android_rounded,
                          size: 16,
                          color: isWallet
                              ? AppColors.purpleColor
                              : Colors.blue.shade600,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isWallet
                              ? 'Débité de votre Wallet Robus'
                              : 'Via Mobile Money',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isWallet
                                ? AppColors.purpleColor
                                : Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Message
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline,
                            size: 16,
                            color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(message,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.blue.shade800,
                                  height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                  if (fees != null || amountReceived != null) ...[
                    const SizedBox(height: 14),
                    if (fees != null)
                      _resultRow(Icons.money_off, 'Frais',
                          '${fees.toStringAsFixed(0)} $currencie'),
                    if (totalDebited != null) ...[
                      const SizedBox(height: 6),
                      _resultRow(Icons.remove_circle_outline, 'Débité wallet',
                          '${totalDebited.toStringAsFixed(0)} $currencie'),
                    ],
                    if (amountReceived != null) ...[
                      const SizedBox(height: 6),
                      _resultRow(Icons.money, 'Montant reçu',
                          '${amountReceived.toStringAsFixed(0)} $receivedCurrency',
                          highlight: true),
                    ],
                  ],
                  if (!isWallet)
                    Builder(builder: (_) {
                      final banner =
                          PixelConfirmHelper.buildResultBanner(
                        _confirmProvider,
                        _confirmCountryIso2,
                        ctx,
                        operationType: _confirmOperationType,
                        smsLink: smsLink,
                      );
                      return banner is SizedBox
                          ? const SizedBox.shrink()
                          : Padding(
                              padding:
                                  const EdgeInsets.only(top: 14),
                              child: banner,
                            );
                    }),
                  if (transactionId != null) ...[
                    const SizedBox(height: 14),
                    _pollStatusWidget(pollStatus),
                  ],
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () async {
                    pollTimer?.cancel();
                    Navigator.of(ctx).pop();
                    if (smsLink != null && smsLink.isNotEmpty) {
                      // Avec un lien de paiement : OK ouvre uniquement le lien
                      await openPaymentLink(smsLink);
                      return;
                    }
                    if (!mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                          builder: (_) => const HomePage()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('OK',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ─── Widgets helpers ──────────────────────────────────────────────────────
  Widget _calcPreviewLoading() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Text('Calcul des frais en cours...',
              style:
                  TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _calcPreview(String currencie, bool isWallet) {
    final fees = (_calcResult!['fees'] as num).toDouble();
    final received = (_calcResult!['amount_received'] as num).toDouble();
    final feePct = (_calcResult!['total_fee_pct'] as num).toDouble();
    final recipientCurrency =
        _calcResult!['recipient_currency'] as String? ?? currencie;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWallet
            ? AppColors.purpleColor.withValues(alpha: 0.04)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWallet
              ? AppColors.purpleColor.withValues(alpha: 0.2)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          _feeRow('Frais (${feePct.toStringAsFixed(1)}%)',
              '${fees.toStringAsFixed(0)} $currencie'),
          const Divider(height: 12),
          _feeRow('Montant reçu',
              '${received.toStringAsFixed(0)} $recipientCurrency',
              highlight: true),
        ],
      ),
    );
  }

  Widget _pollStatusWidget(String status) {
    switch (status) {
      case 'success':
        return _statusBadge(
            Icons.check_circle,
            'Paiement confirmé !',
            Colors.green.shade50,
            Colors.green.shade200,
            Colors.green.shade600,
            Colors.green.shade700);
      case 'error':
        return _statusBadge(
            Icons.cancel,
            'Paiement échoué ou annulé.',
            Colors.red.shade50,
            Colors.red.shade200,
            Colors.red.shade600,
            Colors.red.shade700);
      case 'timeout':
        return _statusBadge(
            Icons.timer_off,
            'Vérification en cours en arrière-plan.',
            Colors.orange.shade50,
            Colors.orange.shade200,
            Colors.orange.shade700,
            Colors.orange.shade800);
      default:
        return Row(children: [
          SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.grey.shade500)),
          const SizedBox(width: 8),
          Text('Vérification du paiement en cours…',
              style: TextStyle(
                  color: Colors.grey.shade600, fontSize: 12)),
        ]);
    }
  }

  Widget _statusBadge(IconData icon, String text, Color bg, Color border,
      Color iconColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border)),
      child: Row(children: [
        Icon(icon, color: iconColor, size: 16),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text,
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13))),
      ]),
    );
  }

  Widget _confirmRow(IconData icon, String label, String value,
      {bool highlight = false, Color? highlightColor}) {
    final color = highlight
        ? (highlightColor ?? Colors.green.shade700)
        : Colors.grey.shade600;
    return Container(
      padding: highlight
          ? const EdgeInsets.all(8)
          : const EdgeInsets.symmetric(vertical: 3),
      decoration: highlight
          ? BoxDecoration(
              color: (highlightColor ?? Colors.green).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color:
                      (highlightColor ?? Colors.green).withValues(alpha: 0.2)),
            )
          : null,
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(
                  color: Colors.grey.shade700, fontSize: 13)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: highlight ? color : Colors.black87)),
        ],
      ),
    );
  }

  Widget _resultRow(IconData icon, String label, String value,
      {bool highlight = false}) {
    return Container(
      padding: highlight
          ? const EdgeInsets.all(8)
          : const EdgeInsets.symmetric(vertical: 2),
      decoration: highlight
          ? BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade100),
            )
          : null,
      child: Row(
        children: [
          Icon(icon,
              size: 15,
              color: highlight
                  ? Colors.green.shade700
                  : Colors.grey.shade500),
          const SizedBox(width: 8),
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      color: highlight
                          ? Colors.green.shade800
                          : Colors.grey.shade700))),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: highlight
                      ? Colors.green.shade800
                      : Colors.black87)),
        ],
      ),
    );
  }

  Widget _feeRow(String label, String value, {bool highlight = false}) {
    return Row(
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 13,
                color: highlight
                    ? Colors.green.shade700
                    : Colors.grey.shade600)),
        const Spacer(),
        Text(value,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: highlight
                    ? Colors.green.shade700
                    : Colors.black87)),
      ],
    );
  }

  Widget _fieldLabel(String text, ColorScheme colorScheme) => Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withValues(alpha: 0.8),
        ),
      );

  InputDecoration _inputDecor({
    required String hint,
    required IconData icon,
    required ColorScheme colorScheme,
    String? helper,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400),
      prefixIcon: Icon(icon, color: colorScheme.primary),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      helperText: helper,
      helperStyle: TextStyle(color: Colors.grey.shade500, fontSize: 12),
    );
  }

  // ─── build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final combine = Provider.of<CombineProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;
    final provider = widget.service['display_name'] ??
        widget.service['provider'] ??
        'Pixel Innov';
    final imageUrl = widget.service['image']?.toString() ?? '';
    final title = _step == 0 ? 'Source de paiement' : 'Envoyer — $provider';

    return Scaffold(
      appBar: const NavBar(back: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.purpleColor.withValues(alpha: 0.3),
              AppColors.purpleColor.withValues(alpha: 0.3),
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

              // En-tête opérateur
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.send_rounded,
                            color: colorScheme.primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            if (_step == 1)
                              Text(
                                widget.service['country']?.toString() ?? '',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500),
                              ),
                          ],
                        ),
                      ),
                      if (imageUrl.isNotEmpty)
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.phone_android_rounded,
                                color: colorScheme.primary,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Corps de page
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _step == 0
                    ? _buildSourceSelection(colorScheme, combine)
                    : _buildForm(colorScheme, combine),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Composant card de source ──────────────────────────────────────────────
class _PaymentSourceCard extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String subtitle;
  final Widget? badge;
  final Widget? extra;
  final ColorScheme colorScheme;

  const _PaymentSourceCard({
    required this.isSelected,
    required this.onTap,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.badge,
    this.extra,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.05)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                leading,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          if (badge != null) badge!,
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? colorScheme.primary
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? colorScheme.primary
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check,
                          color: Colors.white, size: 14)
                      : null,
                ),
              ],
            ),
            if (extra != null && isSelected) extra!,
          ],
        ),
      ),
    );
  }
}
