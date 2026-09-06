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

const _mzFlags = {
  'CI': '🇨🇮',
  'SN': '🇸🇳',
  'ML': '🇲🇱',
  'BF': '🇧🇫',
  'BJ': '🇧🇯',
  'TG': '🇹🇬',
  'CM': '🇨🇲',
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
  final DatabaseHelper _db = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();

  final _senderPhoneCtrl = TextEditingController();
  final _recipientPhoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  // Pays et opérateurs Cash Out (expéditeur)
  bool _isLoadingSenderServices = true;

  // Expéditeur (pays + opérateur verrouillés, auto-sélectionnés depuis le profil)
  Map<String, dynamic>? _senderCountry;
  Map<String, dynamic>? _senderOperator;

  // Validation du numéro destinataire
  bool _recipientPhoneError = false;

  // Calcul des frais
  bool _isCalculating = false;
  Map<String, dynamic>? _calcResult;
  Timer? _debounce;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadSenderServices();
  }

  PixelConfirmInfo? get _senderConfirmInfo => _senderOperator == null
      ? null
      : PixelConfirmHelper.getInfo(
          _senderOperator!['provider']?.toString(),
          _senderCountry?['country_iso2']?.toString(),
          operationType: 'Cash Out',
        );

  bool get _requiresOtp => _senderConfirmInfo?.requiresAppOtp ?? false;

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

      // 1. Trouver le pays de l'expéditeur (selon le profil utilisateur)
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
      // Fallback par nom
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
      matched ??= countries.isNotEmpty
          ? Map<String, dynamic>.from(countries.first)
          : null;

      // 2. Récupérer la liste des opérateurs pour ce pays
      final providers = List<dynamic>.from(matched?['providers'] ?? []);

      final recipientProvider = widget.recipientService['provider']?.toString();
      Map<String, dynamic>? selectedOperator;
      if (recipientProvider != null && recipientProvider.isNotEmpty) {
        for (final op in providers) {
          if (op['provider']?.toString() == recipientProvider) {
            selectedOperator = Map<String, dynamic>.from(op);
            break;
          }
        }
      }
      // Si Wave n'est pas trouvé, prendre le premier (MTN)
      selectedOperator ??= providers.isNotEmpty
          ? Map<String, dynamic>.from(providers.first)
          : null;

      setState(() {
        _isLoadingSenderServices = false;
        _senderCountry = matched;
        _senderOperator = selectedOperator; // ← sera Wave si trouvé
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingSenderServices = false);
    }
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
    if (_senderOperator == null) return;
    setState(() {
      _isCalculating = true;
      _calcResult = null;
    });
    final result = await _db.calculateMobileZoneTransfer(
      senderServiceId: _senderOperator!['service_id'] as int,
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

    final confirmed = await _showConfirmDialog(amount);
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      final result = await _db.initiateMobileZoneTransfer(
        senderServiceId: _senderOperator!['service_id'] as int,
        senderPhone: _senderPhoneCtrl.text.trim(),
        recipientServiceId: widget.recipientService['service_id'] as int,
        recipientPhone: _recipientPhoneCtrl.text.trim(),
        amount: amount,
        omOtp: _requiresOtp ? _otpCtrl.text.trim() : null,
      );

      if (result['status'] == true) {
        final msg = result['message']?.toString().trim() ?? '';
        await _showResultDialog(
          message: msg.isNotEmpty ? msg : 'Transfert initié avec succès',
          transactionId: result['transaction_id']?.toString(),
          fees: (result['fees'] as num?)?.toDouble(),
          amountReceived: (result['amount_received'] as num?)?.toDouble(),
        );
      } else {
        final errMsg = (result['message']?.toString().trim() ?? '').isNotEmpty
            ? result['message'].toString()
            : (result['errors']?.toString().trim() ?? '').isNotEmpty
            ? result['errors'].toString()
            : 'Erreur lors du transfert';
        Toast().errorToast(context, errMsg);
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
                  Icons.flag,
                  'Expéditeur',
                  '${_mzFlags[_senderCountry!['country_iso2']?.toString().toUpperCase()] ?? '🌍'}  ${_senderCountry!['country'] ?? ''}',
                ),
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.phone_android,
                  'Opérateur expéditeur',
                  _senderOperator!['provider'] ?? '',
                ),
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.phone,
                  'N° expéditeur',
                  _senderPhoneCtrl.text,
                ),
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
                  _recipientPhoneCtrl.text,
                ),
                const Divider(height: 16),
                _confirmRow(
                  Icons.money,
                  'Montant',
                  '${amount.toStringAsFixed(0)} $currencie',
                ),
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.money_off,
                  'Frais (${feePct.toStringAsFixed(1)}%)',
                  '${fees.toStringAsFixed(0)} $currencie',
                ),
                const SizedBox(height: 6),
                _confirmRow(
                  Icons.account_balance_wallet,
                  'Montant reçu',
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
    double? fees,
    double? amountReceived,
  }) async {
    final currencie = Provider.of<CombineProvider>(
      context,
      listen: false,
    ).currencie;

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
                        '${amountReceived.toStringAsFixed(0)} $currencie',
                        highlight: true,
                      ),
                    ],
                  ],
                  // Action requise côté expéditeur pour valider le débit
                  Builder(
                    builder: (bCtx) {
                      final banner = PixelConfirmHelper.buildResultBanner(
                        _senderOperator?['provider']?.toString(),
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
                  onPressed: () {
                    pollTimer?.cancel();
                    Navigator.of(ctx).pop();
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
                        'Expéditeur (votre compte mobile money)',
                        Icons.person_outline,
                        Colors.indigo.shade600,
                      ),
                      const SizedBox(height: 14),

                      if (_isLoadingSenderServices)
                        const Center(child: CircularProgressIndicator())
                      else ...[
                        _buildCountrySelector(scheme),
                        const SizedBox(height: 12),
                        _buildSenderOperatorChips(scheme),
                        const SizedBox(height: 12),
                        _buildPhoneField(
                          controller: _senderPhoneCtrl,
                          label: 'Votre numéro de téléphone *',
                          hint: 'Ex: 0700000000',
                          icon: Icons.phone,
                          scheme: scheme,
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
                            _senderOperator!['provider']?.toString(),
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
                              hintStyle: TextStyle(color: Colors.grey.shade400),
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
    final operatorName = widget.recipientService['provider'] ?? '—';
    final operatorImage = widget.recipientService['image']?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Opérateur du destinataire (utilisé pour l\'envoi)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              if (operatorImage.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    operatorImage,
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, e, s) => Icon(
                      Icons.phone_android,
                      color: Colors.grey.shade400,
                      size: 26,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.phone_android,
                  color: Colors.grey.shade400,
                  size: 26,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  operatorName,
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

  Widget _buildOperatorDisplay(ColorScheme scheme) {
    final operatorName = _senderOperator?['provider']?.toString() ?? '—';
    final operatorImage = _senderOperator?['image']?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Votre opérateur mobile',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              if (operatorImage.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    operatorImage,
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, e, s) => Icon(
                      Icons.phone_android,
                      color: Colors.grey.shade400,
                      size: 26,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.phone_android,
                  color: Colors.grey.shade400,
                  size: 26,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  operatorName,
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
            '${received.toStringAsFixed(0)} $currencie',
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
