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

class PixelInnovSendPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const PixelInnovSendPage({super.key, required this.service});

  @override
  State<PixelInnovSendPage> createState() => _PixelInnovSendPageState();
}

class _PixelInnovSendPageState extends State<PixelInnovSendPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _isLoading = false;
  bool _isCalculating = false;
  Map<String, dynamic>? _calcResult;
  Timer? _debounce;

  int get _serviceId => widget.service['service_id'] as int;

  PixelConfirmInfo? get _confirmInfo => PixelConfirmHelper.getInfo(
    widget.service['provider']?.toString(),
    widget.service['country_iso2']?.toString(),
    operationType: widget.service['operation_type']?.toString(),
  );

  bool get _requiresOtp => _confirmInfo?.requiresAppOtp ?? false;

  @override
  void dispose() {
    _debounce?.cancel();
    _amountController.dispose();
    _destinationController.dispose();
    _otpController.dispose();
    super.dispose();
  }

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
    final result = await _databaseHelper.calculatePixelInnovAmount(
      pixelServiceId: _serviceId,
      amount: amount,
      currency: widget.service['currency']?.toString(),
    );
    if (mounted) {
      setState(() {
        _isCalculating = false;
        if (result['status'] == true) _calcResult = result;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text);
    final destination = _destinationController.text.trim();
    final provider =
        widget.service['display_name'] ??
        widget.service['provider'] ??
        'Pixel Innov';

    // Si pas encore de calcul, en demander un d'abord
    if (_calcResult == null) {
      await _calculate(amount);
      if (_calcResult == null) {
        Toast().errorToast(context, 'Impossible de calculer les frais');
        return;
      }
    }

    final confirmed = await _showConfirmationDialog(
      amount,
      destination,
      provider,
    );
    if (!confirmed) return;

    setState(() => _isLoading = true);
    try {
      final result = await _databaseHelper.initiatePixelInnovPayment(
        pixelServiceId: _serviceId,
        amount: amount,
        destination: destination,
        omOtp: _requiresOtp ? _otpController.text.trim() : null,
        currency: widget.service['currency']?.toString(),
      );

      if (result['status'] == true) {
        final msg = result['message']?.toString().trim() ?? '';
        await _showResultDialog(
          message: msg.isNotEmpty ? msg : 'Transaction initiée avec succès',
          transactionId: result['transaction_id']?.toString(),
          smsLink: result['sms_link']?.toString(),
          fees: (result['fees'] as num?)?.toDouble(),
          amountReceived: (result['amount_received'] as num?)?.toDouble(),
          provider: provider,
          recipientCurrency:
              result['recipient_currency'] as String? ??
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

  Future<bool> _showConfirmationDialog(
    double amount,
    String destination,
    String provider,
  ) async {
    final currencie = Provider.of<CombineProvider>(
      context,
      listen: false,
    ).currencie;
    final fees = (_calcResult?['fees'] as num?)?.toDouble() ?? 0;
    final amountReceived =
        (_calcResult?['amount_received'] as num?)?.toDouble() ??
        (amount - fees);
    final feePct = (_calcResult?['total_fee_pct'] as num?)?.toDouble() ?? 0;
    final recipientCurrency =
        _calcResult?['recipient_currency'] as String? ?? currencie;

    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.payment,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 10),
                const Text('Confirmer'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _confirmRow(Icons.phone_android, 'Opérateur', provider),
                const SizedBox(height: 8),
                _confirmRow(Icons.phone, 'N° à débiter', destination),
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
    required String provider,
    String? transactionId,
    String? smsLink,
    double? fees,
    double? amountReceived,
    String? recipientCurrency,
  }) async {
    final currencie = Provider.of<CombineProvider>(
      context,
      listen: false,
    ).currencie;
    final receivedCurrency = recipientCurrency ?? currencie;
    final countryIso2 = widget.service['country_iso2']?.toString();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        Timer? pollTimer;
        String pollStatus = 'pending';

        return StatefulBuilder(
          builder: (ctx, setState) {
            pollTimer ??= transactionId == null
                ? null
                : Timer.periodic(const Duration(seconds: 15), (_) async {
                    final res = await _databaseHelper.checkPixelInnovStatus(
                      transactionId: transactionId,
                    );
                    final st =
                        res['local_status']?.toString().toUpperCase() ?? '';
                    if (st == 'SUCCESS') {
                      pollTimer?.cancel();
                      if (ctx.mounted) setState(() => pollStatus = 'success');
                    } else if (st == 'ERROR') {
                      pollTimer?.cancel();
                      if (ctx.mounted) setState(() => pollStatus = 'error');
                    }
                  });

            if (pollStatus == 'pending' && pollTimer != null) {
              Future.delayed(const Duration(minutes: 10), () {
                if (pollStatus == 'pending') {
                  pollTimer?.cancel();
                  if (ctx.mounted) setState(() => pollStatus = 'timeout');
                }
              });
            }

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
                      'Transaction initiée',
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
                        'Frais',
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
                  if (smsLink != null && smsLink.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: () async {
                        await openPaymentLink(smsLink);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.sms,
                              color: Colors.orange.shade700,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Appuyer ici pour ouvrir le paiement (Wave / opérateur)',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.orange.shade800,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.open_in_new,
                              size: 16,
                              color: Colors.orange.shade700,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  // Bandeau confirmation USSD/OTP/QR/lien selon opérateur + pays
                  Builder(
                    builder: (_) {
                      final banner = PixelConfirmHelper.buildResultBanner(
                        widget.service['provider']?.toString(),
                        countryIso2,
                        ctx,
                        operationType: widget.service['operation_type']
                            ?.toString(),
                        smsLink: smsLink,
                      );
                      return banner is SizedBox
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: banner,
                            );
                    },
                  ),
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
                    // Wave, Orange Money… : le paiement se confirme dans l'application de l'opérateur.
                    // OK ouvre ce lien (comme l'écran des transferts de zone), puis ramène à l'accueil
                    // où l'opération apparaît « En cours » jusqu'à sa confirmation.
                    if (smsLink != null && smsLink.trim().isNotEmpty) {
                      await openPaymentLink(smsLink);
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

  Widget _pollStatusWidget(String status) {
    switch (status) {
      case 'success':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade600, size: 16),
              const SizedBox(width: 8),
              Text(
                'Paiement confirmé !',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      case 'error':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.cancel, color: Colors.red.shade600, size: 16),
              const SizedBox(width: 8),
              Text(
                'Paiement échoué ou annulé.',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      case 'timeout':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.timer_off, color: Colors.orange.shade700, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Vérification en cours en arrière-plan.',
                  style: TextStyle(color: Colors.orange.shade800, fontSize: 12),
                ),
              ),
            ],
          ),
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
              'Vérification du paiement en cours…',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        );
    }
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
            size: 16,
            color: highlight ? Colors.green.shade700 : Colors.grey.shade600,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: highlight ? Colors.green.shade800 : Colors.black87,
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

  @override
  Widget build(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final currencie = combineProvider.currencie;
    final colorScheme = Theme.of(context).colorScheme;
    final provider =
        widget.service['display_name'] ??
        widget.service['provider'] ??
        'Pixel Innov';
    final imageUrl = widget.service['image']?.toString() ?? '';
    final amountMin = widget.service['amount_min'];
    final amountMax = widget.service['amount_max'];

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
                        child: Icon(
                          Icons.phone_android_rounded,
                          color: colorScheme.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Achat UV — $provider',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              'Robus ',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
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
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.phone_android_rounded,
                              color: colorScheme.primary,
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Numéro à débiter (les UV sont crédités sur le compte Robus du client)
                      Text(
                        'Numéro à débiter :',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _destinationController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _inputDecor(
                          hint: 'Ex: 0000000000',
                          icon: Icons.phone,
                          colorScheme: colorScheme,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez entrer le numéro à débiter';
                          }
                          if (value.trim().length < 8) {
                            return 'Numéro invalide (min 8 chiffres)';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Montant
                      Text(
                        'Montant ($currencie) :',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: _onAmountChanged,
                        decoration: _inputDecor(
                          hint: 'Ex: 5000',
                          icon: Icons.money,
                          colorScheme: colorScheme,
                          helper: (amountMin != null && amountMax != null)
                              ? 'Min : $amountMin — Max : $amountMax $currencie'
                              : null,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer un montant';
                          }
                          final amount = double.tryParse(value) ?? 0;
                          if (amount <= 0) return 'Montant invalide';
                          if (amountMin != null &&
                              amount < (amountMin as num).toDouble()) {
                            return 'Montant minimum : $amountMin $currencie';
                          }
                          if (amountMax != null &&
                              amount > (amountMax as num).toDouble()) {
                            return 'Montant maximum : $amountMax $currencie';
                          }
                          return null;
                        },
                      ),

                      // Aperçu frais via API
                      if (_isCalculating) ...[
                        const SizedBox(height: 16),
                        _calcPreviewLoading(),
                      ] else if (_calcResult != null) ...[
                        const SizedBox(height: 16),
                        _calcPreview(currencie),
                      ],

                      // Bandeau confirmation selon opérateur + pays
                      Builder(
                        builder: (_) {
                          final provider = widget.service['provider']
                              ?.toString();
                          final iso2 = widget.service['country_iso2']
                              ?.toString();
                          final banner = PixelConfirmHelper.buildFormBanner(
                            provider,
                            iso2,
                            context,
                            operationType: widget.service['operation_type']
                                ?.toString(),
                          );
                          return banner is SizedBox
                              ? const SizedBox.shrink()
                              : Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: banner,
                                );
                        },
                      ),

                      // Champ OTP — uniquement si le service l'exige (ussdOtp)
                      if (_requiresOtp) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Code OTP (${_confirmInfo?.ussdCode ?? ''}) :',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: _inputDecor(
                            hint: 'Code reçu après composition du USSD',
                            icon: Icons.lock_outline,
                            colorScheme: colorScheme,
                          ),
                          validator: (v) {
                            if (_requiresOtp &&
                                (v == null || v.trim().isEmpty)) {
                              return 'Veuillez saisir le code OTP';
                            }
                            return null;
                          },
                        ),
                      ],

                      const SizedBox(height: 28),

                      // Bouton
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
                              : const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                ),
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
                            disabledBackgroundColor: colorScheme.primary
                                .withValues(alpha: 0.6),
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
    final feePct = (_calcResult!['total_fee_pct'] as num).toDouble();
    final recipientCurrency =
        _calcResult!['recipient_currency'] as String? ?? currencie;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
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
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      helperText: helper,
      helperStyle: TextStyle(color: Colors.grey.shade500, fontSize: 12),
    );
  }
}
