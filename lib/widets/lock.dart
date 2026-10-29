// ignore_for_file: prefer_typing_uninitialized_variables, use_build_context_synchronously
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:robus/config.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/views/home.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/combine.dart';
import 'response.dart';

class Lock extends StatefulWidget {
  final img;
  final name;
  final type;
  // Envoi
  final phoneEnvoyer;
  final fullName;
  final montantEnvoyer;
  final countryEnvoyerId;
  final providerEnvoiId;
  final nameCustomer;
  final numberCustomer;
  final datePiece;
  // Facture
  final nameFacture;
  final identifiantFacture;
  final montantFacture;
  final offreFacture;
  final typeChoixFacture;
  final countryFactureId;
  final providerFactureId;
  // Transfert
  final phoneTransfert;
  final montantEnvoyerTransfert;
  final countryTransfertId;
  final providerTransfertId;
  final nameReceiver;
  final numberReceiver;
  final bankName;
  // Virement
  final phoneVirement;
  final numeroCompteVirement;
  final firstnameVirement;
  final lastnameVirement;
  final montantVirement;
  final countryVirementId;
  final providerVirementId;
  // Rechargement
  final identifiantRechargement;
  final montantRechargement;
  final nomRechargement;
  final countryRechargementId;
  final providerRechargementId;
  // Commander
  final numeroCommander;
  final numeroCarteCommander;
  final emailCommander;
  final addressCommander;
  final rectoCommander;
  final versoCommander;
  final countryCommanderId;
  final providerCommander;
  // Credit
  final phoneCredit;
  final montantCredit;
  final countryCreditId;
  final providerCreditId;
  // Retrait
  final walletId;
  final amountRetrait;
  final codeRetrait;
  // 1xbet
  final idGame;
  final amountGame;
  final fullnameGame;
  final codeGame;
  final countryGame;
  final cityGame;

  // New versements
  final bankCode;
  final guichetCode;
  final numeberAuthers;

  const Lock({
    super.key,
    this.img,
    this.fullName,
    this.name,
    this.type,
    this.phoneEnvoyer,
    this.montantEnvoyer,
    this.countryEnvoyerId,
    this.providerEnvoiId,
    this.nameCustomer,
    this.numberCustomer,
    this.datePiece,
    this.nameFacture,
    this.identifiantFacture,
    this.montantFacture,
    this.offreFacture,
    this.typeChoixFacture,
    this.countryFactureId,
    this.providerFactureId,
    this.phoneTransfert,
    this.montantEnvoyerTransfert,
    this.countryTransfertId,
    this.providerTransfertId,
    this.nameReceiver,
    this.numberReceiver,
    this.bankName,
    this.phoneVirement,
    this.numeroCompteVirement,
    this.firstnameVirement,
    this.lastnameVirement,
    this.montantVirement,
    this.countryVirementId,
    this.providerVirementId,
    this.identifiantRechargement,
    this.montantRechargement,
    this.nomRechargement,
    this.countryRechargementId,
    this.providerRechargementId,
    this.numeroCommander,
    this.numeroCarteCommander,
    this.emailCommander,
    this.addressCommander,
    this.rectoCommander,
    this.versoCommander,
    this.countryCommanderId,
    this.providerCommander,
    this.phoneCredit,
    this.montantCredit,
    this.countryCreditId,
    this.providerCreditId,
    this.walletId,
    this.amountRetrait,
    this.codeRetrait,
    // 1xbet
    this.idGame,
    this.amountGame,
    this.fullnameGame,
    this.codeGame,
    this.countryGame,
    this.cityGame,
    this.bankCode,
    this.guichetCode,
    this.numeberAuthers,
  });

  @override
  State<Lock> createState() => _LockState();
}

class _LockState extends State<Lock> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;

  String _getTransactionDescription() {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    switch (widget.type) {
      case 'Envoi' || 'Tresort':
        return 'Transfert à ${widget.phoneEnvoyer ?? ""} le montant  ${widget.montantEnvoyer} ${combineProvider.currencie}';
      case 'Tresort versement' || 'VersementTwo' || 'VersmentTwo':
        return 'Versement bancaire à ${widget.numeroCompteVirement ?? ""} le montant  ${widget.montantVirement} ${combineProvider.currencie}';
      // case 'Envoi':
      // return 'Transfert à ${widget.phoneEnvoyer ?? ""} le montant  ${widget.montantEnvoyer} ${combineProvider.currencie}';
      case 'Transfert Money':
        return 'Transfert du montant ${widget.montantEnvoyerTransfert} ${combineProvider.currencie} à  ${widget.providerTransfertId == 99 ? widget.numberReceiver : widget.phoneTransfert ?? ""}';
      case 'Facture':
      case 'Transfert Facture':
        return 'Facture ${widget.nameFacture ?? ""} identifiant :  ${widget.identifiantFacture ?? widget.identifiantFacture} - ${widget.montantFacture} ${combineProvider.currencie}';
      case 'Versement':
      case 'Transfert Versement' || 'Versement inter':
        return 'Versement de ${widget.montantVirement} ${combineProvider.currencie} sur le numéro ${widget.numeroCompteVirement}';
      case 'Rechargement':
      case 'Transfert Rechargement':
        return 'Rechargement de  ${widget.nomRechargement} numero ${widget.identifiantRechargement}  - ${widget.montantRechargement} ${combineProvider.currencie}';
      case 'Credit':
      case 'Transfert Credit':
        return 'Rechargement crédit de ${widget.montantCredit} ${combineProvider.currencie} sur le numéro ${widget.phoneCredit}';
      case 'Retrait':
        return 'Retrait de ${widget.amountRetrait} ${combineProvider.currencie}';
      case 'Wave':
        return 'Transfert Wave ${widget.montantCredit} ${combineProvider.currencie}';
      case '1XBET':
        return '${widget.type} 1XBET - ${widget.amountGame} ${combineProvider.currencie}';
 case 'Push Inter' || 'Djamo Inter':
        return 'Rechargement de carte ${widget.type} sur ${widget.phoneEnvoyer} montant de  ${widget.montantEnvoyer} ${combineProvider.currencie}';
      case 'Bank send':
        return 'Bank send sur IBAN ${widget.numeroCompteVirement} montant de  ${widget.montantEnvoyer} ${combineProvider.currencie}';
      case 'Rechargement carte':
        return 'Rechargement carte sur ${widget.identifiantRechargement} montant de  ${widget.montantRechargement} ${combineProvider.currencie}';
      case 'Push' || 'Djamo':
        return 'Rechargement carte ${widget.type} sur ${widget.phoneEnvoyer} montant de  ${widget.montantEnvoyer} ${combineProvider.currencie}';
      case 'Mooney drawal' ||
          'Push drawal' ||
          'Djamo drawal' ||
          'Tresort drawal':
        return 'Retrait - ${widget.amountRetrait ?? widget.montantEnvoyer} ${combineProvider.currencie} sur le numero ${widget.phoneEnvoyer}';
      case 'Retrait 1XBET' || 'Dépôt 1XBET':
        return '${widget.type} - ${widget.amountGame} ${combineProvider.currencie} sur le numéro ${widget.codeGame ?? widget.idGame}';
      default:
        return 'Transaction ${widget.type}';
    }
  }

  IconData _getTransactionIcon() {
    switch (widget.type) {
      case 'Envoi':
      case 'Transfert Money':
        return Icons.send;
      case 'Facture':
        return Icons.receipt;
      case 'Versement':
        return Icons.account_balance;
      case 'Rechargement':
        return Icons.phone_android;
      case 'Credit':
        return Icons.phone;
      case 'Retrait':
        return Icons.money;
      case 'Wave':
        return Icons.account_balance_wallet;
      default:
        return Icons.payment;
    }
  }

  Future<void> _submit(String pin) async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('userData');

      if (userData == null) {
        Toast().errorToast(context, 'Session expirée');
        return;
      }

      final code = json.decode(userData)['code'];

      if (code != pin) {
        _pinController.clear();
        Toast().errorToast(context, 'Code PIN incorrect');
        return;
      }

      Toast().loading();
      dynamic data;

      switch (widget.type) {
        case 'Envoi':
          data = await _databaseHelper.sendEnvoi(
            widget.name,
            widget.phoneEnvoyer,
            widget.montantEnvoyer,
            widget.providerEnvoiId,
          );
          break;
        case 'Facture':
          data = await _databaseHelper.sendFacture(
            widget.nameFacture,
            widget.montantFacture == '' ? 0 : widget.montantFacture,
            widget.identifiantFacture,
            widget.offreFacture,
            widget.typeChoixFacture,
            widget.providerFactureId,
          );
          break;
        case 'Tresort':
          data = await _databaseHelper.sendTresortMoney(
            widget.name,
            widget.phoneEnvoyer,
            widget.fullName,
            widget.montantEnvoyer,
            widget.providerEnvoiId,
          );
          break;

        case 'Tresort drawal':
          data = await _databaseHelper.sendTresortMoneyDrawal(
            widget.name,
            widget.phoneEnvoyer,
            widget.fullName,
            widget.montantEnvoyer,
            widget.providerEnvoiId,
          );
          break;

        case 'VersmentTwo':
          data = await _databaseHelper.sendVirement(
            widget.phoneVirement,
            widget.numeroCompteVirement,
            widget.firstnameVirement,
            widget.lastnameVirement,
            widget.montantVirement,
            widget.providerVirementId,
          );
          break;

        case 'Credit':
          data = await _databaseHelper.sendCredit(
            widget.phoneCredit,
            widget.montantCredit,
            widget.providerCreditId,
          );

          break;

        case 'Retrait 1XBET':
          data = await _databaseHelper.game(
            widget.fullnameGame,
            widget.codeGame,
            widget.amountGame,
            widget.countryGame,
            widget.cityGame,
            widget.idGame,
            widget.type,
            widget.countryFactureId,
          );
          break;

        case 'Dépôt 1XBET':
          data = await _databaseHelper.game(
            widget.fullnameGame,
            widget.codeGame,
            widget.amountGame,
            widget.countryGame,
            widget.cityGame,
            widget.idGame,
            widget.type,
            widget.countryFactureId,
          );
          break;

        case 'Commander sois':
          data = await _databaseHelper.sendCommandeSoisMeme(
            widget.emailCommander,
            widget.addressCommander,
            widget.providerCommander,
          );
          break;

        case 'Push':
          data = await _databaseHelper.sendPush(
            widget.phoneEnvoyer,
            widget.fullName,
            widget.montantEnvoyer,
            widget.providerEnvoiId,
          );
          break;

        case 'Djamo':
          data = await _databaseHelper.sendDjamo(
            widget.name,
            widget.phoneEnvoyer,
            widget.fullName,
            widget.rectoCommander,
            widget.montantEnvoyer,
            widget.providerEnvoiId,
          );
          break;

        case 'Djamo drawal':
          data = await _databaseHelper.sendDjamoDrawal(
            widget.name,
            widget.phoneEnvoyer,
            widget.fullName,
            widget.rectoCommander,
            widget.montantEnvoyer,
            widget.providerEnvoiId,
          );
          break;

        case 'Mooney drawal':
          data = await _databaseHelper.sendTransfertDrawal(
            widget.name,
            widget.phoneEnvoyer,
            widget.amountRetrait,
            widget.providerEnvoiId,
            widget.addressCommander,
          );
          break;

        case 'Push drawal':
          data = await _databaseHelper.sendPushDrawal(
            widget.name,
            widget.phoneEnvoyer,
            widget.fullName,
            widget.montantEnvoyer,
            widget.providerEnvoiId,
          );
          break;

        case 'VersementTwo':
          data = await _databaseHelper.sendVersment(
            widget.name,
            widget.numeroCompteVirement,
            widget.bankCode,
            widget.guichetCode,
            widget.numeberAuthers,
            widget.montantVirement,
            widget.providerVirementId,
            widget.firstnameVirement,
          );
          break;
        case 'Djamo Inter':
          data = await _databaseHelper.sendTransfertInternationalDjamo(
            widget.phoneEnvoyer,
            widget.fullName,
            widget.montantEnvoyer,
            widget.rectoCommander,
            widget.countryRechargementId,
            widget.providerEnvoiId,
          );
          break;

        case 'Push Inter':
          data = await _databaseHelper.sendTransfertInternationalPush(
            widget.phoneEnvoyer,
            widget.nomRechargement,
            widget.montantEnvoyer,
            widget.countryRechargementId,
            widget.providerEnvoiId,
          );
          break;

        case 'Transfert Credit':
          data = await _databaseHelper.sendTransfertInternationalCredit(
            widget.phoneCredit,
            widget.montantCredit,
            widget.countryCreditId,
            widget.providerCreditId,
          );
          break;

        case 'Transfert Facture':
          data = await _databaseHelper.sendTransfertInternationalFacture(
            widget.nameFacture,
            widget.montantFacture,
            widget.identifiantFacture,
            widget.offreFacture,
            widget.typeChoixFacture,
            widget.countryFactureId,
            widget.providerFactureId,
          );
          break;

        case 'Rechargement carte':
          data = await _databaseHelper.sendRechargement(
            widget.identifiantRechargement,
            widget.montantRechargement,
            widget.nomRechargement,
            widget.providerRechargementId,
          );
          break;

        case 'Transfert Money':
          data = await _databaseHelper.sendTransfertInternationalMobileMoney(
            widget.name,
            widget.phoneTransfert,
            widget.montantEnvoyerTransfert,
            widget.countryEnvoyerId,
            widget.providerTransfertId,
            widget.fullName,
            widget.numberCustomer,
            widget.datePiece,
            widget.nameReceiver,
            widget.numberReceiver,
            widget.bankName,
            widget.rectoCommander,
            widget.versoCommander,
            widget.typeChoixFacture,
          );
          break;

        case 'Transfert Rechargement':

          data = await _databaseHelper.sendTransfertInternationalRechargement(
            widget.identifiantRechargement,
            widget.montantRechargement,
            widget.nomRechargement,
            widget.countryRechargementId,
            widget.providerRechargementId,
          );
          break;

        case 'Transfert Versement':
          data = await _databaseHelper.sendTransfertInternationalVersement(
            widget.phoneVirement,
            widget.numeroCompteVirement,
            widget.firstnameVirement,
            widget.lastnameVirement,
            widget.montantVirement,
            widget.countryVirementId,
            widget.providerVirementId,
          );
          break;

        case 'Versement inter':
          data = await _databaseHelper.sendVersmentInterTwo(
            widget.providerVirementId,
            widget.numeroCompteVirement,
            widget.bankCode,
            widget.guichetCode,
            widget.numeberAuthers,
            widget.montantVirement,
            widget.name,
            widget.countryVirementId,
            widget.firstnameVirement,
          );
          break;
        case 'Tresort versement':
          data = await _databaseHelper.sendTresortMoney(
            widget.name,
            widget.phoneVirement,
            widget.firstnameVirement,
            widget.montantVirement,
            widget.providerVirementId,
          );
          break;

        case 'Bank send':
        print('=== DÉBUT TRANSACTION BANK SEND ===');
  print('Type: Bank send');
  print('Nom du widget: ${widget.name}');
  print('Téléphone expéditeur: ${widget.phoneEnvoyer}');
  print('Nom complet: ${widget.fullName}');
  print('Téléphone virement: ${widget.phoneVirement}');
  print('Numéro de compte virement: ${widget.numeroCompteVirement}');
  print('Identifiant rechargement: ${widget.identifiantRechargement}');
  print('Nom rechargement: ${widget.nomRechargement}');
  print('Adresse commande: ${widget.addressCommander}');
  print('Verso commande: ${widget.versoCommander}');
  print('Country rechargement ID: ${widget.countryRechargementId}');
  print('Numéro commande: ${widget.numeroCommander}');
  print('Recto commande: ${widget.rectoCommander}');
  print('Montant à envoyer: ${widget.montantEnvoyer}');
  print('Provider envoi ID: ${widget.providerEnvoiId}');
  print('Email commande: ${widget.emailCommander}');
  print('Type choix facture: ${widget.typeChoixFacture}');
  print('=== APPEL À LA BASE DE DONNÉES ===');
          data = await _databaseHelper.sendBankSend(
            widget.name,
            widget.phoneEnvoyer,
            widget.fullName,
            widget.phoneVirement,
            widget.numeroCompteVirement,
            widget.identifiantRechargement,
            widget.nomRechargement,
            widget.addressCommander, // ✅
            widget.versoCommander, // ✅
            widget.countryRechargementId, // ✅
            widget.numeroCommander, // ✅
            widget.rectoCommander, // ✅
            widget.montantEnvoyer,
            widget.providerEnvoiId,
            widget.emailCommander,
            widget.typeChoixFacture,
          );
          break;
        // ... autres cas (identique à votre code)
      }

      if (mounted) {
        if (data == null) {
          // Réponse perdue : l'opération a pu être enregistrée côté serveur
          EasyLoading.dismiss();
          _pinController.clear();
          Toast().errorToast(
            context,
            'Réponse du serveur non reçue. Vérifiez votre historique avant de refaire l\'opération.',
          );
        } else {
          Response().response(context, data, page: const HomePage());
        }
      }
    } catch (error) {
      if (mounted) {
        _pinController.clear();

        Toast().errorToast(context, 'Une erreur est survenue');
      }
    } finally {
      _pinController.clear();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final combineProvider = Provider.of<CombineProvider>(context);

    return Scaffold(
      appBar: const NavBar(back: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header avec illustration
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.primaryColor.withOpacity(0.1),
                      theme.primaryColor.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    // Icone de confirmation
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getTransactionIcon(),
                        size: 40,
                        color: theme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Titre
                    Text(
                      'Confirmation requise',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Description
                    Text(
                      _getTransactionDescription(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Détails de la transaction
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        children: [
                          if (widget.img != null)
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: widget.img!.startsWith('http')
                                  ? Image.network(
                                      widget.img!,
                                      fit: BoxFit.contain,
                                    )
                                  : Image.asset(
                                      widget.img!,
                                      fit: BoxFit.contain,
                                    ),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.name ?? 'Transaction',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                if (widget.phoneEnvoyer != null ||
                                    widget.phoneCredit != null)
                                  Text(
                                    widget.phoneEnvoyer ??
                                        widget.phoneCredit ??
                                        '',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Section PIN
              Column(
                children: [
                  Text(
                    'Entrez votre code PIN',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pour confirmer cette transaction',
                    style: TextStyle(color: Colors.grey[600]),
                  ),

                  const SizedBox(height: 24),

                  // Champ PIN personnalisé
                  Pinput(
                    length: 4,
                    controller: _pinController,
                    obscureText: true,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    defaultPinTheme: PinTheme(
                      width: 64,
                      height: 64,
                      textStyle: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    focusedPinTheme: PinTheme(
                      width: 64,
                      height: 64,
                      textStyle: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.primaryColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onCompleted: (pin) => _submit(pin),
                    showCursor: true,
                  ),

                  const SizedBox(height: 32),

                  // Bouton de confirmation
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              if (_pinController.text.length == 4) {
                                _submit(_pinController.text);
                              } else {
                                _pinController.clear();

                                Toast().errorToast(
                                  context,
                                  'Veuillez entrer un code PIN valide',
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: theme.primaryColor,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Confirmer la transaction',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Lien d'annulation
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    child: const Text(
                      'Annuler',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }
}
