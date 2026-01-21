// ignore_for_file: prefer_typing_uninitialized_variables, unrelated_type_equality_checks, curly_braces_in_flow_control_structures
import 'package:flutter/foundation.dart';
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

  addHistoryItem(data) {
    historyItems.add(data);
    notifyListeners();
  }

  addInverseHistoryItem(data) {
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

  addProvider(data) {
    providerItems.add(data);
    notifyListeners();
  }

    void setProviders(List<ProviderMenuItem> items) {
    _providers
      ..clear()
      ..addAll(items);
    notifyListeners();
  }


  addOfferItem(data) {
    offers.add(data);
    notifyListeners();
  }

  userData(data) {
    user = data;
    notifyListeners();
  }

  userKYC(data) {
    kyc = data;
    notifyListeners();
  }

  changeSolde(data) {
    solde = data;
    notifyListeners();
  }

 changeWalletId(data) {
    wallet_id = data;
    notifyListeners();
  }

  changeQrCode(data) {
    qrCode = data;
    notifyListeners();
  }

  changeWallet(data) {
    wallet = data;
    notifyListeners();
  }

  changeCurrencie(data) {
    currencie = data;
    notifyListeners();
  }

  addNotifiation(data) {
    notifications.add(data);
    notifyListeners();
  }

    void addNotifiationMessage(data) {
    notificationMessages.add(data);
    notifyListeners();
  }


  modifyNotification(data) {
    int index = notifications.indexWhere(
      (element) => element.id == data['data']['id'],
    );
    notifications[index].readAt = data['data']['read_at'];
    notifyListeners();
  }

  addFaqs(data) {
    faqs = data;
    notifyListeners();
  }

  changeTransactionDay(data) {
    transactionDay = data;
    notifyListeners();
  }

  changeTransactionError(data) {
    transactionError = data;
    notifyListeners();
  }

  changeTransactionSuccess(data) {
    transactionSuccess = data;
    notifyListeners();
  }

  changeTransactionMonth(data) {
    transactionMonth = data;
    notifyListeners();
  }

  changeTransactionCommission(data) {
    commission = data;
    notifyListeners();
  }

  changeReceiver(data) {
    receiverName = data;
    notifyListeners();
  }

  void addBlacklist(Map<String, dynamic>? data) {
    if (data == null) return;
    blacklistCommission = Map<String, dynamic>.from(data);
    notifyListeners();
  }

  isOpenDay(data) {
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
