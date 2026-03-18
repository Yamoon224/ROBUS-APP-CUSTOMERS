import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/config.dart';
import 'package:robus/views/home.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/solde.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../constant.dart';
import '../../db/databaseHelper.dart';
import '../../widets/toast.dart';

class SendOperatorPage extends StatefulWidget {
  final Map<String, dynamic> item;

  const SendOperatorPage({super.key, required this.item});

  @override
  State<SendOperatorPage> createState() => _SendOperatorPageState();
}

class _SendOperatorPageState extends State<SendOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _amountToReceiveController =
      TextEditingController();

  // Variables pour les calculs
  double _fees = 0.0;
  double _amountToReceive = 0.0;

  double _feesConversion = 0.0;
  double _amountToReceiveConversion = 0.0;
  double _amountConversion = 0.0;

  bool _isLoading = false;
  bool _isCalculating = false;
  String _paiementSend = '';
  String _paymentMethodInfo = '';

  // Variables pour Paystack
  String? _transactionReference;
  bool _isProcessingPayment = false;
  Timer? _debounceTimer;

  late CombineProvider _combineProvider;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _phoneController.dispose();
    _amountController.dispose();
    _amountToReceiveController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _combineProvider = Provider.of<CombineProvider>(context);
  }

  void _onAmountChanged() {
    _debounceTimer?.cancel();

    if (_amountController.text.isEmpty) {
      _resetAmounts();
      return;
    }

    final amount = double.tryParse(_amountController.text) ?? 0;

    if (amount <= 0) {
      _resetAmounts();
      return;
    }

    // Mise à jour immédiate de l'UI
    setState(() {
      _isCalculating = true;
    });

    // Débounce pour les appels API
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        _calculateFeesAndAmounts(amount);
      }
    });
  }

  void _resetAmounts() {
    if (mounted) {
      setState(() {
        _fees = 0.0;
        _amountToReceive = 0.0;
        _amountConversion = 0.0;
        _paiementSend = '';
        _paymentMethodInfo = '';
        _isCalculating = false;
      });
    }
  }

  Future<void> _calculateFeesAndAmounts(double amount) async {
    if (!mounted) return;

    try {
      if (widget.item['name'] == "Paystack") {
        await _calculatePaystackAmounts(amount);
      } else if (widget.item['name'] == "Pixel Innov") {
        await _calculatePixelInnovAmounts(amount);
      } else {
        await _calculateStandardAmounts(amount);
      }
    } catch (e) {
      debugPrint('Erreur de calcul: $e');
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  Future<void> _calculatePaystackAmounts(double amount) async {
    try {
      final res = await _databaseHelper.search(
        'reload_uv',
        _amountController.text,
      );

      final data = res['data'];
      if (!mounted) return;

      setState(() {
        // Frais (number)
        _fees = double.tryParse(data['amount_pay']?.toString() ?? '0') ?? 0;
        _feesConversion =
            double.tryParse(data['amount_pay_cfa']?.toString() ?? '0') ?? 0;
        _amountToReceive =
            double.tryParse(data['amount_send']?.toString() ?? '0') ?? 0;
        _amountToReceiveConversion =
            double.tryParse(data['amount_send_cfa']?.toString() ?? '0') ?? 0;
        _amountConversion =
            double.tryParse(data['amount_cfa']?.toString() ?? '0') ?? 0;
        // Message informatif (string)
        _paymentMethodInfo = data['amount_receive']?.toString() ?? '';

        _isCalculating = false;
      });
    } catch (e) {
      print('❌ Erreur: $e');
      _calculateDefaultPaystackFees(amount);
    }
  }

  void _calculateDefaultPaystackFees(double amount) {
    double fees = 0;

    // Frais Paystack officiels
    if (amount >= 1000) {
      fees = amount * 0.015;
      if (fees > 2000) fees = 2000;
    } else {
      // Frais minimum pour les petits montants
      fees = max(amount * 0.02, 50);
    }

    if (mounted) {
      setState(() {
        _fees = fees;
        _amountToReceive = amount - fees;
        _paymentMethodInfo = 'Paiement par carte bancaire ou mobile money';
        _isCalculating = false;
      });
    }
  }

  Future<void> _calculatePixelInnovAmounts(double amount) async {
    try {
      final data = await _databaseHelper.search(
        'reload_pixel_in_uv',
        _amountController.text,
      );

      if (mounted) {
        setState(() {
          _fees =
              double.tryParse(data['data']['amount_pay']?.toString() ?? '0') ??
              0;
          _paiementSend = data['data']['amount_receive']?.toString() ?? '';
          _amountToReceive =
              double.tryParse(data['data']['amount_send']?.toString() ?? '0') ??
              0;
          _paymentMethodInfo = 'Paiement par Mobile Money uniquement';
          _isCalculating = false;
        });
      }
    } catch (e) {
      // Frais par défaut pour Pixel Innov
      if (mounted) {
        setState(() {
          _fees = amount * 0.02; // 2% de frais
          _amountToReceive = amount - _fees;
          _paymentMethodInfo = 'Paiement par Mobile Money uniquement';
          _isCalculating = false;
        });
      }
    }
  }

  Future<void> _calculateStandardAmounts(double amount) async {
    if (mounted) {
      setState(() {
        _fees = amount * 0.015;
        _amountToReceive = amount - _fees;
        _paymentMethodInfo = 'Paiement standard';
        _isCalculating = false;
      });
    }
  }

  // Widget pour l'affichage des frais
  Widget _buildFeesDisplay() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          if (_isCalculating)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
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
                  const SizedBox(width: 8),
                  Text(
                    'Calcul en cours...',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          else if (_amountController.text.isNotEmpty)
            Column(
              children: [
                _buildFeeRow(
                  'Frais de service :',
                  '${_fees} ${_combineProvider.currencie}',
                  Icons.money_off,
                ),
                const SizedBox(height: 8),
                _buildFeeRow(
                  'Montant à recevoir :',
                  '${_amountToReceive} ${_combineProvider.currencie}',
                  Icons.money,
                  isHighlighted: true,
                ),
                if (_paymentMethodInfo.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _paymentMethodInfo,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            )
          else
            Container(
              child: Text(
                'Entrez un montant pour voir les détails de la transaction ',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeeRow(
    String label,
    String value,
    IconData icon, {
    bool isHighlighted = false,
  }) {
    return Container(
      decoration: isHighlighted
          ? BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade100),
            )
          : null,
      padding: isHighlighted ? const EdgeInsets.all(8) : EdgeInsets.zero,
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: isHighlighted ? Colors.green.shade700 : Colors.grey.shade600,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isHighlighted
                    ? Colors.green.shade800
                    : Colors.grey.shade700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isHighlighted ? Colors.green.shade800 : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // Reste du code inchangé...
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0;

    if (amount > 1000000) {
      Toast().errorToast(context, 'Le montant maximum est de 1,000,000');
      return;
    }

    final bool confirm = await _showConfirmationDialog(amount);
    if (!confirm) return;

    if (widget.item['name'] == "Paystack") {
      await _initiatePaystackPayment(_amountConversion , amount);
    } else {
      await _initiatePixelnnovPayment(_amountConversion , amount);
    }
  }

  Future<void> _initiatePaystackPayment(double amount , double amount_senders) async {
    setState(() => _isProcessingPayment = true);

    try {
      // 1. Générer une référence de transaction
      _transactionReference = await _generateTransactionReference();

      // 2. Créer la transaction en attente dans la base de données
      final transactionData = {
        'reference': _transactionReference!,
        'amount': amount,
        'phone': _combineProvider.user['phone'],
        'operator': widget.item['name'],
        'fees': _fees,
        'amount_to_receive': amount - _fees,
        'status': 'pending',
        'type': 'operator_recharge',
        'user_id': _combineProvider.user['id'],
        'wallet_id': _combineProvider.wallet,
        'indicative': _combineProvider.user['indicative'],
      };

      await _databaseHelper.saveTransaction(transactionData);

      // 3. Initialiser le paiement Paystack
      final email =
          _combineProvider.user['email'] ?? _combineProvider.user['phone'];
      if (email.isEmpty) {
        Toast().errorToast(
          context,
          'Email ou numero est requis pour le paiement',
        );
        setState(() => _isProcessingPayment = false);
        return;
      }


      final paystackResult = await _databaseHelper.initiatePaystackPayment(
        amount: amount,
        email: email,
        reference: _transactionReference!,
        metadata: {
          'amount_normal': amount_senders,
          'phone': _combineProvider.user['phone'],
          'operator': widget.item['name'],
          'type': 'operator_recharge',
          'user_id': _combineProvider.user['id'].toString(),
          'wallet_id': _combineProvider.wallet.toString(),
        },
        callbackUrl: '${path}payment/callback',
      );

      if (paystackResult['status'] == true) {
        // 4. Ouvrir l'interface de paiement Paystack
        final authorizationUrl = paystackResult['data']['authorization_url'];
        await _launchPaystackPayment(authorizationUrl);
      } else {
        Toast().errorToast(
          context,
          paystackResult['message'] ?? 'Erreur de paiement',
        );
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur: ${e.toString()}');
    } finally {
      setState(() => _isProcessingPayment = false);
    }
  }

  Future<void> _initiatePixelnnovPayment(double amount, double amount_senders) async {
    setState(() => _isProcessingPayment = true);

    try {
      // 1. Générer une référence de transaction
      _transactionReference = await _generateTransactionReference();

      // 2. Créer la transaction en attente dans la base de données
      final transactionData = {
        'reference': _transactionReference!,
        'amount': amount,
        'phone': _combineProvider.user['phone'],
        'operator': widget.item['name'],
        'fees': _fees,
        'amount_to_receive': amount - _fees,
        'status': 'pending',
        'type': 'operator_recharge',
        'user_id': _combineProvider.user['id'],
        'wallet_id': _combineProvider.wallet,
        'indicative': _combineProvider.user['indicative'],
      };

      await _databaseHelper.saveTransaction(transactionData);

      // 3. Initialiser le paiement Paystack
      final phone = _combineProvider.user['phone'] ?? '';
      if (phone.isEmpty) {
        Toast().errorToast(context, 'Nemeor requis pour le paiement');
        setState(() => _isProcessingPayment = false);
        return;
      }

      final paystackResult = await _databaseHelper.initiatePixelInnovPayment(
        amount: amount,
        phone: phone,
        reference: _transactionReference!,
        metadata: "Tets",
        callbackUrl: '${path}payment/callback',
      );

      if (paystackResult['status'] == true) {
        // 4. Ouvrir l'interface de paiement Paystack
        final authorizationUrl = paystackResult['data'];
        await _launchPixelInnovPayment(authorizationUrl);
      } else {
        Toast().errorToast(
          context,
          paystackResult['message'] ?? 'Erreur de paiement',
        );
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur: ${e.toString()}');
    } finally {
      setState(() => _isProcessingPayment = false);
    }
  }

  Future<String> _generateTransactionReference() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = _generateRandomString(8).toUpperCase();
    return 'ROBUS_${timestamp}_$random';
  }

  String _generateRandomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  Future<void> _launchPixelInnovPayment(String authorizationUrl) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaystackPaymentScreen(
          authorizationUrl: authorizationUrl,
          reference: _transactionReference!,
        ),
      ),
    );

    if (result != null && result == true) {
      // Paiement réussi, vérifier la transaction
      await _verifyAndProcessTransaction();
    } else {
      // Paiement annulé ou échoué
      await _verifyAndProcessTransaction();
    }
  }

  Future<void> _launchPaystackPayment(String authorizationUrl) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaystackPaymentScreen(
          authorizationUrl: authorizationUrl,
          reference: _transactionReference!,
        ),
      ),
    );

    if (result != null && result == true) {
      // Paiement réussi, vérifier la transaction
      await _verifyAndProcessTransaction();
    } else {
      // Paiement annulé ou échoué
      await _verifyAndProcessTransaction();
    }
  }

  Future<void> _verifyAndProcessTransaction() async {
    setState(() => _isLoading = true);

    try {
      // Vérifier la transaction avec le backend
      final verificationResult = await _databaseHelper
          .verifyPaystackTransaction(reference: _transactionReference!);

      if (verificationResult['status'] == 'success') {
        // Transaction vérifiée avec succès
        final transactionData = verificationResult['paystack_data'];
        if (transactionData['status'] == 'success') {
          // Paiement réussi, procéder à la recharge
          Toast().successToast(context, 'Recharge effectuée avec succès');
          // 🔥 Redirection vers la Home
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomePage()),
            (route) => false,
          );
        } else {
          Toast().errorToast(
            context,
            'Paiement échoué: ${transactionData['gateway_response']}',
          );
        }
      } else {
        Toast().errorToast(
          context,
          'Impossible de vérifier le paiement annulé',
        );
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur de vérification: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<bool> _showConfirmationDialog(double amount) async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.payment, color: Theme.of(context).primaryColor),
                const SizedBox(width: 10),
                Text('Confirmer l\'achat d\'UV'),
              ],
            ),
            content: Container(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Montant à payer:',
                    '${amount} ${_combineProvider.currencie}',
                    Icons.money,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Frais:',
                    '${_fees}  ${_combineProvider.currencie}',
                    Icons.money_off,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Montant à recevoir:',
                    '${_amountToReceive} ${_combineProvider.currencie}',
                    Icons.money,
                    isHighlighted: true,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Numéro:',
                    '${_combineProvider.user['phone']}',
                    Icons.phone,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Wallet:',
                    '${_combineProvider.wallet}',
                    Icons.wallet,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'Annuler',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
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

  Widget _buildInfoRow(
    String label,
    String value,
    IconData icon, {
    bool isHighlighted = false,
  }) {
    return Container(
      decoration: isHighlighted
          ? BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.green.shade100),
            )
          : null,
      padding: isHighlighted ? const EdgeInsets.all(8) : EdgeInsets.zero,
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isHighlighted ? Colors.green.shade800 : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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

              // En-tête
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
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.phone_android_rounded,
                              color: Theme.of(context).colorScheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              Text(
                                'Achat UV',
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
                          child: Image.network(
                            widget.item['image'] ?? '',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.phone_android_rounded,
                                color: Theme.of(context).colorScheme.primary,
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
                      // Champ montant
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Montant à recharger (${_combineProvider.currencie}):',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.8),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              hintText: 'Ex: 10000',
                              hintStyle: TextStyle(color: Colors.grey.shade500),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              prefixIcon: Icon(
                                Icons.money,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              suffixIcon: _isCalculating
                                  ? Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer un montant';
                              }
                              final amount = double.tryParse(value) ?? 0;

                              if (amount > 1000000) {
                                return 'Maximum 1,000,000 ${_combineProvider.currencie}';
                              }
                              return null;
                            },
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Affichage des frais et montants
                      _buildFeesDisplay(),

                      const SizedBox(height: 24),

                      // Bouton de paiement
                      if (_isProcessingPayment || _isLoading)
                        Center(
                          child: Column(
                            children: [
                              CircularProgressIndicator(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _isProcessingPayment
                                    ? 'Initialisation du paiement...'
                                    : 'Traitement en cours...',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        CustomPaymentButton(
                          onPressed: _submit,
                          label: 'Recharger maintenant',
                          icon: Icons.payment_rounded,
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
}

// Écran de paiement Paystack (WebView)
class PaystackPaymentScreen extends StatefulWidget {
  final String authorizationUrl;
  final String reference;

  const PaystackPaymentScreen({
    super.key,
    required this.authorizationUrl,
    required this.reference,
  });

  @override
  State<PaystackPaymentScreen> createState() => _PaystackPaymentScreenState();
}

class _PaystackPaymentScreenState extends State<PaystackPaymentScreen> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => setState(() => _loading = false),
          onNavigationRequest: (request) {
            if (request.url.contains('callback') ||
                request.url.contains('payment/callback')) {
              Navigator.of(context).pop(true);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.authorizationUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement sécurisé'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            Container(
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 16),
                    const Text('Chargement de l\'interface de paiement...'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
