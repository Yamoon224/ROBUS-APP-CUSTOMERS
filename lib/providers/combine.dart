// ignore_for_file: prefer_typing_uninitialized_variables, unrelated_type_equality_checks, curly_braces_in_flow_control_structures
import 'package:flutter/foundation.dart';
import 'package:robus/models/credit.dart';
import 'package:robus/models/provider_menu_item.dart';

class CombineProvider extends ChangeNotifier {
  List historyItems = [];
  // List providerItems = [];
  final List<ProviderMenuItem> _providers = [];
  List<ProviderMenuItem> get providerItems => _providers;

  List notifications = [];
  List notificationMessages = [];
  bool _isFirstLoad = true;
  List offers = [];
  var faqs;
  var user;
  var kyc;
  String solde = '0.0';
  String wallet_id = '';
  String qrCode = '0.0';
  String wallet = '';
  String currencie = 'FCFA';
  int transactionDay = 0;
  int transactionMonth = 0;
  int transactionError = 0;
  int transactionSuccess = 0;
  String commission = '';
  String receiverName = '';
  bool isOpen = true;
  String isOpenMessage = '';
  // var blacklistCommission;
  Map<String, dynamic> blacklistCommission = {};
  bool _hidden = true;
  bool get hidden => _hidden;
  bool _isHistoryLoading = false;
  bool get isHistoryLoading => _isHistoryLoading;
  bool get isFirstLoad => _isFirstLoad;

  void setHistoryLoading(bool loading) {
    if (_isHistoryLoading != loading) {
      _isHistoryLoading = loading;
    }
  }

  void addHistoryItem(data) {
    historyItems.add(data);
    notifyListeners();
  }

  void addInverseHistoryItem(data) {
    final index = historyItems.indexWhere(
      (element) => element.provider == data.provider && element.id == data.id,
    );
    if (index == -1) {
      historyItems.insert(0, data);
      notifyListeners();
    } else {
      historyItems.removeAt(index);
      historyItems.insert(index, data);
      notifyListeners();
    }
  }

  void addProvider(data) {
    providerItems.add(data);
    notifyListeners();
  }

  void setProviders(List<ProviderMenuItem> items) {
    _providers
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void addOfferItem(data) {
    offers.add(data);
    notifyListeners();
  }

  void userData(data) {
    user = data;
    notifyListeners();
  }

  void userKYC(data) {
    kyc = data;
    notifyListeners();
  }

  void changeSolde(data) {
    solde = data;
    notifyListeners();
  }

 void handlePusherEvent(Map<String, dynamic> event) {
    final channel = event['channel'];
    final data = event['data'];
    
    if (channel == 'wallet-phone-created' || channel == 'phone-credit-created') {
      _handlePhoneCreditEvent(data);
    }
    // ... autres canaux
    
    notifyListeners();
  }
  
  void _handlePhoneCreditEvent(Map<String, dynamic> data) {
    try {
      final userId = data['userId']?.toString();
      final currentUserId = user['id']?.toString();
      
      if (userId == currentUserId) {
        final credit = CreditModel.fromJson(data);
        addInverseHistoryItem(credit);
        
        // Mettre à jour le solde
        if (data['solde_account'] != null) {
          changeSolde(int.tryParse(data['solde_account'].toString()) ?? 0);
        }
      }
    } catch (e) {
      debugPrint('Erreur traitement événement: $e');
    }
  }
  void changeWalletId(data) {
    wallet_id = data;
    notifyListeners();
  }

  void changeQrCode(data) {
    qrCode = data;
    notifyListeners();
  }

  void changeWallet(data) {
    wallet = data;
    notifyListeners();
  }

  void changeCurrencie(data) {
    currencie = data;
    notifyListeners();
  }

  void addNotifiation(data) {
    notifications.add(data);
    notifyListeners();
  }

  void addNotifiationMessage(data) {
    notificationMessages.add(data);
    notifyListeners();
  }

  void modifyNotification(data) {
    int index = notifications.indexWhere(
      (element) => element.id == data['data']['id'],
    );
    notifications[index].readAt = data['data']['read_at'];
    notifyListeners();
  }

  void addFaqs(data) {
    faqs = data;
    notifyListeners();
  }

  void changeTransactionDay(data) {
    transactionDay = data;
    notifyListeners();
  }

  void changeTransactionError(data) {
    transactionError = data;
    notifyListeners();
  }

  void changeTransactionSuccess(data) {
    transactionSuccess = data;
    notifyListeners();
  }

  void changeTransactionMonth(data) {
    transactionMonth = data;
    notifyListeners();
  }

  void changeTransactionCommission(data) {
    commission = data;
    notifyListeners();
  }

  void changeReceiver(data) {
    receiverName = data;
    notifyListeners();
  }

  void addBlacklist(Map<String, dynamic>? data) {
    if (data == null) return;
    blacklistCommission = Map<String, dynamic>.from(data);
    notifyListeners();
  }

  void isOpenDay(data) {
    isOpen = data['success'];
    isOpenMessage = data['message'];
    notifyListeners();
  }

  void toggleHidden() {
    _hidden = !_hidden;
    notifyListeners();
  }

  void setFirstLoadComplete(bool value) {
    if (_isFirstLoad != value) {
      _isFirstLoad = value;
      // if (hasListeners) {
      //   notifyListeners();
      // }
    }
  }

  // Méthode pour réinitialiser l'état de premier chargement (si besoin)
  void resetFirstLoad() {
    _isFirstLoad = true;
    notifyListeners();
  }
}
