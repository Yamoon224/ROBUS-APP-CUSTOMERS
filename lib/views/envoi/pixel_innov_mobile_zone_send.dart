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

const _mzFlags = {
  'CI': '🇨🇮',
  'SN': '🇸🇳',
  'ML': '🇲🇱',
  'BF': '🇧🇫',
  'BJ': '🇧🇯',
  'TG': '🇹🇬',
  'CM': '🇨🇲',
  'GM': '🇬🇲',
  'GN': '🇬🇳',
  'CD': '🇨🇩',
  'MG': '🇲🇬',
  'GA': '🇬🇦',
  'CG': '🇨🇬',
};

/// Page de formulaire pour le Transfert Mobile Zone.
/// Le pays et l'opérateur du destinataire sont déjà connus (passés en paramètre).
class PixelInnovMobileZoneSendPage extends StatefulWidget {
  final String recipientCountry;
  final String recipientCountryIso2;
  final Map<String, dynamic> recipientService; // Cash In

  const PixelInnovMobileZoneSendPage({
    super.key,
    required this.recipientCountry,
    required this.recipientCountryIso2,
    required this.recipientService,
  });

  @override
  State<PixelInnovMobileZoneSendPage> createState() =>
      _PixelInnovMobileZoneSendPageState();
}

class _PixelInnovMobileZoneSendPageState
    extends State<PixelInnovMobileZoneSendPage> {
  static const Map<String, dynamic> _robusOperator = {
    'name': 'Robus',
    'provider': 'Robus',
    'operator': 'Robus',
    'is_robus': true,
    'image_asset': 'assets/images/robus.png',
  };

  final DatabaseHelper _db = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();

  final _senderPhoneCtrl = TextEditingController();
  final _recipientPhoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  // Pays et opérateurs Cash Out (expéditeur)
  bool _isLoadingSenderServices = true;

  // Expéditeur : pays verrouillé sur le profil, opérateur Cash Out à choisir.
  Map<String, dynamic>? _senderCountry;
  List<Map<String, dynamic>> _senderOperators = [];
  Map<String, dynamic>? _senderOperator;

  // Validation du numéro destinataire
  bool _recipientPhoneError = false;

  // Calcul des frais
  bool _isCalculating = false;
  Map<String, dynamic>? _calcResult;
  Timer? _debounce;

  bool _isSubmitting = false;

  bool get _isRobusSelected => _senderOperator?['is_robus'] == true;

  double _parseAmount(dynamic value) {
    final normalized = value
        .toString()
        .replaceAll(RegExp(r'[^0-9,.-]'), '')
        .replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0;
  }

  double get _robusFeePercent {
    final direct = _parseAmount(widget.recipientService['total_fee_pct']);
    if (direct > 0) return direct;
    return _parseAmount(widget.recipientService['fixed_fee_pct']) +
        _parseAmount(widget.recipientService['commission_pct']);
  }

  double _maximumRobusTransfer(BuildContext context) {
    final balance = _parseAmount(
      Provider.of<CombineProvider>(context, listen: false).solde,
    );
    return balance / (1 + (_robusFeePercent / 100));
  }

  @override
  void initState() {
    super.initState();
    _loadSenderServices();
  }

  PixelConfirmInfo? get _senderConfirmInfo => _senderOperator == null
      ? null
      : PixelConfirmHelper.getInfo(
          _operatorName(_senderOperator),
          _senderCountry?['country_iso2']?.toString(),
          operationType: 'Cash Out',
        );

  bool get _requiresOtp => _senderConfirmInfo?.requiresAppOtp ?? false;

  String get _senderDialCode {
    final rawDialCode = _senderCountry?['country_indicatif']?.toString().trim();
    if (rawDialCode == null || rawDialCode.isEmpty) return '';
    return rawDialCode.startsWith('+') ? rawDialCode : '+$rawDialCode';
  }

  String get _senderPhoneWithDialCode {
    final localPhone = _senderPhoneCtrl.text.trim();
    final dialCode = _senderDialCode;
    if (dialCode.isEmpty || localPhone.isEmpty) return localPhone;

    final dialDigits = dialCode.replaceAll(RegExp(r'\D'), '');
    if (localPhone.startsWith(dialDigits)) return '+$localPhone';

    return '$dialCode$localPhone';
  }

  String get _recipientDialCode {
    final rawDialCode = widget.recipientService['country_indicatif']
        ?.toString()
        .trim();
    if (rawDialCode == null || rawDialCode.isEmpty) return '';
    return rawDialCode.startsWith('+') ? rawDialCode : '+$rawDialCode';
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _senderPhoneCtrl.dispose();
    _recipientPhoneCtrl.dispose();
    _amountCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSenderServices() async {
    setState(() => _isLoadingSenderServices = true);
    try {
      final data = await _db.getMobileZoneTransferServices(
        operationType: 'Cash Out',
      );

      if (!mounted) return;

      final countries = List<dynamic>.from(data['countries'] ?? []);

      // 1. Trouver le pays de l'expéditeur = pays de l'utilisateur connecté.
      final user = Provider.of<CombineProvider>(context, listen: false).user;
      final userIso2 = user?['country_iso2']?.toString().toUpperCase();
      Map<String, dynamic>? matched;
      if (userIso2 != null) {
        for (final c in countries) {
          if (c['country_iso2']?.toString().toUpperCase() == userIso2) {
            matched = Map<String, dynamic>.from(c);
            break;
          }
        }
      }
      // Fallback par nom du pays
      if (matched == null) {
        final userCountry = user?['country']?.toString();
        if (userCountry != null) {
          for (final c in countries) {
            if (c['country']?.toString() == userCountry) {
              matched = Map<String, dynamic>.from(c);
              break;
            }
          }
        }
      }
      // Pays de l'utilisateur sans service Pixel Innov (ex. Tunisie) : source de débit = portefeuille Robus uniquement

      // 2. Récupérer la liste des opérateurs pour ce pays.
      // L'API peut exposer ces entrées sous plusieurs alias selon l'endpoint.
      final providers = _extractOperators(matched);

      setState(() {
        _isLoadingSenderServices = false;
        _senderCountry = matched;
        _senderOperators = [_robusOperator, ...providers];
        _senderOperator = _robusOperator;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoadingSenderServices = false;
          _senderOperators = [];
          _senderOperator = null;
        });
      }
    }
  }

  List<Map<String, dynamic>> _extractOperators(Map<String, dynamic>? country) {
    if (country == null) return [];

    final rawOperators =
        country['providers'] ?? country['operators'] ?? country['operateurs'];
    if (rawOperators is! List) return [];

    return rawOperators
        .where((op) {
          if (op is! Map) return false;
          final operationType =
              op['operation_type'] ?? op['pixel_operation_type'];

          return operationType == null ||
              operationType.toString().toLowerCase() == 'cash out';
        })
        .map((op) => Map<String, dynamic>.from(op as Map))
        .toList();
  }

  String _operatorName(Map<String, dynamic>? operator) {
    return operator?['provider']?.toString() ??
        operator?['operator']?.toString() ??
        operator?['name']?.toString() ??
        '—';
  }

  String _operatorImage(Map<String, dynamic>? operator) {
    return operator?['image']?.toString() ?? '';
  }

  int? _operatorServiceId(Map<String, dynamic>? operator) {
    final serviceId =
        operator?['service_id'] ?? operator?['pixel_gateway_service_id'];
    if (serviceId is int) return serviceId;
    return int.tryParse(serviceId?.toString() ?? '');
  }

  void _onAmountChanged(String value) {
    _debounce?.cancel();
    setState(() => _calcResult = null);
    final amount = double.tryParse(value) ?? 0;
    if (amount <= 0 || _senderOperator == null) return;
    _debounce = Timer(
      const Duration(milliseconds: 600),
      () => _calculate(amount),
    );
  }

  Future<void> _calculate(double amount) async {
    if (_isRobusSelected) {
      setState(() {
        _isCalculating = true;
        _calcResult = null;
      });
      final result = await _db.calculatePixelInnovAmount(
        pixelServiceId: widget.recipientService['service_id'] as int,
        amount: amount,
      );
      if (mounted) {
        setState(() {
          _isCalculating = false;
          if (result['status'] == true) _calcResult = result;
        });
      }
      return;
    }

    final senderServiceId = _operatorServiceId(_senderOperator);
    if (senderServiceId == null) return;
    setState(() {
      _isCalculating = true;
      _calcResult = null;
    });
    final result = await _db.calculateMobileZoneTransfer(
      senderServiceId: senderServiceId,
      recipientServiceId: widget.recipientService['service_id'] as int,
      amount: amount,
    );
    if (mounted) {
      setState(() {
        _isCalculating = false;
        if (result['status'] == true) _calcResult = result;
      });
    }
  }

  bool _validateFields() {
    setState(() {
      _recipientPhoneError = _recipientPhoneCtrl.text.trim().length < 8;
    });
    return _recipientPhoneCtrl.text.trim().length >= 8;
  }

  Future<void> _submit() async {
    if (_senderOperator == null) {
      Toast().errorToast(
        context,
        _senderOperators.isEmpty
            ? 'Aucun service de débit disponible dans votre pays'
            : 'Sélectionnez l\'opérateur à débiter',
      );
      return;
    }

    final dropdownsValid = _validateFields();
    final formValid = _formKey.currentState!.validate();
    if (!dropdownsValid || !formValid) return;

    final amount = double.parse(_amountCtrl.text);

    if (_calcResult == null) {
      await _calculate(amount);
      if (_calcResult == null) {
        Toast().errorToast(context, 'Impossible de calculer les frais');
        return;
      }
    }

    if (_isRobusSelected && amount > _maximumRobusTransfer(context)) {
      Toast().errorToast(
        context,
        'Le montant dépasse le maximum disponible sur votre compte Robus.',
      );
      return;
    }

    final confirmed = await _showConfirmDialog(amount);
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      late final Map<String, dynamic> result;
      if (_isRobusSelected) {
        result = await _db.initiatePixelInnovWalletPayment(
          pixelServiceId: widget.recipientService['service_id'] as int,
          amount: amount,
          destination: _recipientPhoneCtrl.text.trim(),
        );
      } else {
        final senderServiceId = _operatorServiceId(_senderOperator);
        if (senderServiceId == null) {
          Toast().errorToast(context, 'Service expéditeur introuvable');
          setState(() => _isSubmitting = false);
          return;
        }

        result = await _db.initiateMobileZoneTransfer(
          senderServiceId: senderServiceId,
          senderPhone: _senderPhoneCtrl.text.trim(),
          recipientServiceId: widget.recipientService['service_id'] as int,
          recipientPhone: _recipientPhoneCtrl.text.trim(),
          amount: amount,
          omOtp: _requiresOtp ? _otpCtrl.text.trim() : null,
        );
      }

      if (result['status'] == true) {
        final msg = result['message']?.toString().trim() ?? '';
        await _showResultDialog(
          message: msg.isNotEmpty ? msg : 'Transfert initié avec succès',
          transactionId: _isRobusSelected
              ? null
              : result['transaction_id']?.toString(),
          fees: (result['fees'] as num?)?.toDouble(),
          amountReceived: (result['amount_received'] as num?)?.toDouble(),
          recipientCurrency:
              result['recipient_currency'] as String? ??
              _calcResult?['recipient_currency'] as String?,
          smsLink: result['sms_link']?.toString(),
        );
      } else {
        final errMsg = (result['message']?.toString().trim() ?? '').isNotEmpty
            ? result['message'].toString()
            : (result['errors']?.toString().trim() ?? '').isNotEmpty
            ? result['errors'].toString()
            : 'Erreur lors du transfert';
        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Transfert échoué',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              content: Text(
                errMsg,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<bool> _showConfirmDialog(double amount) async {
    final currencie = Provider.of<CombineProvider>(
      context,
      listen: false,
    ).currencie;
    final fees = (_calcResult?['fees'] as num?)?.toDouble() ?? 0;
    final received =
        (_calcResult?['amount_received'] as num?)?.toDouble() ??
        (amount - fees);
    final feePct = (_calcResult?['total_fee_pct'] as num?)?.toDouble() ?? 0;
    final recipientCurrency =
        _calcResult?['recipient_currency'] as String? ?? currencie;
    // Transfert entre devises différentes : taux, montant converti et frais dans la devise du destinataire
    final senderCurrency =
        _calcResult?['sender_currency'] as String? ?? currencie;
    final exchangeRate =
        (_calcResult?['exchange_rate'] as num?)?.toDouble() ?? 1;
    final convertedAmount = (_calcResult?['converted_amount'] as num?)
        ?.toDouble();
    final feesConverted = (_calcResult?['fees_converted'] as num?)?.toDouble();
    final isConverted =
        (exchangeRate - 1).abs() > 0.000000001 && convertedAmount != null;

    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.swap_horiz_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 10),
                const Text('Confirmer le transfert'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _confirmRow(
                  _isRobusSelected
                      ? Icons.account_balance_wallet
                      : Icons.phone_android,
                  'Source de débit',
                  _operatorName(_senderOperator),
                ),
                if (!_isRobusSelected) ...[
                  const SizedBox(height: 6),
                  _confirmRow(
                    Icons.flag,
                    'Expéditeur',
                    '${_mzFlags[_senderCountry!['country_iso2']?.toString().toUpperCase()] ?? '🌍'}  ${_senderCountry!['country'] ?? ''}',
                  ),
                  const SizedBox(height: 6),
                  _confirmRow(
                    Icons.phone,
                    'N° expéditeur',
                    _senderPhoneWithDialCode,
                  ),
                ],
                const Divider(height: 16),
                _confirmRow(
                  Icons.flag_outlined,
                  'Destinataire',
                  '${_mzFlags[widget.recipientCountryIso2] ?? '🌍'}  ${widget.recipientCountry}',
                ),
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.phone_android_outlined,
                  'Opérateur destinataire',
                  widget.recipientService['provider'] ?? '',
                ),
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.phone_outlined,
                  'N° destinataire',
                  '${_recipientDialCode.isNotEmpty ? '$_recipientDialCode ' : ''}${_recipientPhoneCtrl.text.trim()}',
                ),
                const Divider(height: 16),
                _confirmRow(
                  Icons.money,
                  isConverted ? 'Montant envoyé' : 'Montant',
                  '${amount.toStringAsFixed(0)} ${isConverted ? senderCurrency : currencie}',
                ),
                if (isConverted) ...[
                  const SizedBox(height: 6),
                  _confirmRow(
                    Icons.currency_exchange,
                    'Taux de change',
                    '1 $senderCurrency = ${exchangeRate.toStringAsFixed(exchangeRate >= 10 ? 0 : 4)} $recipientCurrency',
                  ),
                  const SizedBox(height: 6),
                  _confirmRow(
                    Icons.swap_horiz,
                    'Montant converti',
                    '${convertedAmount.toStringAsFixed(0)} $recipientCurrency',
                  ),
                ],
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.money_off,
                  'Frais (${feePct.toStringAsFixed(1)}%)',
                  isConverted && feesConverted != null
                      ? '${feesConverted.toStringAsFixed(0)} $recipientCurrency'
                      : '${fees.toStringAsFixed(0)} $currencie',
                ),
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.account_balance_wallet,
                  isConverted ? 'Montant à recevoir' : 'Montant reçu',
                  '${received.toStringAsFixed(0)} $recipientCurrency',
                  highlight: true,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text(
                  'Annuler',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Confirmer',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _showResultDialog({
    required String message,
    String? transactionId,
    double? fees,
    double? amountReceived,
    String? recipientCurrency,
    String? smsLink,
  }) async {
    final currencie = Provider.of<CombineProvider>(
      context,
      listen: false,
    ).currencie;
    final receivedCurrency = recipientCurrency ?? currencie;

    // Le lien de paiement (Wave, etc.) est ouvert au clic sur le bouton OK.
    final hasLink = smsLink != null && smsLink.trim().isNotEmpty;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        String pollStatus = 'pending';
        Timer? pollTimer;

        return StatefulBuilder(
          builder: (ctx, setS) {
            pollTimer ??= transactionId == null
                ? null
                : Timer.periodic(const Duration(seconds: 15), (_) async {
                    final res = await _db.checkMobileZoneTransferStatus(
                      transferId: int.tryParse(transactionId) ?? 0,
                    );
                    final st =
                        res['local_status']?.toString().toUpperCase() ?? '';
                    if (st == 'SUCCESS') {
                      pollTimer?.cancel();
                      if (ctx.mounted) setS(() => pollStatus = 'success');
                    } else if (st == 'FAILED') {
                      pollTimer?.cancel();
                      if (ctx.mounted) setS(() => pollStatus = 'error');
                    }
                  });

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green.shade600,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Transfert initié',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            message,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blue.shade800,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (fees != null || amountReceived != null) ...[
                    const SizedBox(height: 14),
                    if (fees != null)
                      _resultRow(
                        Icons.money_off,
                        'Frais déduits',
                        '${fees.toStringAsFixed(0)} $currencie',
                      ),
                    if (amountReceived != null) ...[
                      const SizedBox(height: 6),
                      _resultRow(
                        Icons.money,
                        'Montant reçu',
                        '${amountReceived.toStringAsFixed(0)} $receivedCurrency',
                        highlight: true,
                      ),
                    ],
                  ],
                  // Action requise côté expéditeur pour valider le débit
                  Builder(
                    builder: (bCtx) {
                      final banner = PixelConfirmHelper.buildResultBanner(
                        _operatorName(_senderOperator),
                        _senderCountry?['country_iso2']?.toString(),
                        bCtx,
                        operationType: 'Cash Out',
                      );
                      if (banner is SizedBox) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: banner,
                      );
                    },
                  ),
                  if (transactionId != null) ...[
                    const SizedBox(height: 14),
                    _pollWidget(pollStatus),
                  ],
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () async {
                    pollTimer?.cancel();
                    Navigator.of(ctx).pop();
                    if (hasLink) {
                      // Avec un lien de paiement : OK ouvre uniquement le lien
                      await openPaymentLink(smsLink);
                      return;
                    }
                    if (!mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomePage()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currencie = Provider.of<CombineProvider>(context).currencie;
    final recipientFlag =
        _mzFlags[widget.recipientCountryIso2.toUpperCase()] ?? '🌍';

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

              // En-tête — opérateur destinataire (déjà connu)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: scheme.surface,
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
                          color: scheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          color: scheme.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Transfert Mobile Zone',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$recipientFlag ${widget.recipientCountry} — ${widget.recipientService['provider'] ?? ''}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Logo opérateur destinataire
                      if ((widget.recipientService['image']?.toString() ?? '')
                          .isNotEmpty)
                        Container(
                          width: 50,
                          height: 50,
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
                              widget.recipientService['image'].toString(),
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, e, s) => Icon(
                                Icons.phone_android_rounded,
                                color: scheme.primary,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Formulaire
              Container(
                margin: const EdgeInsets.all(16),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Section expéditeur ──────────────────────────────
                      _sectionTitle(
                        'Source à débiter',
                        Icons.person_outline,
                        Colors.indigo.shade600,
                      ),
                      const SizedBox(height: 14),

                      if (_isLoadingSenderServices)
                        const Center(child: CircularProgressIndicator())
                      else ...[
                        _buildSenderOperatorChips(scheme),
                        if (!_isRobusSelected) ...[
                          const SizedBox(height: 12),
                          _buildCountrySelector(scheme),
                          const SizedBox(height: 12),
                          _buildPhoneField(
                            controller: _senderPhoneCtrl,
                            label: 'Votre numéro de téléphone *',
                            hint: 'Ex: 0700000000',
                            icon: Icons.phone,
                            scheme: scheme,
                            prefixText: _senderDialCode,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Le numéro de l\'expéditeur est obligatoire';
                              }
                              if (v.trim().length < 8) {
                                return 'Numéro invalide (min 8 chiffres)';
                              }
                              return null;
                            },
                          ),
                          if (_senderOperator != null) ...[
                            const SizedBox(height: 12),
                            PixelConfirmHelper.buildFormBanner(
                              _operatorName(_senderOperator),
                              _senderCountry?['country_iso2']?.toString(),
                              context,
                              operationType: 'Cash Out',
                            ),
                          ],
                          if (_requiresOtp) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _otpCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                labelText: 'Code OTP *',
                                hintText: 'Code reçu après composition du USSD',
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade400,
                                ),
                                prefixIcon: Icon(
                                  Icons.lock_outline,
                                  color: scheme.primary,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: scheme.primary,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.red.shade400,
                                    width: 1.5,
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.red.shade400,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                              validator: (v) {
                                if (_requiresOtp &&
                                    (v == null || v.trim().isEmpty)) {
                                  return 'Le code OTP est obligatoire pour Orange';
                                }
                                return null;
                              },
                            ),
                          ],
                        ],
                      ],

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // ── Section destinataire (pays & opérateur connus) ──
                      _sectionTitle(
                        'Destinataire',
                        Icons.person_pin_outlined,
                        Colors.teal.shade600,
                      ),
                      const SizedBox(height: 8),

                      // Bandeau pays + opérateur destinataire (en lecture seule)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.teal.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              recipientFlag,
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.recipientCountry,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.teal.shade800,
                                    ),
                                  ),
                                  Text(
                                    widget.recipientService['provider'] ?? '',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.teal.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.lock_outline,
                              color: Colors.teal.shade400,
                              size: 18,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Numéro destinataire — OBLIGATOIRE
                      _buildPhoneField(
                        controller: _recipientPhoneCtrl,
                        label: 'Numéro du destinataire *',
                        hint: 'Ex: 0701234567',
                        icon: Icons.phone_outlined,
                        scheme: scheme,
                        prefixText: _recipientDialCode,
                        hasExternalError: _recipientPhoneError,
                        externalErrorText:
                            'Le numéro du destinataire est obligatoire',
                        onChanged: (v) {
                          if (_recipientPhoneError && v.length >= 8) {
                            setState(() => _recipientPhoneError = false);
                          }
                        },
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Le numéro du destinataire est obligatoire';
                          }
                          if (v.trim().length < 8) {
                            return 'Numéro invalide (min 8 chiffres)';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // ── Montant ─────────────────────────────────────────
                      _sectionTitle(
                        'Montant',
                        Icons.money,
                        Colors.orange.shade700,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _amountCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: _onAmountChanged,
                        decoration: _inputDecor(
                          label: 'Montant à envoyer ($currencie)',
                          hint: 'Ex: 5000',
                          icon: Icons.money,
                          scheme: scheme,
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Veuillez saisir un montant';
                          }
                          if ((double.tryParse(v) ?? 0) <= 0) {
                            return 'Montant invalide';
                          }
                          return null;
                        },
                      ),

                      if (_isCalculating) ...[
                        const SizedBox(height: 16),
                        _calcLoading(scheme),
                      ] else if (_calcResult != null) ...[
                        const SizedBox(height: 16),
                        _calcPreview(currencie),
                      ],

                      const SizedBox(height: 28),

                      // ── Bouton envoyer ──────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submit,
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                ),
                          label: Text(
                            _isSubmitting
                                ? 'Traitement...'
                                : 'Envoyer maintenant',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: scheme.primary,
                            disabledBackgroundColor: scheme.primary.withValues(
                              alpha: 0.6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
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
    );
  }

  // ── Widgets ────────────────────────────────────────────────────────────────

  Widget _sectionTitle(String text, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSenderOperatorChips(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Compte à débiter',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 6),
        if (_senderOperators.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red.shade500,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aucun service de débit disponible dans votre pays',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _senderOperators.map((operator) {
              final isRobus = operator['is_robus'] == true;
              final selected = isRobus
                  ? _isRobusSelected
                  : !_isRobusSelected &&
                        _operatorServiceId(_senderOperator) ==
                            _operatorServiceId(operator);
              final name = _operatorName(operator);
              final image = _operatorImage(operator);
              final imageAsset = operator['image_asset']?.toString() ?? '';

              return ChoiceChip(
                selected: selected,
                showCheckmark: false,
                avatar: imageAsset.isNotEmpty
                    ? ClipOval(
                        child: Image.asset(
                          imageAsset,
                          width: 24,
                          height: 24,
                          fit: BoxFit.cover,
                        ),
                      )
                    : image.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Image.network(
                          image,
                          width: 24,
                          height: 24,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, e, s) => Icon(
                            Icons.phone_android,
                            size: 18,
                            color: selected
                                ? scheme.onPrimary
                                : Colors.grey.shade600,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.phone_android,
                        size: 18,
                        color: selected
                            ? scheme.onPrimary
                            : Colors.grey.shade600,
                      ),
                label: Text(name),
                labelStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? scheme.onPrimary : Colors.grey.shade700,
                ),
                selectedColor: scheme.primary,
                backgroundColor: Colors.grey.shade100,
                side: BorderSide(
                  color: selected ? scheme.primary : Colors.grey.shade300,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (_) {
                  setState(() {
                    _senderOperator = operator;
                    _calcResult = null;
                    if (isRobus) {
                      _senderPhoneCtrl.clear();
                      _otpCtrl.clear();
                    }
                  });

                  final amount = double.tryParse(_amountCtrl.text) ?? 0;
                  if (amount > 0) _calculate(amount);
                },
              );
            }).toList(),
          ),
        if (_senderOperators.isNotEmpty && _senderOperator == null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange.shade700, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Sélectionnez l’opérateur du numéro qui sera débité.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCountrySelector(ColorScheme scheme) {
    final iso2 =
        _senderCountry?['country_iso2']?.toString().toUpperCase() ?? '';
    final flag = _mzFlags[iso2] ?? '🌍';
    final countryName = _senderCountry?['country']?.toString() ?? '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Votre pays',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  countryName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              Icon(Icons.lock_outline, color: Colors.grey.shade400, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required ColorScheme scheme,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    bool hasExternalError = false,
    String? externalErrorText,
    String? prefixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: hasExternalError
                ? Colors.red.shade600
                : Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            prefixIcon: Icon(
              icon,
              color: hasExternalError ? Colors.red.shade400 : scheme.primary,
            ),
            prefixText: prefixText != null && prefixText.isNotEmpty
                ? '$prefixText '
                : null,
            prefixStyle: TextStyle(
              color: scheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: hasExternalError
                    ? Colors.red.shade400
                    : Colors.grey.shade300,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: hasExternalError
                    ? Colors.red.shade400
                    : Colors.grey.shade300,
                width: hasExternalError ? 1.5 : 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: scheme.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            errorText: hasExternalError ? externalErrorText : null,
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _calcLoading(ColorScheme scheme) {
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
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Calcul des frais en cours...',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _calcPreview(String currencie) {
    final fees = (_calcResult!['fees'] as num).toDouble();
    final received = (_calcResult!['amount_received'] as num).toDouble();
    final feePct = (_calcResult!['total_fee_pct'] as num?)?.toDouble() ?? 0;
    final recipientCurrency =
        _calcResult!['recipient_currency'] as String? ?? currencie;
    final senderCurrency =
        _calcResult!['sender_currency'] as String? ?? currencie;
    final exchangeRate =
        (_calcResult!['exchange_rate'] as num?)?.toDouble() ?? 1;
    final convertedAmount =
        (_calcResult!['converted_amount'] as num?)?.toDouble();
    final feesConverted = (_calcResult!['fees_converted'] as num?)?.toDouble();
    final isConverted =
        (exchangeRate - 1).abs() > 0.000000001 && convertedAmount != null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          if (isConverted) ...[
            _feeRow(
              'Montant envoyé',
              '${(double.tryParse(_amountCtrl.text.replaceAll(' ', '').replaceAll(',', '.')) ?? 0).toStringAsFixed(0)} $senderCurrency',
            ),
            const Divider(height: 12),
            _feeRow(
              'Montant converti',
              '${convertedAmount.toStringAsFixed(0)} $recipientCurrency',
            ),
            const Divider(height: 12),
            _feeRow(
              'Montant à recevoir',
              '${received.toStringAsFixed(0)} $recipientCurrency',
              highlight: true,
            ),
            const Divider(height: 12),
            _feeRow(
              'Frais (${feePct.toStringAsFixed(1)}%)',
              '${(feesConverted ?? fees).toStringAsFixed(0)} $recipientCurrency',
            ),
          ] else ...[
            _feeRow(
              'Frais (${feePct.toStringAsFixed(1)}%)',
              '${fees.toStringAsFixed(0)} $currencie',
            ),
            const Divider(height: 12),
            _feeRow(
              'Montant reçu',
              '${received.toStringAsFixed(0)} $recipientCurrency',
              highlight: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _feeRow(String label, String value, {bool highlight = false}) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: highlight ? Colors.green.shade700 : Colors.grey.shade600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: highlight ? Colors.green.shade700 : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _confirmRow(
    IconData icon,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Container(
      padding: highlight
          ? const EdgeInsets.all(8)
          : const EdgeInsets.symmetric(vertical: 3),
      decoration: highlight
          ? BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade100),
            )
          : null,
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: highlight ? Colors.green.shade700 : Colors.grey.shade600,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: highlight ? Colors.green.shade800 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(
    IconData icon,
    String label,
    String value, {
    bool highlight = false,
  }) {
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
          Icon(
            icon,
            size: 15,
            color: highlight ? Colors.green.shade700 : Colors.grey.shade500,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: highlight ? Colors.green.shade800 : Colors.grey.shade700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: highlight ? Colors.green.shade800 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pollWidget(String status) {
    switch (status) {
      case 'success':
        return _statusChip(
          Icons.check_circle,
          'Transfert confirmé !',
          Colors.green.shade600,
          Colors.green.shade50,
          Colors.green.shade200,
        );
      case 'error':
        return _statusChip(
          Icons.cancel,
          'Transfert échoué.',
          Colors.red.shade600,
          Colors.red.shade50,
          Colors.red.shade200,
        );
      default:
        return Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Vérification en cours…',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        );
    }
  }

  Widget _statusChip(
    IconData icon,
    String text,
    Color iconColor,
    Color bgColor,
    Color borderColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: iconColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecor({
    required String label,
    required String hint,
    required IconData icon,
    required ColorScheme scheme,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400),
      prefixIcon: Icon(icon, color: scheme.primary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
