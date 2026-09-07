// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/pixel_confirm_helper.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/home.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
import 'package:url_launcher/url_launcher.dart';

class PixelInnovCashInSendPage extends StatefulWidget {
  /// Opérateur Robus (name, image) issu de operator.md
  final Map<String, dynamic> operator;

  const PixelInnovCashInSendPage({super.key, required this.operator});

  @override
  State<PixelInnovCashInSendPage> createState() =>
      _PixelInnovCashInSendPageState();
}

class _PixelInnovCashInSendPageState extends State<PixelInnovCashInSendPage> {
  final DatabaseHelper _db = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _otpController = TextEditingController();

  Map<String, dynamic>? _matchedService;
  bool _isLoadingService = true;
  String? _serviceError;
  bool _isLoading = false;
  bool _isCalculating = false;
  Map<String, dynamic>? _calcResult;
  Timer? _debounce;

  String get _operatorName => widget.operator['name']?.toString() ?? '';

  int get _serviceId => _matchedService!['service_id'] as int;

  PixelConfirmInfo? get _confirmInfo => _matchedService == null
      ? null
      : PixelConfirmHelper.getInfo(
          _matchedService!['provider']?.toString(),
          _matchedService!['country_iso2']?.toString(),
          operationType: _matchedService!['operation_type']?.toString(),
        );

  bool get _requiresOtp => _confirmInfo?.requiresAppOtp ?? false;

  @override
  void initState() {
    super.initState();
    _fetchMatchingService();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _phoneController.dispose();
    _amountController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _onAmountChanged(String value) {
    _debounce?.cancel();
    if (_matchedService == null) return;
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
    );
    if (mounted) {
      setState(() {
        _isCalculating = false;
        if (result['status'] == true) _calcResult = result;
      });
    }
  }

  /// Récupère les services Cash In et cherche celui qui correspond au nom de l'opérateur
  Future<void> _fetchMatchingService() async {
    setState(() {
      _isLoadingService = true;
      _serviceError = null;
    });
    try {
      final services = await _db.getPixelInnovServices(
        operationType: 'Cash In',
      );
      final target = _operatorName.toLowerCase();
      final matched = services.firstWhere((s) {
        final p = (s['provider'] ?? '').toString().toLowerCase();
        return p.contains(target) || target.contains(p);
      }, orElse: () => null);
      if (matched == null) {
        setState(() {
          _serviceError = 'Aucun service Robus Cash trouvé pour $_operatorName';
          _isLoadingService = false;
        });
      } else {
        setState(() {
          _matchedService = Map<String, dynamic>.from(matched);
          _isLoadingService = false;
        });
      }
    } catch (e) {
      setState(() {
        _serviceError = 'Erreur lors du chargement du service';
        _isLoadingService = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_matchedService == null) return;
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text);
    final phone = _phoneController.text.trim();

    // Demander le calcul si pas encore fait
    if (_calcResult == null) {
      await _calculate(amount);
      if (_calcResult == null) {
        Toast().errorToast(context, 'Impossible de calculer les frais');
        return;
      }
    }

    final confirmed = await _showConfirmationDialog(amount, phone);
    if (!confirmed) return;

    setState(() => _isLoading = true);
    try {
      final result = await _db.initiatePixelInnovPayment(
        pixelServiceId: _serviceId,
        amount: amount,
        destination: phone,
        omOtp: _requiresOtp ? _otpController.text.trim() : null,
      );

      if (result['status'] == true) {
        final msg = result['message']?.toString().trim() ?? '';
        await _showResultDialog(
          message: msg.isNotEmpty ? msg : 'Transaction initiée avec succès',
          transactionId: result['transaction_id']?.toString(),
          smsLink: result['sms_link']?.toString(),
          fees: (result['fees'] as num?)?.toDouble(),
          amountReceived: (result['amount_received'] as num?)?.toDouble(),
        );
      } else {
        final errMsg = (result['message']?.toString().trim() ?? '').isNotEmpty
            ? result['message'].toString()
            : (result['errors']?.toString().trim() ?? '').isNotEmpty
            ? result['errors'].toString()
            : 'Erreur lors de l\'initialisation';
        Toast().errorToast(context, errMsg);
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur : ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool> _showConfirmationDialog(double amount, String phone) async {
    final currencie = Provider.of<CombineProvider>(
      context,
      listen: false,
    ).currencie;
    final fees = (_calcResult?['fees'] as num?)?.toDouble() ?? 0;
    final received =
        (_calcResult?['amount_received'] as num?)?.toDouble() ??
        (amount - fees);
    final feePct = (_calcResult?['total_fee_pct'] as num?)?.toDouble() ?? 0;

    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 10),
                const Text('Confirmer le dépôt'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _row(Icons.phone_android, 'Opérateur', _operatorName),
                const SizedBox(height: 8),
                _row(Icons.phone, 'N° mobile money', phone),
                const SizedBox(height: 8),
                _row(
                  Icons.money,
                  'Montant',
                  '${amount.toStringAsFixed(0)} $currencie',
                ),
                const SizedBox(height: 8),
                _row(
                  Icons.money_off,
                  'Frais (${feePct.toStringAsFixed(1)}%)',
                  '${fees.toStringAsFixed(0)} $currencie',
                ),
                const SizedBox(height: 8),
                _row(
                  Icons.account_balance_wallet,
                  'Montant crédité',
                  '${received.toStringAsFixed(0)} $currencie',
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
    String? smsLink,
    double? fees,
    double? amountReceived,
  }) async {
    final currencie = Provider.of<CombineProvider>(
      context,
      listen: false,
    ).currencie;
    final provider = _matchedService?['provider']?.toString();
    final countryIso2 = _matchedService?['country_iso2']?.toString();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        Timer? pollTimer;
        // 'pending' | 'success' | 'error' | 'timeout'
        String pollStatus = 'pending';

        return StatefulBuilder(
          builder: (ctx, setState) {
            pollTimer ??= transactionId == null
                ? null
                : Timer.periodic(const Duration(seconds: 15), (_) async {
                    final res = await _db.checkPixelInnovStatus(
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

            // Timeout automatique après 10 minutes (40 × 15 s)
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
                      'Dépôt initié',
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
                        Icons.account_balance_wallet,
                        'Montant crédité',
                        '${amountReceived.toStringAsFixed(0)} $currencie',
                        highlight: true,
                      ),
                    ],
                  ],
                  if (smsLink != null && smsLink.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: () async {
                        final uri = Uri.parse(smsLink);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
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
                                'Appuyer pour ouvrir le lien de validation SMS',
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
                        provider,
                        countryIso2,
                        ctx,
                        operationType: _matchedService?['operation_type']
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
                  // Indicateur de statut du polling
                  if (transactionId != null) ...[
                    const SizedBox(height: 14),
                    _pollStatusWidget(pollStatus),
                  ],
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    pollTimer?.cancel();
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomePage()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pollStatus == 'success'
                        ? Colors.green
                        : Theme.of(context).colorScheme.primary,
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
      default: // pending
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

  Widget _row(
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
              fontSize: 13,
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
  }) => _row(icon, label, value, highlight: highlight);

  @override
  Widget build(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final currencie = combineProvider.currencie;
    final colorScheme = Theme.of(context).colorScheme;
    final imageUrl = widget.operator['image']?.toString() ?? '';
    final amountMin = _matchedService?['amount_min'];
    final amountMax = _matchedService?['amount_max'];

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
        child: _isLoadingService
            ? Center(
                child: CircularProgressIndicator(color: colorScheme.primary),
              )
            : _serviceError != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 56,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _serviceError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _fetchMatchingService,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    const Solde(),

                    // En-tête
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
                            color: Colors.black.withOpacity(0.05),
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
                                color: colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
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
                                    'Dépôt — $_operatorName',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Robus',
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
                                    color: Colors.black.withOpacity(0.1),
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
                                    Icons.account_balance_wallet_rounded,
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
                            color: Colors.black.withOpacity(0.08),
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
                            // Numéro mobile money
                            Text(
                              'Votre numéro $_operatorName :',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: _inputDecor(
                                hint: 'Ex: 0000000000',
                                icon: Icons.phone,
                                colorScheme: colorScheme,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Veuillez entrer votre numéro $_operatorName';
                                }
                                if (v.trim().length < 8) {
                                  return 'Numéro invalide (min 8 chiffres)';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 20),

                            // Montant
                            Text(
                              'Montant à déposer ($currencie) :',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface.withOpacity(0.8),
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
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Veuillez entrer un montant';
                                }
                                final amount = double.tryParse(v) ?? 0;
                                if (amount <= 0) {
                                  return 'Montant invalide';
                                }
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
                              _calcPreviewLoading(colorScheme),
                            ] else if (_calcResult != null) ...[
                              const SizedBox(height: 16),
                              _calcPreview(currencie),
                            ],

                            // Bandeau confirmation selon opérateur + pays
                            if (_matchedService != null)
                              Builder(
                                builder: (_) {
                                  final provider = _matchedService!['provider']
                                      ?.toString();
                                  final iso2 = _matchedService!['country_iso2']
                                      ?.toString();
                                  final banner =
                                      PixelConfirmHelper.buildFormBanner(
                                        provider,
                                        iso2,
                                        context,
                                        operationType:
                                            _matchedService!['operation_type']
                                                ?.toString(),
                                      );
                                  return banner is SizedBox
                                      ? const SizedBox.shrink()
                                      : Padding(
                                          padding: const EdgeInsets.only(
                                            top: 16,
                                          ),
                                          child: banner,
                                        );
                                },
                              ),

                            // Champ OTP si requis par le service
                            if (_requiresOtp) ...[
                              const SizedBox(height: 16),
                              Text(
                                'Code OTP (${_confirmInfo?.ussdCode ?? ''}) :',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface.withOpacity(0.8),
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
                                        Icons.download_rounded,
                                        color: Colors.white,
                                      ),
                                label: Text(
                                  _isLoading
                                      ? 'Traitement...'
                                      : 'Déposer maintenant',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  disabledBackgroundColor: colorScheme.primary
                                      .withOpacity(0.6),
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

  Widget _calcPreviewLoading(ColorScheme colorScheme) {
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
              color: colorScheme.primary,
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
    final credited = (_calcResult!['amount_received'] as num).toDouble();
    final feePct = (_calcResult!['total_fee_pct'] as num).toDouble();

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
            'Montant crédité sur votre wallet',
            '${credited.toStringAsFixed(0)} $currencie',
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
}
