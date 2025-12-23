import 'package:flutter/material.dart';

class SendMoneyPage extends StatelessWidget {
  final String walletId;
  final String? user;
  final String? countrie;
  final String? currencie;

  const SendMoneyPage({
    Key? key,
    required this.walletId,
    this.user,
    this.countrie,
    this.currencie,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Envoyer de l\'argent'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Envoi à : ${user ?? 'Non défini'}'),
            Text('Wallet ID : $walletId'),
            Text('Pays : ${countrie ?? 'Non défini'}'),
            Text('Devise : ${currencie ?? 'Non défini'}'),
            // ... le reste de votre formulaire de paiement
          ],
        ),
      ),
    );
  }
}
