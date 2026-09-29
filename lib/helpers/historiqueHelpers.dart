// historiqueHelpers.dart - Version corrigée
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:robus/constant.dart';
import 'package:robus/models/commission.dart'; // Pour le formatage des dates

// Classe séparée pour les informations de statut
class StatusInfo {
  final String text;
  final Color color;
  final IconData icon;

  StatusInfo(this.text, this.color, this.icon);
}

// Classe pour gérer toutes les fonctions helpers de l'historique
class HistoryHelper {
  static String getOperationTitle(String? type) {
    if (type == null || type.trim().isEmpty) {
      return 'Opération';
    }

    final t = type.toLowerCase().trim();

    // =========================
    // TRANSFERT INTERNATIONAL
    // (internationnal / international)
    // =========================
    if (t.contains('transfert') && t.contains('internation')) {
      return 'Transfert interational';
    }

    // =========================
    // COMMISSIONS
    // =========================
    if (t == 'commission') {
      return 'Commission';
    }

    if (t.contains('commission')) {
      if (t.contains('moneys')) return 'Commission transfert';
      if (t.contains('paiements')) return 'Commission factures';
      if (t.contains('transactions')) return 'Commission transactions';
      if (t.contains('crédits') || t.contains('credits')) {
        return 'Commission crédits';
      }
      if (t.contains('international')) {
        return 'Commission international';
      }
      if (t.contains('rechargements')) {
        return 'Commission rechargements';
      }
      if (t.contains('depots')) return 'Commission dépôts';
      if (t.contains('retraits')) return 'Commission retraits';
      if (t.contains('commande')) return 'Commission cartes';
      if (t.contains('virements')) return 'Commission virements';
    }

    // =========================
    // AUTRES OPÉRATIONS
    // =========================
    if (t.contains('transfert')) {
      return 'Transfert';
    }

    if (t.contains('depot')) {
      return 'Dépôt';
    }

    if (t.contains('retrait')) {
      return 'Retrait';
    }

    if (t.contains('rechargement')) {
      return 'Rechargement';
    }

    if (t.contains('facture') || t.contains('paiement')) {
      return 'Paiement facture';
    }

    if (t.contains('versement')) {
      return 'Versement bancaire';
    }

    if (t.contains('credit')) {
      return 'Crédit téléphonique';
    }

    if (t.contains('commande')) {
      return 'Commande de carte';
    }

    // =========================
    // FALLBACK
    // =========================
    return type;
  }

  // Couleurs selon le type d'opération
  static Color getOperationColor(String operationType) {
    if (operationType.isEmpty) {
      return Colors.grey.shade600;
    }

    final operationTypeLower = operationType.toLowerCase();

    // Mapping complet des couleurs par type d'opération
    final colorMap = {
      'depot': Colors.green.shade600,
      'transfert': Colors.blue.shade600,
      'transfert_international': Colors.purple.shade600,
      'transfert_internationnal': Colors.purple.shade600,
      'retrait': Colors.orange.shade600,
      'compense': Colors.teal.shade600,
      'rééquilibrage': Colors.indigo.shade600,
      'reéquilibrage': Colors.indigo.shade600,
      'commission': Colors.amber.shade600,
      'commission_remonté': Colors.amber.shade600,
      'commission_remonte': Colors.amber.shade600,
      'achat_de_crédit': Colors.cyan.shade600,
      'achat_de_credit': Colors.cyan.shade600,
      'factures': Colors.pink.shade600,
      'paiement_facture': Colors.pink.shade600,
      'vente_de_cryptomonnaie': Colors.red.shade600,
      'achat_de_cryptomonnaie': Colors.green.shade700,
      'envoi_d\'argent': Colors.deepOrange.shade600,
      'envoi_dargent': Colors.deepOrange.shade600,
      'reception_d\'argent': Colors.lightGreen.shade600,
      'reception_dargent': Colors.lightGreen.shade600,
      'rechargement': Colors.cyan.shade700,
      'versement': Colors.deepPurple.shade600,
      'virement': Colors.deepPurple.shade600,
      'credit_telephonique': Colors.cyan.shade600,
      'commande_de_carte': Colors.brown.shade600,
    };

    // Vérifier les correspondances partielles
    if (operationTypeLower.contains('commission')) {
      return Colors.amber.shade600;
    } else if (operationTypeLower.contains('depot')) {
      return Colors.green.shade600;
    } else if (operationTypeLower.contains('transfert')) {
      if (operationTypeLower.contains('international') ||
          operationTypeLower.contains('internationnal')) {
        return Colors.purple.shade600;
      }
      return Colors.blue.shade600;
    } else if (operationTypeLower.contains('retrait')) {
      return Colors.orange.shade600;
    } else if (operationTypeLower.contains('compense')) {
      return Colors.teal.shade600;
    } else if (operationTypeLower.contains('rééquilibrage') ||
        operationTypeLower.contains('reéquilibrage')) {
      return Colors.indigo.shade600;
    } else if (operationTypeLower.contains('facture') ||
        operationTypeLower.contains('paiement')) {
      return Colors.pink.shade600;
    } else if (operationTypeLower.contains('achat') &&
        operationTypeLower.contains('cryptomonnaie')) {
      return Colors.green.shade700;
    } else if (operationTypeLower.contains('vente') &&
        operationTypeLower.contains('cryptomonnaie')) {
      return Colors.red.shade600;
    } else if (operationTypeLower.contains('envoi') &&
        operationTypeLower.contains('argent')) {
      return Colors.deepOrange.shade600;
    } else if (operationTypeLower.contains('reception') &&
        operationTypeLower.contains('argent')) {
      return Colors.lightGreen.shade600;
    } else if (operationTypeLower.contains('credit') ||
        operationTypeLower.contains('rechargement')) {
      return Colors.cyan.shade600;
    } else if (operationTypeLower.contains('versement') ||
        operationTypeLower.contains('virement')) {
      return Colors.deepPurple.shade600;
    } else if (operationTypeLower.contains('commande')) {
      return Colors.brown.shade600;
    }

    // Essayer de trouver une correspondance exacte
    for (var key in colorMap.keys) {
      if (operationTypeLower == key.toLowerCase() ||
          operationTypeLower == key) {
        return colorMap[key]!;
      }
    }

    // Si aucun match, utiliser une couleur par défaut en fonction du type
    if (operationTypeLower.startsWith('c')) {
      return Colors.cyan.shade600;
    } else if (operationTypeLower.startsWith('d')) {
      return Colors.green.shade600;
    } else if (operationTypeLower.startsWith('t')) {
      return Colors.blue.shade600;
    } else if (operationTypeLower.startsWith('r')) {
      return Colors.orange.shade600;
    } else if (operationTypeLower.startsWith('f')) {
      return Colors.pink.shade600;
    } else if (operationTypeLower.startsWith('v')) {
      return Colors.purple.shade600;
    }

    return Colors.grey.shade600;
  }

  // Icônes selon le type d'opération
  static IconData getOperationIcon(String operationType) {
    final icons = {
      'Depot_': Icons.add_circle_outline,
      'Depot': Icons.add_circle_outline,
      'Transfert': Icons.compare_arrows_rounded,
      'Transfert internationnal': Icons.language_rounded,
      'Retrait': Icons.money_outlined,
      'Compense': Icons.account_balance_wallet_outlined,
      'Réequilibrage': Icons.balance_outlined,
      'COMMISSION': Icons.attach_money_rounded,
      'Achat de crédit': Icons.phone_iphone_rounded,
      'Factures': Icons.receipt_long_outlined,
      'Vente de cryptomonnaie': Icons.trending_down_rounded,
      'Achat de cryptomonnaie': Icons.trending_up_rounded,
      'Envoi d\'argent': Icons.send_rounded,
      'Reception d\'argent': Icons.call_received_rounded,
    };

    return icons[operationType] ?? Icons.receipt_outlined;
  }

  static Widget getOperationImage(String operationType, {double size = 24}) {
  
    final images = {
      'Mtn': '${CommonVariable.imgRoute}mtn.png',
      'Orange': '${CommonVariable.imgRoute}orange.png',
      'Moov': '${CommonVariable.imgRoute}moov.png',
      '1Xbet': '${CommonVariable.imgRoute}xbet.png',
      'Wave': '${CommonVariable.imgRoute}wave.png',
      'CANAL': '${CommonVariable.imgRoute}canal.png',
      'CIE': '${CommonVariable.imgRoute}cie.png',
      'Robus': '${CommonVariable.imgRoute}robus.png',
      'SODECI': '${CommonVariable.imgRoute}sodeci.png',
      'ECOBANK': '${CommonVariable.imgRoute}ecobank.png',
      'Ecobank CI': '${CommonVariable.imgRoute}ecobank.png',
      'NSIA': '${CommonVariable.imgRoute}nsia.png',
      'UBA CI': '${CommonVariable.imgRoute}uba.png',
      'BNI': '${CommonVariable.imgRoute}bni.png',
      'UBA BF': '${CommonVariable.imgRoute}uba.png',
      'BSIC': '${CommonVariable.imgRoute}bsic.png',
      'Paystack': '${CommonVariable.imgRoute}robus.png',
      'paystack': '${CommonVariable.imgRoute}robus.png',
      'Master Card': '${CommonVariable.imgRoute}mastercard-mobile.png',
      'Airtel Money': '${CommonVariable.imgRoute}airTel.png',
      'LIBERTIS': '${CommonVariable.imgRoute}libertis.png',
      'SAFARICOM': '${CommonVariable.imgRoute}sarifacom.png',
      'AFRICELL': '${CommonVariable.imgRoute}africell.png',
      'SIERRATEL': '${CommonVariable.imgRoute}sarifacom.png',
      'M-PESA': '${CommonVariable.imgRoute}M-PESA.png',
      'T-KASH': '${CommonVariable.imgRoute}t-kash.png',
      'Telecel-Moeny': '${CommonVariable.imgRoute}telecel_money.png',
      'UBA': '${CommonVariable.imgRoute}uba.png',
      'GT BANK': '${CommonVariable.imgRoute}gt_bank.png',
      'VERSUS BANKVERSUS BANK': '${CommonVariable.imgRoute}versus.png',
      'ATLANTIQUE BANQUE': '${CommonVariable.imgRoute}atlantique.png',
      'SGBCI': '${CommonVariable.imgRoute}sgbci.png',
      'SIB': '${CommonVariable.imgRoute}sib.png',
      'zantel': '${CommonVariable.imgRoute}zantel.png',
      'BANK OF AFRICA(BOA)': '${CommonVariable.imgRoute}boa.jpeg',
      '1XBET': '${CommonVariable.imgRoute}xbet.png',
      'Push': '${CommonVariable.imgRoute}push.png',
      'Djamo': '${CommonVariable.imgRoute}djamo.png',
      'Vodafone': '${CommonVariable.imgRoute}vodafone.png',
      'Ethio': '${CommonVariable.imgRoute}ethio.png',
      'MASRVI': '${CommonVariable.imgRoute}masri.png',
      'Tigo': '${CommonVariable.imgRoute}tigo.png',
      'TogoCell': '${CommonVariable.imgRoute}togoCell.png',
      'Q MONEY': '${CommonVariable.imgRoute}q_money.png',
      'Remittance Money': '${CommonVariable.imgRoute}logo_remuttance.jpeg',
      'BANKILY': '${CommonVariable.imgRoute}Bankily.jpeg',
      'SEDAD': '${CommonVariable.imgRoute}sedad.png',
      'Chinguittel': '${CommonVariable.imgRoute}chinguittel.png',
      'Mini Dinero': '${CommonVariable.imgRoute}mini_dinero.jpeg',
      'Tresort Money': '${CommonVariable.imgRoute}tresorMoney.png',
      'tresort money': '${CommonVariable.imgRoute}tresorMoney.png',
      'VERSUS BANK': '${CommonVariable.imgRoute}versus.png',
      'AFG': '${CommonVariable.imgRoute}afg_bank.png',
      'BDA': '${CommonVariable.imgRoute}bda_bank.png',
      'BRIDGE BANK': '${CommonVariable.imgRoute}bridge_bank.png',
      'ORABANK': '${CommonVariable.imgRoute}Orabank_bank.png',
      'Bank send': '${CommonVariable.imgRoute}bank_send.png',
      'Bank': '${CommonVariable.imgRoute}bank_send.png',
      'FREE': '${CommonVariable.imgRoute}free.jpg',
      'Free': '${CommonVariable.imgRoute}free.jpg',
      'AfriMoney' : '${CommonVariable.imgRoute}afrimoney.jpeg',
      'Afrimoney' : '${CommonVariable.imgRoute}afrimoney.jpeg',
      'QMONEY' : '${CommonVariable.imgRoute}Q_money.jpeg',
      'QMoney' : '${CommonVariable.imgRoute}Q_money.jpeg',
    };

    final imagePath = images[operationType];

   
    if (imagePath != null) {

      return Image.asset(
        imagePath,
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    }

    return Image.asset(
      '${CommonVariable.imgRoute}robus.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }

  // Obtenir les informations de statut
  static StatusInfo getStatusInfo(dynamic statusValue) {
    // Convertir en string propre
    final String status = statusValue?.toString().toUpperCase() ?? '';

    if (status == 'PENDING' || status == 'PROCESSING') {
      return StatusInfo(
        'En cours',
        Colors.orange.shade600,
        Icons.access_time_rounded,
      );
    } else if (status == 'ERROR' || status == 'FAILED') {
      return StatusInfo(
        'Échoué',
        Colors.red.shade600,
        Icons.error_outline_rounded,
      );
    } else if (status == 'CANCELLED' || status == 'REJECTED') {
      return StatusInfo('Annulé', Colors.grey.shade600, Icons.cancel_outlined);
    } else if (status == 'SUCCESS' || status == 'COMPLETED') {
      return StatusInfo(
        'Terminé',
        Colors.green.shade600,
        Icons.check_circle_outline_rounded,
      );
    } else {
      return StatusInfo(
        'Inconnu',
        Colors.grey.shade600,
        Icons.help_outline_rounded,
      );
    }
  }

  // Formatter une date
  static String formatDate(String dateString, {bool showTime = true}) {
    try {
      final date = DateTime.parse(dateString).toLocal();

      // Format français avec abréviations
      final dateFormat = showTime
          ? DateFormat('EEE dd MMM - HH:mm', 'fr_FR')
          : DateFormat('EEE dd MMM', 'fr_FR');

      return dateFormat.format(date).replaceAll('.', '');
    } catch (e) {
      return dateString;
    }
  }

  // Obtenir la date formatée pour l'affichage
  static String getFormattedDate(dynamic item) {
    final dateTreatment = item ?? '';
    if (dateTreatment.isNotEmpty) {
      return formatDate(dateTreatment);
    } else if (dateTreatment.isNotEmpty) {
      return formatDate(dateTreatment);
    } else if (dateTreatment.isNotEmpty) {
      return formatDate(dateTreatment);
    } else {
      return 'En cours';
    }
  }

  static String getStatus(dynamic item) {
    if (item is Map<String, dynamic>) {
      return item['status']?.toString() ?? '';
    } else if (item is CommissionModel) {
      return item.status ?? '';
    }
    return '';
  }

  static double getAmount(dynamic item) {
    if (item is Map<String, dynamic>) {
      return double.tryParse(item['amount']?.toString() ?? '0') ?? 0.0;
    } else if (item is CommissionModel) {
      return double.tryParse(item.amount ?? '0') ?? 0.0;
    }
    return 0.0;
  }

  static String getDevise(dynamic item) {
    if (item is Map<String, dynamic>) {
      return item['devise']?.toString() ?? '';
    } else if (item is CommissionModel) {
      return item.devise ?? '';
    }
    return '';
  }

  // Calculer le montant pour l'affichage
  static double calculateAmount(dynamic item, String? wallet) {
    try {
      final type = item.type?.toString().trim() ?? '';
      final typeLower = type.toLowerCase();

      // 1. COMMISSIONS - Toujours un crédit positif
      if (typeLower.contains('commission') ||
          typeLower.contains('remonté') ||
          typeLower.contains('remonte')) {
        final amount = _toDouble(item.amount ?? item.amountWithDraw ?? '0');
        return amount.abs(); // Toujours positif
      }

      final walletReceiverEnvoi = item.walletReceiverEnvoi?.toString();
      final walletReceiverTransfert = item.walletReceiverTransfert?.toString();
      final isReceiver =
          (walletReceiverEnvoi == wallet || walletReceiverTransfert == wallet);

      // 2. Déterminer si c'est un crédit ou débit
      bool isCredit = false;

      if (type == 'Compense') {
        isCredit =
            !isReceiver; // Inverse: si receveur = débit, si émetteur = crédit
      } else if (type == 'Depot') {
        isCredit = isReceiver; // Si receveur = crédit, si émetteur = débit
      } else if (type == 'Transfert' ||
          type == 'Transfert internationnal' ||
          type == 'Réequilibrage' ||
          type == 'Retrait') {
        isCredit = isReceiver; // Si receveur = crédit, si émetteur = débit
      } else {
        // Pour les autres types, par défaut c'est un débit
        isCredit = false;
      }

      // 3. Calculer le montant
      double amount = 0.0;

      if (isReceiver) {
        // Utiliser amountReceiver si disponible, sinon amount
        amount = _toDouble(item.amountReceiver ?? item.amount ?? '0');
      } else {
        // Utiliser amount pour l'émetteur
        amount = _toDouble(item.amount ?? '0');
      }

      // 4. Retourner positif pour crédit, négatif pour débit
      return isCredit ? amount.abs() : -amount.abs();
    } catch (e) {
      debugPrint('Erreur calculateAmount: $e');
      return 0.0;
    }
  }

  // Vérifier si c'est une opération de crédit
  static bool isCreditOperation(dynamic item, String? wallet) {
    final type = item.type?.toString() ?? '';
    final walletReceiverEnvoi = item.walletReceiverEnvoi?.toString();
    final walletReceiverTransfert = item.walletReceiverTransfert?.toString();

    if (type == 'Compense') {
      return walletReceiverEnvoi == wallet || walletReceiverTransfert == wallet;
    } else if (type == 'Depot') {
      return walletReceiverEnvoi == wallet || walletReceiverTransfert == wallet;
    } else {
      return (walletReceiverEnvoi == wallet ||
              walletReceiverTransfert == wallet) &&
          (type == 'Transfert' ||
              type == 'Transfert internationnal' ||
              type == 'Depot' ||
              type == 'Réequilibrage' ||
              type == 'COMMISSION');
    }
  }

  // Formatter le montant pour l'affichage
  static String formatAmount(dynamic item, String? wallet) {
    final amount = calculateAmount(item, wallet);
    final isCredit = isCreditOperation(item, wallet);
    final symbol = isCredit ? '+' : '-';

    final devise = item['devise']?.toString() ?? '';
    final currency = devise.isNotEmpty ? ' $devise' : '';

    // Formatter avec des séparateurs de milliers
    final formatter = NumberFormat('#,##0.##', 'fr_FR');
    final formattedAmount = formatter.format(amount);

    return '$symbol $formattedAmount$currency';
  }

  // Obtenir la couleur du montant (vert pour crédit, rouge pour débit)
  static Color getAmountColor(dynamic item, String? wallet) {
    final isCredit = isCreditOperation(item, wallet);
    return isCredit ? Colors.green.shade600 : Colors.red.shade600;
  }

  // Obtenir l'opérateur (+ ou -)
  static String getAmountOperator(dynamic item, String? wallet) {
    final isCredit = isCreditOperation(item, wallet);
    return isCredit ? '+' : '-';
  }

  // Filtrer les transactions par statut
  static List<dynamic> filterByStatus(
    List<dynamic> transactions,
    String status,
  ) {
    return transactions.where((item) => item['status'] == status).toList();
  }

  // Filtrer les transactions par type
  static List<dynamic> filterByType(List<dynamic> transactions, String type) {
    return transactions.where((item) => item['type'] == type).toList();
  }

  // Trier les transactions par date (plus récent en premier)
  static List<dynamic> sortByDate(
    List<dynamic> transactions, {
    bool descending = true,
  }) {
    transactions.sort((a, b) {
      DateTime? dateA = _parseDate(a);
      DateTime? dateB = _parseDate(b);

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return descending
          ? dateB.compareTo(dateA) // Plus récent en premier
          : dateA.compareTo(dateB); // Plus ancien en premier
    });

    return transactions;
  }

  // Parser une date depuis différents champs
  static DateTime? _parseDate(dynamic item) {
    try {
      final dateTreatment = item['dateTreatment']?.toString();
      final createdAt = item['createdAt']?.toString();
      final updatedAt = item['updatedAt']?.toString();

      if (dateTreatment != null && dateTreatment.isNotEmpty) {
        return DateTime.parse(dateTreatment);
      } else if (createdAt != null && createdAt.isNotEmpty) {
        return DateTime.parse(createdAt);
      } else if (updatedAt != null && updatedAt.isNotEmpty) {
        return DateTime.parse(updatedAt);
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  // Calculer le total des transactions
  static double calculateTotal(List<dynamic> transactions, String? wallet) {
    double total = 0.0;

    for (var transaction in transactions) {
      final amount = calculateAmount(transaction, wallet);
      final isCredit = isCreditOperation(transaction, wallet);

      if (isCredit) {
        total += amount;
      } else {
        total -= amount;
      }
    }

    return total;
  }

  // Obtenir le nombre de transactions par statut
  static Map<String, int> getStatusCounts(List<dynamic> transactions) {
    final counts = <String, int>{
      'PENDING': 0,
      'SUCCESS': 0,
      'ERROR': 0,
      'PROCESSING': 0,
      'CANCELLED': 0,
      'TOTAL': transactions.length,
    };

    for (var transaction in transactions) {
      final status = (transaction['status']?.toString() ?? 'UNKNOWN')
          .toUpperCase();
      if (counts.containsKey(status)) {
        counts[status] = counts[status]! + 1;
      } else {
        counts[status] = 1;
      }
    }

    return counts;
  }

  // Formatter un identifiant de transaction
  static String formatTransactionId(String id, {int visibleChars = 8}) {
    if (id.length <= visibleChars * 2) return id;

    final start = id.substring(0, visibleChars);
    final end = id.substring(id.length - visibleChars);
    return '$start...$end';
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static String getFormattedAmount(dynamic item, String? wallet) {
    try {
      // Calculer le montant
      final amount = calculateAmount(item, wallet);
      final isCredit = isCreditOperation(item, wallet);
      final symbol = isCredit ? '+' : '-';

      // Obtenir la devise
      final devise = item['devise']?.toString() ?? '';
      final currency = devise.isNotEmpty ? ' $devise' : '';

      // Formater le montant avec séparateurs de milliers
      final formatter = NumberFormat('#,##0.##', 'fr_FR');
      final formattedAmount = formatter.format(amount);

      return '$symbol $formattedAmount$currency';
    } catch (e) {
      // En cas d'erreur, retourner une valeur par défaut
      return '0.00';
    }
  }

  // In historiqueHelpers.dart
  // static String getFormattedAmount(dynamic item, String? wallet) {
  //   double amount;
  //   String currency;

  //   if (item is Map<String, dynamic>) {
  //     amount = double.tryParse(item['amount']?.toString() ?? '0') ?? 0.0;
  //     currency = item['devise']?.toString() ?? '';
  //   } else if (item is CommissionModel) {
  //     amount = double.tryParse(item.amount?.toString() ?? '0') ?? 0.0;
  //     currency = item.devise ?? '';
  //   } else {
  //     amount = 0.0;
  //     currency = '';
  //   }

  //   final symbol = '+'; // adapte selon ta logique crédit/débit
  //   final formattedAmount = NumberFormat('#,##0.##', 'fr_FR').format(amount);

  //   return '$symbol $formattedAmount$currency';
  // }

  // Obtenir la description formatée
  static String getFormattedDescription(dynamic item, String property) {
    final description = property.toString();
    if (description.isNotEmpty) {
      return description;
    }

    final type = item.type?.toString() ?? '';
    final walletReceiverTransfert = item.walletReceiverTransfert?.toString();

    // Générer une description basée sur le type
    switch (type) {
      case 'Transfert':
        return 'Transfert vers ${walletReceiverTransfert ?? ''}';
      case 'Depot':
        return 'Dépôt sur votre compte';
      case 'Retrait':
        return 'Retrait de fonds';
      case 'Achat de crédit':
        return 'Recharge de crédit téléphonique';
      case 'Factures':
        return 'Paiement de facture';
      case 'Vente de cryptomonnaie':
        return 'Vente de cryptomonnaie';
      case 'Achat de cryptomonnaie':
        return 'Achat de cryptomonnaie';
      default:
        return 'Transaction $type';
    }
  }

  // Méthode utilitaire pour accéder aux propriétés de l'item
  static String? getItemProperty(dynamic item, String property) {
    return item[property]?.toString();
  }
}
