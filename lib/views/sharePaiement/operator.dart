import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:robus/config.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

class SharePaiementOperatorPage extends StatefulWidget {
  const SharePaiementOperatorPage({super.key});

  @override
  State<SharePaiementOperatorPage> createState() =>
      _SharePaiementOperatorPageState();
}

class _SharePaiementOperatorPageState extends State<SharePaiementOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _amountToReceiveController =
      TextEditingController();
  double _fees = 0.0;
  bool _isLoading = false;
  bool _isCalculating = false;
  double frais = 0.0;
  String paiementSend = '';
  double paiementReceived = 0.0;
  double paiementCfa = 0.0;
  late CombineProvider _combineProvider;
  // Variables pour Paystack
  String? _transactionReference;
  bool _isProcessingPayment = false;
  String _paymentLink = '';
  bool _linkGenerated = false;

  @override
  void initState() {
    super.initState();
    // Écouter les changements pour calcul automatique
    _amountController.addListener(_calculateAmountToReceive);
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _paymentLink));
    Toast().successToast(context, 'Lien copié dans le presse-papiers!');
  }

  Future<void> _shareOnWhatsApp() async {
    final message = _generateShareMessage();
    final whatsappUrl = Uri.parse(
      'whatsapp://send?text=${Uri.encodeComponent(message)}',
    );

    try {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (_) {
      final webUrl = Uri.parse(
        'https://wa.me/?text=${Uri.encodeComponent(message)}',
      );
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    }
  }

  String _generateShareMessage() {
    return '''
💰 Transaction Robus'
  Voici mon lien de paiement UV: $_paymentLink 

━━━━━━━━━━━━━━━━━
Téléchargez Robus pour gérer vos finances facilement!
━━━━━━━━━━━━━━━━━━''';
  }

  Future<void> search({isReceived = false}) async {
    if (_amountController.text.isNotEmpty) {
      setState(() => _isCalculating = true);
      try {
        final data = await _databaseHelper.search(
          'reload_share_uv',
          _amountController.text,
        );

        frais = double.parse('${data['data']['amount_pay']}');
        paiementSend = data['data']['amount_receive'];
        paiementCfa = double.parse('${data['data']['amount_cfa']}');
        paiementReceived = double.parse('${data['data']['amount_send']}');
      } catch (e) {
        debugPrint('Erreur lors de la recherche: $e');
      } finally {
        setState(() => _isCalculating = false);
      }
    } else {
      frais = 0.0;
      paiementCfa = 0.0;
      paiementReceived = 0.0;
      _amountController.text = '';
      setState(() {});
    }
  }

  Future<void> _calculateAmountToReceive() async {
    if (_amountController.text.isEmpty) {
      setState(() {
        _amountToReceiveController.text = '';
        _fees = 0.0;
      });
      return;
    }

    setState(() => _isCalculating = true);

    final amount = double.tryParse(_amountController.text) ?? 0;

    if (amount <= 0) {
      setState(() => _isCalculating = false);
      return;
    }

    // 🔥 Frais Paystack officiels
    double fees = 0;
    if (amount >= 1000) {
      fees = amount * 0.015;
      if (fees > 2000) fees = 2000;
    }

    setState(() {
      _fees = fees;
      _amountToReceiveController.text = (amount - fees).toStringAsFixed(0);
    });

    setState(() => _isCalculating = false);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    _amountToReceiveController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _combineProvider = Provider.of<CombineProvider>(context);
  }

  Future<void> _generatePaymentLink() async {
    // Pixel Innov actif : le lien partagé ouvre la page web Robus (Pixel Innov),
    // le payeur y saisit lui-même le montant.
    setState(() => _isProcessingPayment = true);
    final shareConfig = await _databaseHelper.getShareLinkConfig();
    if (!mounted) return;
    if (shareConfig['status'] == true &&
        shareConfig['mode'] == 'pixel' &&
        (shareConfig['link'] ?? '').toString().isNotEmpty) {
      setState(() {
        _paymentLink = shareConfig['link'].toString();
        _linkGenerated = true;
        _isProcessingPayment = false;
      });
      _showLinkGeneratedDialog();
      return;
    }
    setState(() => _isProcessingPayment = false);

    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0;


    if (amount > 1000000) {
      Toast().errorToast(context, 'Le montant maximum est de 1,000,000 FCFA');
      return;
    }

    setState(() => _isProcessingPayment = true);

    try {
      // Générer une référence
      _transactionReference = await _generateTransactionReference();

      // Obtenir le lien de paiement Paystack
      final email = _combineProvider.user['email'] ?? '';
      if (email.isEmpty) {
        Toast().errorToast(context, 'Email requis pour le paiement');
        setState(() => _isProcessingPayment = false);
        return;
      }

      final paystackResult = await _databaseHelper.initiatePaystackPayment(
        amount: paiementCfa,
        email: email,
        reference: _transactionReference!,
        metadata: {
          'amount_normal': amount,
          'phone': _combineProvider.user['phone'],
          'operator': "Paystack",
          'type': 'operator_recharge',
          'user_id': _combineProvider.user['id'].toString(),
          'wallet_id': _combineProvider.wallet.toString(),
        },
        callbackUrl: '${path}/payment/callback',
      );

      if (paystackResult['status'] == true) {
        // Récupérer le lien de paiement
        _paymentLink = paystackResult['data']['authorization_url'];

        // Enregistrer la transaction en attente
        final transactionData = {
          'reference': _transactionReference!,
          'amount': amount,
          'phone': _combineProvider.user['phone'],
          'operator': "Paystack",
          'fees': _fees,
          'amount_to_receive': amount - _fees,
          'status': 'pending',
          'type': 'operator_recharge',
          'user_id': _combineProvider.user['id'],
          'wallet_id': _combineProvider.wallet,
          'indicative': _combineProvider.user['indicative'],
          'payment_link': _paymentLink,
        };

        await _databaseHelper.saveTransaction(transactionData);

        setState(() {
          _linkGenerated = true;
        });

        // Afficher le lien généré
        _showLinkGeneratedDialog();
      } else {
        Toast().errorToast(
          context,
          paystackResult['message'] ?? 'Erreur de génération du lien',
        );
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur: ${e.toString()}');
    } finally {
      setState(() => _isProcessingPayment = false);
    }
  }

  Future<void> _sharePaymentLink() async {
    await _shareOnWhatsApp();
  }

  // Boîte de dialogue pour afficher le lien généré
  void _showLinkGeneratedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.link,
              color: Colors.green,
              size: 24,
            ), // taille responsive possible
            SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Lien de paiement',
                  style: TextStyle(
                    fontSize: 18, // taille de base
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Le lien de paiement a été généré avec succès!',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 15),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      _paymentLink,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Partagez ce lien avec vos utilisateurs pour qu\'ils effectuent le paiement.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Fermer'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _copyToClipboard();
            },
            icon: Icon(Icons.copy, size: 18),
            label: Text('Copier le lien'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
          ),
        ],
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final combineProvider = Provider.of<CombineProvider>(context);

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
        child: CustomScrollView(
          slivers: [
            // HEADER + SOLDE
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const Solde(),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 0),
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
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(
                                  (size.width * 0.03).clamp(8, 14),
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      colorScheme.primary,
                                      colorScheme.primary.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.primary.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.phone_android,
                                  color: Colors.white,
                                  size: (size.width * 0.07).clamp(
                                    22,
                                    32,
                                  ), // responsive icon
                                ),
                              ),

                              SizedBox(width: (size.width * 0.03).clamp(8, 20)),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ---- TITLE (responsive) ----
                                    Text(
                                      "Generer un lien de paiement UV",
                                      style: TextStyle(
                                        fontSize: (size.width * 0.05).clamp(
                                          18,
                                          26,
                                        ),
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.onSurface,
                                        height: 1.1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    const SizedBox(height: 5),

                                    // ---- SUBTITLE (responsive) ----
                                    Text(
                                      "Génerer un lien de paiement en quelques secondes",
                                      style: TextStyle(
                                        fontSize: (size.width * 0.035).clamp(
                                          12,
                                          16,
                                        ),
                                        color: Colors.grey.shade600,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.blue.shade700,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Information importante',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade800,
                                      height: 1.5,
                                    ),
                                    children: const [
                                      TextSpan(
                                        text:
                                            'Ce canal permet de recharger votre compte après un retrait, selon le service choisi.\n\n',
                                      ),
                                      TextSpan(
                                        text:
                                            '💰 Taux variables selon le mode de paiement :\n',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '• Mobile Money : Taux optimisés pour l\'Afrique\n',
                                      ),
                                      TextSpan(
                                        text:
                                            '• Carte bancaire : Taux standard hors Afrique\n\n',
                                      ),
                                      TextSpan(
                                        text: '📍 Recommandations :\n',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '→ En Afrique : Utilisez Mobile Money\n',
                                      ),
                                      TextSpan(
                                        text:
                                            '→ Hors Afrique : Utilisez les cartes bancaires',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            margin: const EdgeInsets.all(10),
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
                                  // Montant à envoyer
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'Montant à recharger ${combineProvider.currencie}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme.onSurface
                                                  .withOpacity(0.8),
                                            ),
                                          ),
                                          if (_isCalculating)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                left: 8,
                                              ),
                                              child: SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color:
                                                          colorScheme.primary,
                                                    ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // Montant libre
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                            width: 1,
                                          ),
                                        ),
                                        child: TextFormField(
                                          controller: _amountController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                          decoration: InputDecoration(
                                            hintText: 'Entrez le montant ',
                                            hintStyle: TextStyle(
                                              color: Colors.grey.shade500,
                                            ),
                                            border: InputBorder.none,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 16,
                                                ),
                                            prefixIcon: Container(
                                              width: 50,
                                              padding: const EdgeInsets.only(
                                                left: 16,
                                              ),
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                _combineProvider.currencie,
                                                style: TextStyle(
                                                  color: colorScheme.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          onChanged: (value) {
                                            if (value.isEmpty) {
                                              setState(() {
                                                frais = 0.0;
                                              });
                                            }

                                            search();
                                          },
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Veuillez entrer un montant';
                                            }
                                            final amount =
                                                double.tryParse(value) ?? 0;

                                            if (amount > 1000000) {
                                              return 'Maximum 1,000,000 FCFA';
                                            }
                                            return null;
                                          },
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 24),

                                  _buildFeesDetails(_combineProvider),

                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.blue.shade200,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.info_outline,
                                              color: Colors.blue.shade700,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Moyen de paiement:',
                                                softWrap: true,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.blue.shade800,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          paiementSend,
                                          softWrap: true,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey.shade800,
                                            height: 1.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 24),

                                  // Afficher le lien généré si disponible
                                  if (_linkGenerated && _paymentLink.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 16.0,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Lien de paiement généré:',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Container(
                                            padding: EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: Colors.blue.shade200,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      SelectableText(
                                                        _paymentLink,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors
                                                              .blue
                                                              .shade700,
                                                        ),
                                                        maxLines: 2,
                                                      ),
                                                      SizedBox(height: 4),
                                                      Text(
                                                        'Montant: ${_amountController.text} FCFA',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: 10),
                                                IconButton(
                                                  onPressed: _copyToClipboard,
                                                  icon: Icon(
                                                    Icons.copy,
                                                    size: 18,
                                                  ),
                                                  tooltip: 'Copier le lien',
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton.icon(
                                                  onPressed: _sharePaymentLink,
                                                  icon: Icon(
                                                    Icons.share,
                                                    size: 18,
                                                  ),
                                                  label: Text('Partager'),
                                                ),
                                              ),
                                              SizedBox(width: 10),
                                              Expanded(
                                                child: ElevatedButton.icon(
                                                  onPressed: () {
                                                    // Option: Ouvrir le lien dans le navigateur
                                                    // launchUrl(Uri.parse(_paymentLink));
                                                  },
                                                  icon: Icon(
                                                    Icons.open_in_browser,
                                                    size: 18,
                                                  ),
                                                  label: Text('Ouvrir'),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Divider(
                                            thickness: 1,
                                            color: Colors.grey.shade300,
                                            height: 24,
                                          ),
                                        ],
                                      ),
                                    ),

                                  // Bouton de recharge
                                  if (_isProcessingPayment || _isLoading)
                                    Center(
                                      child: Column(
                                        children: [
                                          CircularProgressIndicator(
                                            color: colorScheme.primary,
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            _isProcessingPayment
                                                ? 'Génération du lien en cours...'
                                                : 'Traitement en cours...',
                                            style: TextStyle(
                                              color: colorScheme.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    CustomPaymentButton(
                                      onPressed: _generatePaymentLink,
                                      label: 'Générer le lien de paiement',
                                    ),
                                ],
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
          ],
        ),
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
            label: 'Frais achat UV :',
            value: '$frais ${combineProvider.currencie}',
            icon: Icons.request_quote_outlined,
            iconColor: Colors.orange,
          ),
          FeeRow(
            label: 'Montant a recevoir :',
            value: '$paiementReceived ${combineProvider.currencie}',
            icon: Icons.credit_score_outlined,
            iconColor: Colors.green,
          ),
        ],
      ),
    );
  }
}
