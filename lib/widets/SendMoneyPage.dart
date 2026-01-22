import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/CustomTextField.dart';
import 'package:robus/widets/custom_payment_button.dart';
import 'package:robus/widets/decimal.dart';
import 'package:robus/widets/fee_row.dart';
import 'package:robus/widets/lock.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';

class SendMoneyPage extends StatefulWidget {
  final String walletId;
  final String? user;
  final String? name;

  const SendMoneyPage({Key? key, required this.walletId, this.user, this.name})
    : super(key: key);

  @override
  State<SendMoneyPage> createState() => _SendMoneyPageState();
}

class _SendMoneyPageState extends State<SendMoneyPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  TextEditingController phone = TextEditingController();
  TextEditingController full_name_push = TextEditingController();
  TextEditingController montantEnvoyer = TextEditingController();
  TextEditingController montantRecevoir = TextEditingController();
  bool _isLoading = false; 
  double frais = 0.0;
  double frais1 = 0.0;

  @override
  void initState() {
    super.initState();
    phone.text = widget.walletId;
  }

  // CORRECTION DE LA MÉTHODE search
  Future<void> search({bool isReceived = false}) async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);

    try {
      final amount = isReceived ? montantRecevoir.text : montantEnvoyer.text;
      
      if (amount.isEmpty) {
        setState(() {
          frais = 0.0;
          frais1 = 0.0;
          if (isReceived) montantEnvoyer.text = '';
          else montantRecevoir.text = '';
        });
        return;
      }

      // Appeler l'API de recherche pour Robus
      final data = await _databaseHelper.search(
        'Robus', // Nom du service
        amount,
        walletId: widget.walletId,
      );

      if (data['success'] == true) {
        
        frais = double.tryParse(data['data']['amount_pay']?.toString() ?? '0') ?? 0.0;
        frais1 = double.tryParse(data['data']['amount_send']?.toString() ?? '0') ?? 0.0;
        
        if (!isReceived) {
          // Calcul du montant à recevoir : montant envoyé - frais
          final montantEnvoye = double.tryParse(montantEnvoyer.text) ?? 0;
          final montantRecu = montantEnvoye - frais;
          montantRecevoir.text = montantRecu.toStringAsFixed(2);
        } else {
          // Calcul du montant à envoyer : montant à recevoir + frais
          final montantRecu = double.tryParse(montantRecevoir.text) ?? 0;
          final montantEnvoye = montantRecu + frais;
          montantEnvoyer.text = montantEnvoye.toStringAsFixed(2);
        }
        
        setState(() {});
      } else {
        Toast().errorToast(context, data['message'] ?? 'Erreur de calcul');
      }
    } catch (e) {
      Toast().errorToast(context, 'Erreur de connexion');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // VERSION ALTERNATIVE SI LA PREMIÈRE NE FONCTIONNE PAS
  Future<void> searchAlternative({bool isReceived = false}) async {
    setState(() => _isLoading = true);

    try {
      final amount = isReceived ? montantRecevoir.text : montantEnvoyer.text;
      
      if (amount.isEmpty) {
        setState(() {
          frais = 0.0;
          frais1 = 0.0;
          if (isReceived) montantEnvoyer.text = '';
          else montantRecevoir.text = '';
        });
        return;
      }

      // Essayer avec différents endpoints
      Map<String, dynamic> data;
      
      // Essayer d'abord avec 'Robus'
      data = await _databaseHelper.search(
        'Robus',
        amount,
        walletId: widget.walletId,
      );

      // Si échec, essayer avec 'received_robus'
      if (data['success'] != true) {
        data = await _databaseHelper.search(
          'received_robus',
          amount,
          walletId: widget.walletId,
        );
      }

      if (data['success'] == true) {
        final amountPay = double.tryParse(data['data']['amount_pay']?.toString() ?? '0') ?? 0.0;
        final amountSend = double.tryParse(data['data']['amount_send']?.toString() ?? '0') ?? 0.0;
        final amountReceive = data['data']['amount_receive']?.toString() ?? '0';
        
        frais = amountPay;
        frais1 = amountSend;
        
        if (!isReceived) {
          montantRecevoir.text = amountReceive;
        } else {
          montantEnvoyer.text = amountReceive;
        }
        
        setState(() {});
      } else {
        // Calcul manuel si l'API ne répond pas
        // _calculateManually(isReceived: isReceived);
      }
    } catch (e) {
      debugPrint('Erreur: $e');
      // _calculateManually(isReceived: isReceived);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Calcul manuel en cas d'échec API
  void _calculateManually({required bool isReceived}) {
    try {
      final tauxFrais = 0.02; // 2% de frais (à ajuster selon vos besoins)
      
      if (!isReceived) {
        final montant = double.tryParse(montantEnvoyer.text) ?? 0;
        frais = montant * tauxFrais;
        if (frais < 100) frais = 100; // Frais minimum
        if (frais > 2000) frais = 2000; // Frais maximum
        frais1 = frais;
        final montantRecu = montant - frais;
        montantRecevoir.text = montantRecu.toStringAsFixed(2);
      } else {
        final montant = double.tryParse(montantRecevoir.text) ?? 0;
        frais = montant * tauxFrais / (1 - tauxFrais);
        if (frais < 100) frais = 100;
        if (frais > 2000) frais = 2000;
        frais1 = frais;
        final montantEnvoye = montant + frais;
        montantEnvoyer.text = montantEnvoye.toStringAsFixed(2);
      }
      
      setState(() {});
    } catch (e) {
      Toast().errorToast(context, 'Erreur de calcul');
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (montantEnvoyer.text.isEmpty) {
        Toast().errorToast(context, 'Veuillez entrer un montant');
        return;
      }
      
      Helper.nextPage(
        context,
        Lock(
          img: '',
          name: widget.name,
          type: 'Envoi',
          phoneEnvoyer: phone.text,
          montantEnvoyer: montantEnvoyer.text,
          providerEnvoiId: 9,
          nameFacture: null,
          identifiantFacture: null,
          montantFacture: null,
          offreFacture: null,
          typeChoixFacture: null,
          providerFactureId: null,
          fullName: full_name_push.text.isEmpty ? widget.user : full_name_push.text,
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
          phoneCredit: null,
          montantCredit: null,
          providerCreditId: null,
          countryCommanderId: null,
          countryCreditId: null,
          countryEnvoyerId: null,
          countryFactureId: null,
          countryRechargementId: null,
          countryVirementId: null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                              Icons.send,
                              color: colorScheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.name ?? 'Robus',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Transfert d\'argent',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ],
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
                  child: _buildTransactionForm(combineProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _buildReadonlyInfo({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade700),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionForm(CombineProvider combineProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReadonlyInfo(
            label: 'Numéro du wallet',
            value: widget.walletId,
            icon: Icons.account_balance_wallet,
          ),

          const SizedBox(height: 12),

          _buildReadonlyInfo(
            label: 'Nom & Prénom',
            value: widget.user ?? '-',
            icon: Icons.person,
          ),

          const SizedBox(height: 12),
          
          // Champ Montant à envoyer
          Stack(
            children: [
              CustomTextField(
                controller: montantEnvoyer,
                label: 'Montant à envoyer ${combineProvider.currencie}',
                keyboardType: Decimal().keyboardType,
                inputFormatters: Decimal().inputFormatters,
                onChanged: (value) {
                  if (value.isEmpty) {
                    setState(() {
                      montantRecevoir.text = '';
                      frais = 0.0;
                      frais1 = 0.0;
                    });
                    return;
                  }
                  // Utiliser un délai pour éviter trop d'appels API
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (mounted && montantEnvoyer.text == value) {
                      search(isReceived: false);
                    }
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le champ ne peut pas être vide!';
                  }
                  final montant = double.tryParse(value) ?? 0;
                  if (montant < 100) {
                    return 'Minimum 100 ${combineProvider.currencie}';
                  }
                  if (montant > 1000000) {
                    return 'Maximum 1,000,000 ${combineProvider.currencie}';
                  }
                  return null;
                },
              ),
              if (_isLoading)
                Positioned(
                  right: 10,
                  top: 15,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Champ Montant à recevoir
          Stack(
            children: [
              CustomTextField(
                controller: montantRecevoir,
                label: 'Montant à recevoir',
                readOnly: true,
                keyboardType: Decimal().keyboardType,
                onChanged: (value) {
                  if (value.isEmpty) {
                    setState(() {
                      montantEnvoyer.text = '';
                      frais = 0.0;
                      frais1 = 0.0;
                    });
                    return;
                  }
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (mounted && montantRecevoir.text == value) {
                      search(isReceived: true);
                    }
                  });
                },
              ),
              if (_isLoading)
                Positioned(
                  right: 10,
                  top: 15,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 24),

          _buildFeesDetails(combineProvider),


          const SizedBox(height: 16),

          // Bouton de paiement
          CustomPaymentButton(
            onPressed: _submit,
            label: 'Valider le transfert',
            icon: Icons.send,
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
              label:  "* Frais d'envoi : ",
              value: '$frais ${combineProvider.currencie}',
            ),
        ],
      ),
    );
  }

}