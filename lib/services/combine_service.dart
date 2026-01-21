import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/models/notification.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/views/credit/operator.dart';
import 'package:robus/views/envoi/operator.dart';
import 'package:robus/views/facture/operator.dart';
import 'package:robus/views/international/operator.dart';
import 'package:robus/views/rechargement/operator.dart';
import 'package:robus/views/retrait/operator.dart';
import 'package:robus/views/versement/operator.dart';

class CombineService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<void> getOffers(BuildContext context) async {
    final data = await _databaseHelper.getOffers();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.offers.clear();

    if (data == null || data is! Iterable) {
      debugPrint('getOffers: aucune donnée reçue');
      return;
    }

    for (final element in data) {
      combineProvider.addOfferItem(element);
    }
  }

  Future<void> getDashboard(BuildContext context) async {
    final data = await _databaseHelper.getDashboard(context);

    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.historyItems.clear();
    combineProvider.changeWallet('');
    combineProvider.changeSolde('0.0');
    combineProvider.changeQrCode('');
    combineProvider.changeCurrencie('FCFA');
    combineProvider.userData(null);

    combineProvider.changeWallet(data['wallet_user']['wallet_id']);
    combineProvider.changeQrCode(data['wallet_user']['wallet_qrcode']);
    combineProvider.changeSolde(data['wallet_user']['amount']);
    combineProvider.changeCurrencie(data['wallet_user']['user']['currencie']);
    combineProvider.userData(data['wallet_user']['user']);
  }

  Future<void> getBlackCommission(BuildContext context) async {
    final data = await _databaseHelper.getProviderBlackCommission();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.addBlacklist(data);
  }

  Future<void> getNotifications(BuildContext context) async {
    final data = await _databaseHelper.getNotifications();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );


    combineProvider.notifications.clear();

    if (data == null || data is! Iterable) {
      debugPrint('getNotifications: aucune notification');
      return;
    }

    for (final element in data) {
      combineProvider.addNotifiation(
        NotificationModel(
          id: element.id,
          data: element.data,
          readAt: element.readAt,
          createdAt: element.createdAt,
        ),
      );
    }
  }

  Future<void> getNotificationMessages(BuildContext context) async {
    final data = await _databaseHelper.getNotificationMessages();

   
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.notificationMessages.clear();

    if (data == null || data is! Iterable) {
      debugPrint('getNotifications: aucune notification');
      return;
    }

    for (final element in data) {
      combineProvider.addNotifiationMessage(
        NotificationModel(
         id: element.id,
          data: element.data,
          readAt: element.readAt,
          image: element.image,
          createdAt: element.createdAt,
        ),
      );
    }
  }

  // 🔵 TRANSACTIONS JOURNALIÈRES
  Future<void> getTransactionJournalier(BuildContext context) async {
    final data = await _databaseHelper.getTransactionJournalier();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.changeTransactionDay(data['sum_transaction_days']);
  }

  // 🔵 ÉTAT JOURNALIER
  Future<void> getStateJournalier(BuildContext context) async {
    final data = await _databaseHelper.getStateJournalier();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.changeTransactionError(data['error_transaction_days']);
    combineProvider.changeTransactionSuccess(data['success_transaction_days']);
  }

  // 🔵 TRANSACTIONS DU MOIS
  Future<void> getTransactionMonth(BuildContext context) async {
    final data = await _databaseHelper.getTransactionMonth();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.changeTransactionMonth(data['sum_transaction_month']);
    combineProvider.changeTransactionCommission(data['som_commission']);
  }

  // 🔵 KYC FILE
  Future<void> getKYCFile(BuildContext context) async {
    final data = await _databaseHelper.getKYCFile();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.userKYC(null);

    if (data == null || data is! Map) {
      debugPrint('getKYCFile: data null ou invalide');
      return;
    }

    if (!data.containsKey('user') || data['user'] == null) {
      debugPrint('getKYCFile: clé user absente');
      return;
    }

    combineProvider.userKYC(data['user']);
  }

  // 🔵 PROVIDERS MAPPÉS VERS MENU
  Future<void> getProvider(BuildContext context, List menuItem) async {
    final data = await _databaseHelper.getProvider();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    combineProvider.providerItems.clear();
    menuItem.clear(); // important pour éviter les doublons

    data.forEach((k, v) {
      if (k != "Achat d'UV") {
        menuItem.add({
          'title': k,
          'image': k == "Transfert national"
              ? '${CommonVariable.imgRoute}share.png'
              : k == "Factures"
              ? '${CommonVariable.imgRoute}paid.png'
              : k == "Transfert international"
              ? '${CommonVariable.imgRoute}transfert.png'
              : k == "Versement bancaire"
              ? '${CommonVariable.imgRoute}virement-bancaire.png'
              : k == "Rechargement de carte" ||
                    k == "Commande de carte" ||
                    k == "Rechargement & commande de carte"
              ? '${CommonVariable.imgRoute}credit-card.png'
              : k == "Crédit téléphonique"
              ? '${CommonVariable.imgRoute}phone-call.png'
              : k == "Retrait"
              ? '${CommonVariable.imgRoute}retrait.png'
              : '',
          'link': k == "Transfert national"
              ? EnvoiOperatorPage(items: v)
              : k == "Factures"
              ? FactureOperatorPage(items: v)
              : k == "Transfert international"
              ? TransfertOperatorPage(items: v)
              : k == "Versement bancaire"
              ? VersementOperatorPage(items: v)
              : k == "Rechargement de carte" ||
                    k == "Commande de carte" ||
                    k == "Rechargement & commande de carte"
              ? RechargementOperatorPage(items: v)
              : k == "Crédit téléphonique"
              ? CreditOperatorPage(items: v)
              : k == "Retrait"
              ? DrawalOperatorPage(items: v)
              : '',
        });
      }
    });
  }
}
