// ignore_for_file: curly_braces_in_flow_control_structures, unnecessary_null_comparison, prefer_typing_uninitialized_variables, unused_local_variable, use_build_context_synchronously, file_names
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:robus/models/VersmentModel.dart';
import 'package:robus/models/credit.dart';
import 'package:robus/models/envoi.dart';
import 'package:robus/models/facture.dart';
import 'package:robus/models/notification.dart';
import 'package:robus/models/offer.dart';
import 'package:robus/models/rechargement.dart';
import 'package:robus/models/transfert.dart';
import 'package:robus/models/uv.dart';
import 'package:robus/models/virement.dart';
import 'package:robus/models/wallet_phone_choose.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/views/auth/login.dart';
import 'package:robus/widets/pin.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import '../models/command.dart';

class DatabaseHelper extends ChangeNotifier {
  /// Services fermés depuis l'admin (ex. mobile_zone, international_zone), renvoyés avec la liste des services.
  static List<String> closedServices = [];

  var status;
  var token;

  getProvider() async {
    try {
      String myUrl = "${apiUrl}user/providers";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      closedServices = ((extractedData["closed_services"] as List?) ?? const [])
          .map((e) => e.toString())
          .toList();
      Map<String, dynamic> data = extractedData["Wallets"];
      return data;
    } catch (error) {}
  }

  getProviderByCountry(String name) async {
    try {
      String myUrl = "${apiUrl}user/countries/inter/$name";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      Map<String, dynamic> data = extractedData["Wallets"];
      return data;
    } catch (error) {}
  }

  getProviderCommission() async {
    try {
      String myUrl = "${apiUrl}user/dashboardCommissions";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      Map<String, dynamic> data = extractedData["commissions"];
      return data;
    } catch (error) {}
  }

  Future<Map<String, dynamic>> calculatePixelInnovAmount({
    required int pixelServiceId,
    required double amount,
    String? currency,
    String? debitNumber,
    int? debitServiceId,
  }) async {
    try {
      final body = <String, dynamic>{
        'pixel_service_id': pixelServiceId,
        'amount': amount.toInt(),
      };
      if (currency != null && currency.isNotEmpty) body['currency'] = currency;
      if (debitNumber != null && debitNumber.length >= 8) {
        body['debit_number'] = debitNumber;
        if (debitServiceId != null) body['debit_service_id'] = debitServiceId;
      }

      final response = await http.post(
        Uri.parse('${apiUrl}pixelInnov/calculate'),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> initiatePixelInnovWalletPayment({
    required int pixelServiceId,
    required double amount,
    required String destination,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${apiUrl}pixelInnov/initialize-wallet'),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode({
          'pixel_service_id': pixelServiceId,
          'amount': amount.toInt(),
          'destination': destination,
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> initiatePixelInnovPayment({
    required int pixelServiceId,
    required double amount,
    required String destination,
    String? debitNumber,
    int? debitServiceId,
    String? omOtp,
    String? currency,
  }) async {
    try {
      final body = <String, dynamic>{
        'pixel_service_id': pixelServiceId,
        'amount': amount.toInt(),
        'destination': destination,
      };
      if (debitNumber != null && debitNumber.isNotEmpty) {
        body['debit_number'] = debitNumber;
        if (debitServiceId != null) body['debit_service_id'] = debitServiceId;
      }
      if (omOtp != null && omOtp.isNotEmpty) body['om_otp'] = omOtp;
      if (currency != null && currency.isNotEmpty) body['currency'] = currency;

      final response = await http.post(
        Uri.parse('${apiUrl}pixelInnov/initialize'),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  // Dans DatabaseHelper class
  Future<Map<String, dynamic>> initiatePaystackPayment({
    required double amount,
    required String email,
    required String reference,
    Map<String, dynamic>? metadata,
    String? callbackUrl,
  }) async {
    try {
      String myUrl = "${apiUrl}paystack/initialize";

      final response = await http.post(
        Uri.parse(myUrl),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode({
          'amount': (amount).toInt(),
          'email': email,
          'reference': reference,
          'metadata': metadata,
          if (callbackUrl != null) 'callback_url': callbackUrl,
        }),
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        // return data;
        return data;
      }

      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  /// Retourne les services International zone depuis le nouvel endpoint dédié.
  /// Structure retournée : { 'zone': 'XOF', 'user_country': {...}, 'countries': [...] }
  Future<Map<String, dynamic>> getPixelInnovZoneServices({
    String? operationType,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (operationType != null) queryParams['operation_type'] = operationType;

      final uri = Uri.parse(
        '${apiUrl}pixelInnov/zone-services',
      ).replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: await getHeader());
      final data = json.decode(response.body);
      if (data['status'] != true) return {};
      return Map<String, dynamic>.from(data);
    } catch (e) {
      return {};
    }
  }

  /// Mode du lien de paiement partagé selon l'API active : 'pixel' (avec 'link') ou 'paystack'.
  Future<Map<String, dynamic>> getShareLinkConfig() async {
    try {
      final response = await http.get(
        Uri.parse('${apiUrl}pixelInnov/share-link'),
        headers: await getHeader(),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'mode': 'paystack'};
    }
  }

  Future<Map<String, dynamic>> checkPixelInnovStatus({
    required String transactionId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${apiUrl}pixelInnov/status'),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode({'transaction_id': transactionId}),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<List<dynamic>> getPixelInnovServices({
    String operationType = 'Cash Out',
  }) async {
    try {
      final uri = Uri.parse(
        '${apiUrl}pixelInnov/services',
      ).replace(queryParameters: {'operation_type': operationType});
      final response = await http.get(uri, headers: await getHeader());
      final data = json.decode(response.body);
      if (data['status'] == true && data['data'] is List) {
        return List<dynamic>.from(data['data']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<dynamic>> getPixelInnovDepositZoneServices() async {
    try {
      final response = await http.get(
        Uri.parse('${apiUrl}pixelInnov/deposit-zone/services'),
        headers: await getHeader(),
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200 &&
          data['status'] == true &&
          data['data'] is List) {
        return List<dynamic>.from(data['data']);
      }
      throw Exception(data['message'] ?? 'Services Dépôt Zone Locale indisponibles');
    } catch (e) {
      rethrow;
    }
  }

  static final Map<String, Map<String, dynamic>> _mobileZoneCache = {};
  static final Map<String, DateTime> _mobileZoneCacheTime = {};
  static const Duration _mobileZoneCacheTtl = Duration(minutes: 10);

  Future<Map<String, dynamic>> getMobileZoneTransferServices({
    required String operationType,
  }) async {
    final cacheKey = 'mobile_zone_$operationType';
    final now = DateTime.now();
    final cachedAt = _mobileZoneCacheTime[cacheKey];
    if (cachedAt != null &&
        now.difference(cachedAt) < _mobileZoneCacheTtl &&
        _mobileZoneCache.containsKey(cacheKey)) {
      return _mobileZoneCache[cacheKey]!;
    }
    try {
      final uri = Uri.parse(
        '${apiUrl}pixelInnov/mobile-transfer/services',
      ).replace(queryParameters: {'operation_type': operationType});
      final response = await http.get(uri, headers: await getHeader());
      final data = json.decode(response.body);
      if (data['status'] != true) return {};
      final result = Map<String, dynamic>.from(data);
      _mobileZoneCache[cacheKey] = result;
      _mobileZoneCacheTime[cacheKey] = now;
      return result;
    } catch (e) {
      return {};
    }
  }

  Future<Map<String, dynamic>> calculateMobileZoneTransfer({
    required int senderServiceId,
    required int recipientServiceId,
    required double amount,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${apiUrl}pixelInnov/mobile-transfer/calculate'),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode({
          'sender_service_id': senderServiceId,
          'recipient_service_id': recipientServiceId,
          'amount': amount.toInt(),
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> initiateMobileZoneTransfer({
    required int senderServiceId,
    required String senderPhone,
    required int recipientServiceId,
    required String recipientPhone,
    required double amount,
    String? omOtp,
  }) async {
    try {
      final body = <String, dynamic>{
        'sender_service_id': senderServiceId,
        'sender_phone': senderPhone,
        'recipient_service_id': recipientServiceId,
        'recipient_phone': recipientPhone,
        'amount': amount.toInt(),
      };
      if (omOtp != null && omOtp.isNotEmpty) body['om_otp'] = omOtp;

      final response = await http.post(
        Uri.parse('${apiUrl}pixelInnov/mobile-transfer/initialize'),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> checkMobileZoneTransferStatus({
    required int transferId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${apiUrl}pixelInnov/mobile-transfer/status'),
        headers: {...await getHeader(), 'Content-Type': 'application/json'},
        body: jsonEncode({'transfer_id': transferId}),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyPaystackTransaction({
    required String reference,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${apiUrl}paystack/verify/$reference'),
        headers: await getHeader(),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> rechargeOperator({
    required String phone,
    required double amount,
    required String operatorId,
    required String transactionReference,
    required String indicative,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${apiUrl}operator/recharge'),
        headers: await getHeader(),
        body: json.encode({
          'phone': phone,
          'amount': amount,
          'operator_id': operatorId,
          'transaction_reference': transactionReference,
          'indicative': indicative,
        }),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  Future<void> saveTransaction(Map<String, dynamic> transactionData) async {
    // Sauvegarder dans les préférences partagées
    final prefs = await SharedPreferences.getInstance();
    final transactions = prefs.getStringList('transactions') ?? [];
    transactions.add(json.encode(transactionData));
    await prefs.setStringList('transactions', transactions);
  }

  getProviderBlackCommission() async {
    try {
      String myUrl = "${apiUrl}user/blockCommissions";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      Map<String, dynamic> data = extractedData['blockCommissions'];
      return data;
    } catch (error) {}
  }

  Future<Map<String, dynamic>> getTransactionJournalier() async {
    try {
      String myUrl = "${apiUrl}user/merchants/historicals";

      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );

      final Map<String, dynamic> extractedData = json.decode(response.body);

      return extractedData;
    } catch (error) {
      print('Erreur API getTransactionJournalier: $error');
      return {}; // ✅ JAMAIS null
    }
  }

  getStateJournalier() async {
    try {
      String myUrl = "${apiUrl}user/merchants/historical/evolutions";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      final data = extractedData;
      return data;
    } catch (error) {}
  }

  getTransactionMonth() async {
    try {
      String myUrl = "${apiUrl}user/merchants/historical/month_evolutions";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      final data = extractedData;
      return data;
    } catch (error) {}
  }

  getOffers() async {
    try {
      String myUrl = "${apiUrl}user/offers";
      List<OfferModel> items;
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData['data'];
      items = data.map((model) => OfferModel.fromJson(model)).toList();
      return items;
    } catch (error) {}
  }

  getCurrencie() async {
    try {
      String myUrl = "${apiUrl}currencies";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List data = extractedData["data"];
      return data;
    } catch (error) {}
  }

  getNotifications() async {
    try {
      String myUrl = "${apiUrl}user/notifications";
      List<NotificationModel> items;
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData['data'];
      items = data.map((model) => NotificationModel.fromJson(model)).toList();
      return items;
    } catch (error) {}
  }

  getNotificationMessages() async {
    try {
      String myUrl = "${apiUrl}user/messages";
      List<NotificationModel> items;
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData['data'];
      items = data.map((model) => NotificationModel.fromJson(model)).toList();
      return items;
    } catch (error) {}
  }

  getDashboard(context) async {
    try {
      String myUrl = "${apiUrl}user/dashboard";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      if (!extractedData['success']) {
        final combineProvider = Provider.of<CombineProvider>(
          context,
          listen: false,
        );
        combineProvider.isOpenDay(extractedData);
      } else {
        Map data = extractedData["historicals"];
        return data;
      }
    } catch (error) {}
  }

  Future<Map<String, dynamic>> getDashHistories(
    BuildContext context,
    int page, {
    String search = '',
    int perPage = 20,
  }) async {
    try {
      final String myUrl =
          "${apiUrl}user/historicals?page=$page&per_page=$perPage${search.isNotEmpty ? '&search=$search' : ''}";

      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      if (response.statusCode != 200) {
        throw Exception('Erreur API: ${response.statusCode}');
      }

      final Map<String, dynamic> extractedData = json.decode(response.body);
      final Map<String, dynamic> data = extractedData["historicals"] ?? {};
      return data;
    } catch (error) {
      debugPrint('Erreur getDashHistories API: $error');
      return {};
    }
  }

  getHistories(context, int page, {String search = ''}) async {
    try {
      String myUrl = "${apiUrl}user/historicals?page=$page";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      Map data = extractedData["historicals"];
      return data;
    } catch (error) {}
  }

  getLocations(context, {String search = ''}) async {
    try {
      String myUrl = "${apiUrl}undersdistributors/locations";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      Map data = extractedData;
      return data;
    } catch (error) {}
  }

  getKYCFile() async {
    try {
      String myUrl = "${apiUrl}user/info/kyc";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      Map data = extractedData;
      return data;
    } catch (error) {}
  }

  getCountry() async {
    try {
      String myUrl = "${apiUrl}countries";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData["data"];
      return data;
    } catch (error) {}
  }

  getCities(int id) async {
    try {
      String myUrl = "${apiUrl}countrie/$id";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData["data"];
      return data;
    } catch (error) {}
  }

  getCountryWhenUserInCI() async {
    try {
      String myUrl = "${apiUrl}countries/civ";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData["data"];
      return data;
    } catch (error) {}
  }

  getCountryWhenUserNotInCI() async {
    try {
      String myUrl = "${apiUrl}user/countries/inter";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData["data"];
      return data;
    } catch (error) {}
  }

  getCitie() async {
    try {
      String myUrl = "${apiUrl}cities";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData["data"];
      return data;
    } catch (error) {}
  }

  searchUser(String name, String ref) async {
    try {
      String myUrl = name == 'Robus'
          ? "${apiUrl}user/search/$ref"
          : "${apiUrl}user/search_user/$ref";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      final extractedData = json.decode(response.body);
      return extractedData;
    } catch (error) {}
  }

  searchUserInternational(String ref) async {
    try {
      String myUrl = "${apiUrl}user/search_inter/$ref";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      final extractedData = json.decode(response.body);
      return extractedData;
    } catch (error) {}
  }

  convertisseur(String amount, String devise) async {
    try {
      String myUrl = "${apiUrl}user/converters/info_converters/$amount/$devise";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      final extractedData = json.decode(response.body);
      return extractedData;
    } catch (error) {}
  }

  markAsRead(String id) async {
    try {
      String myUrl = "${apiUrl}user/notifications/$id";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      final extractedData = json.decode(response.body);
      return extractedData;
    } catch (error) {}
  }

  faqs() async {
    try {
      String myUrl = "${apiUrl}faqs";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
      );
      Map<String, dynamic> extractedData = json.decode(response.body);
      List<dynamic> data = extractedData["data"];
      return data;
    } catch (error) {}
  }

  // FUNCTIONNALITIES
  sendEnvoi(
    String name,
    String number,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/transactions/store";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: name == 'Robus'
            ? {
                "provider": '$providerId',
                "amount": '$montantEnvoyer',
                "num_wallet": number,
              }
            : {
                "provider": '$providerId',
                "amount": '$montantEnvoyer',
                "phone": number,
              },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendTresortMoney(
    String name,
    String number,
    String fullName,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/tresorts/store";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "phone": number,
          "full_name": fullName,
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendTresortMoneyDrawal(
    String name,
    String number,
    String fullName,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/tresorts/store/true";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "phone": number,
          "full_name": fullName,
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendVersmentInterTwo(
    int providerId,
    String number,
    String bankCode,
    String guichetCode,
    String numeberAuthers,
    dynamic montantEnvoyer,
    String name,
    int countryId,
    String nameUsers,
  ) async {
    try {
      String myUrl = "${apiUrl}user/inters/store";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),

        body: {
          "provider": '$providerId',
          "num_accompte": '$number',
          "bank_code": '$bankCode',
          "guichet_code": '$guichetCode',
          "num_authers": '$numeberAuthers',
          "amount": '$montantEnvoyer',
          "country": '$countryId',
          "name": nameUsers,
          "provider_type": '9',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendVersment(
    String name,
    String number,
    String bankCode,
    String guichetCode,
    String numeberAuthers,
    dynamic montantEnvoyer,
    int providerId,
    String nameCustumer,
  ) async {
    try {
      String myUrl = "${apiUrl}user/versments/store";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "num_accompte": '$number',
          "bank_code": '$bankCode',
          "name": '$nameCustumer',
          "guichet_code": '$guichetCode',
          "num_authers": '$numeberAuthers',
          "amount": '$montantEnvoyer',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendDjamo(
    String name,
    String number,
    String fullName,
    File rectoCommander,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/djamo/store";
      var request = http.MultipartRequest('POST', Uri.parse(myUrl));
      request.headers.addAll(await getHeader());

      // Champs texte
      request.fields['provider'] = providerId.toString();
      request.fields['amount'] = montantEnvoyer.toString();
      request.fields['phone'] = number;
      request.fields['full_name'] = fullName;

      // Ajouter le fichier image
      request.files.add(
        await http.MultipartFile.fromPath('image_piece', rectoCommander.path),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        bool status = response.body.contains('errors');
        if (status) {
        } else {
          return data;
        }
      } else {
        print('Erreur serveur: ${response.body}');
      }
    } catch (error) {
      print('Erreur sendDjamo: $error');
    }
  }

  sendBankSend(
    String name,
    String number,
    String fullName,
    String phoneVirement,
    String numeroCompteVirement,
    String identifiantRechargement,
    String nomRechargement,
    String addressCommander,
    File? versoCommander,
    int countryRechargementId,
    String numeroCommander,
    File? rectoCommander,
    dynamic montantEnvoyer,
    int providerId,
    String emailCommander,
    String typeChoixFacture,
  ) async {
    try {
      String myUrl = "${apiUrl}user/bank_send/store";
      var request = http.MultipartRequest('POST', Uri.parse(myUrl));
      request.headers.addAll(await getHeader());
      request.fields['provider'] = providerId.toString();
      request.fields['amount'] = montantEnvoyer.toString();
      request.fields['phone_out'] = number;
      request.fields['country_id'] = countryRechargementId.toString();
      request.fields['name_custumer'] = nomRechargement;
      request.fields['name_sender'] = fullName;
      request.fields['num_piece'] = numeroCommander;
      request.fields['date_piece'] = addressCommander;
      request.fields['account_number'] = numeroCompteVirement;
      request.fields['name'] = emailCommander;
      request.fields['phone_expe'] = phoneVirement;
      request.fields['swit_code'] = identifiantRechargement;
      request.fields['type_piece'] = typeChoixFacture;

      if (rectoCommander != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image_piece',
            rectoCommander!.path,
          ),
        );
      }

      if (versoCommander != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image_bakend',
            versoCommander!.path,
          ),
        );
      }
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        bool status = response.body.contains('errors');
        if (status) {
        } else {
          return data;
        }
      } else {
        print('Erreur serveur: ${response.body}');
      }
    } catch (error) {
      print('Erreur sendDjamo: $error');
    }
  }

  sendDjamoDrawal(
    String name,
    String number,
    String fullName,
    File rectoCommander,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/djamo/store/true";
      var request = http.MultipartRequest('POST', Uri.parse(myUrl));
      request.headers.addAll(await getHeader());

      // Champs texte
      request.fields['provider'] = providerId.toString();
      request.fields['amount'] = montantEnvoyer.toString();
      request.fields['phone'] = number;
      request.fields['full_name'] = fullName;

      // Ajouter le fichier image
      request.files.add(
        await http.MultipartFile.fromPath('image_piece', rectoCommander.path),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        bool status = response.body.contains('errors');
        if (status) {
        } else {
          return data;
        }
      } else {
        print('Erreur serveur: ${response.body}');
      }
    } catch (error) {
      print('Erreur sendDjamo: $error');
    }
  }

  sendPush(
    String number,
    String fullName,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/push/store";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "phone": number,
          "full_name": fullName,
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendTransfertDrawal(
    String name,
    String number,
    dynamic montantEnvoyer,
    int providerId,
    String addressCommander,
  ) async {
    try {
      String myUrl = "${apiUrl}user/transactions/drawal_mooney";
      final prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "reference": addressCommander,
          "phone": number,
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendPushDrawal(
    String name,
    String number,
    String fullName,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      print(number);
      print(fullName);
      print(montantEnvoyer);
      print(providerId);
      String myUrl = "${apiUrl}user/push/store/true";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "phone": number,
          "full_name": fullName,
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  search(
    String type,
    amount, {
    String walletId = '',
    dynamic providerId = 0,
    String country = '',
  }) async {
    try {
      String myUrl = type == 'envoi'
          ? "${apiUrl}user/search_transaction/$amount"
          : type == 'received_envoi'
          ? "${apiUrl}user/search_transaction_received/$amount"
          : type == 'robus'
          ? "${apiUrl}user/search_transaction_robus_commission/$walletId/$amount"
          : type == 'received_robus'
          ? "${apiUrl}user/search_transaction_robus_commission_received/$walletId/$amount"
          : type == 'offer'
          ? "${apiUrl}user/search_payment_offer/$amount"
          : type == 'received_offer'
          ? "${apiUrl}user/search_payment_offer_received/$amount"
          : type == 'payment'
          ? "${apiUrl}user/search_payment/$amount"
          : type == 'received_payment'
          ? "${apiUrl}user/search_payment_received/$amount"
          : type == 'reload_uv'
          ? "${apiUrl}user/search_reload/$amount"
          : type == 'reload_uv'
          ? "${apiUrl}user/search_reload/$amount"
          : type == 'reload_share_uv'
          ? "${apiUrl}user/search_share_reload/$amount"
          : type == 'reload_share_uv'
          ? "${apiUrl}user/search_share_reload/$amount"
          : type == 'xbet_drawal_transaction'
          ? "${apiUrl}user/search_first_onexbet/$amount/true"
          : type == 'xbet_depot_transaction'
          ? "${apiUrl}user/search_first_onexbet/$amount/false"
          : type == 'versement'
          ? "${apiUrl}user/search_virement/$amount"
          : type == 'received_versement'
          ? "${apiUrl}user/search_virement_received/$amount"
          : type == 'credit'
          ? "${apiUrl}user/search_phone_credit/$amount"
          : type == 'received_credit'
          ? "${apiUrl}user/search_phone_credit/$amount"
          : type == 'rechargement'
          ? "${apiUrl}user/search_reload_card/$amount"
          : type == 'received_rechargement'
          ? "${apiUrl}user/search_reload_card_received/$providerId/$amount"
          : type == 'inter-payment-canal'
          ? "${apiUrl}user/search_payment_offer/$amount"
          : type == 'received_inter-payment-canal'
          ? "${apiUrl}user/search_payment_offer_received/$amount"
          : type == 'inter-payment-other'
          ? "${apiUrl}user/paiement_invoice_inter/$amount"
          : type == 'received_inter-payment-other'
          ? "${apiUrl}user/paiement_invoice_inter_received/$amount"
          : type == 'inter-credit'
          ? "${apiUrl}user/paiement_phone_credit_inter/$amount"
          : type == 'received_inter-credit'
          ? "${apiUrl}user/paiement_phone_credit_inter_received/$amount"
          : type == 'inter-versement'
          ? "${apiUrl}user/paiement_virement_inter/$amount"
          : type == 'received_inter-versement'
          ? "${apiUrl}user/paiement_virement_inter_received/$amount"
          : type == 'inter-rechargement'
          ? "${apiUrl}user/paiement_reload_card_inter/$amount"
          : type == 'received_inter-rechargement'
          ? "${apiUrl}user/paiement_reload_card_inter_received/$amount"
          : type == 'inter-robus' || type == 'inter-money'
          ? "${apiUrl}user/search_payment_inter_out/$country/$amount/$providerId"
          : type == 'received_inter-robus' || type == 'received_inter-money'
          ? "${apiUrl}user/search_payment_inter_out_received/$country/$amount/$providerId"
          : type == 'wave'
          ? '${apiUrl}user/search_wave/$amount'
          : type == 'received_wave'
          ? '${apiUrl}user/search_wave_received/$amount'
          : type == '1xbet'
          ? '${apiUrl}user/search_onexbet/$amount'
          : type == 'received_1xbet'
          ? '${apiUrl}user/search_onexbet_received/$amount'
          : type == '1xbetDrawal'
          ? '${apiUrl}user/search_onexbet/$amount/true'
          : type == 'received_1xbet_drawal'
          ? '${apiUrl}user/search_onexbet_received/$amount'
          : type == 'tresort'
          ? "${apiUrl}user/search_tresorts/$amount"
          : type == 'tresort_drawal'
          ? "${apiUrl}user/search_tresorts/$amount/true"
          : type == 'push_drawal'
          ? "${apiUrl}user/search_push/$amount/true"
          : type == 'djamo_drawal'
          ? "${apiUrl}user/search_djamo/$amount/true"
          : type == 'received_tresort'
          ? "${apiUrl}user/search_tresort_received/$amount"
          : type == 'push'
          ? "${apiUrl}user/search_push/$amount"
          : type == 'received_push'
          ? "${apiUrl}user/search_push_received/$amount"
          : type == 'versment'
          ? "${apiUrl}user/search_versement/$amount/$providerId"
          : type == 'received_versment'
          ? "${apiUrl}user/search_versement_received/$amount/$providerId"
          : type == 'djamo'
          ? "${apiUrl}user/search_djamo/$amount"
          : type == 'received_djamo'
          ? "${apiUrl}user/search_djamo_received/$amount"
          : type == 'djamo_inter'
          ? "${apiUrl}user/search_inter_djamo/$country/$amount"
          : type == 'received_inter_djamo'
          ? "${apiUrl}user/search_inter_djamo_received/$country/$amount"
          : type == 'push_inter'
          ? "${apiUrl}user/search_inter_push/$country/$amount"
          : type == 'received_inter_push'
          ? "${apiUrl}user/search_inter_push_received/$country/$amount"
          : type == 'bank_send_inter'
          ? "${apiUrl}user/search_bank_send/$amount/$country"
          : type == 'received_bank_send_inter'
          ? "${apiUrl}user/search_bank_send/$amount/$country"
          : type == 'tresort_inter'
          ? "${apiUrl}user/search_inter_tresorts/$country/$amount"
          : type == 'received_inter_tresort'
          ? "${apiUrl}user/search_inter_tresort_received/$country/$amount"
          : type == 'versment_inter'
          ? "${apiUrl}user/search_inter_versement/$country/$amount"
          : type == 'received_inter_versment'
          ? "${apiUrl}user/search_inter_versement_received/$country/$amount"
          : type == 'retrait'
          ? '${apiUrl}user/search_transaction_robus_drawals/$amount'
          : type == 'drawal_transaction'
          ? "${apiUrl}user/search_drawal_mooney/$amount/$providerId"
          : type == 'received_retrait'
          ? '${apiUrl}user/search_transaction_robus_received_drawals/$amount'
          : '';
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      final extractedData = json.decode(response.body);
      return extractedData;
    } catch (error) {}
  }

  searchRobusWhenUserInCI(
    String type,
    int countryId,
    String country,
    amount,
    int providerId,
  ) async {
    try {
      String myUrl =
          type == 'received_inter-robus' || type == 'received_inter-money'
          ? "${apiUrl}user/search_payment_inter_out_received/$country/$amount/$providerId"
          : "${apiUrl}user/search_payment_inter_out/$country/$amount/$providerId";
      final response = await http.get(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      final extractedData = json.decode(response.body);
      return extractedData;
    } catch (error) {}
  }

  sendFacture(
    String name,
    dynamic montantEnvoyer,
    String number,
    int offerId,
    int typeChoix,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/payments/store";

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: providerId == 10
            ? {
                "provider": '$providerId',
                "name": name,
                "amount": '$montantEnvoyer',
                "number_contract": number,
              }
            : providerId == 8
            ? {
                "provider": '$providerId',
                "name": name,
                "facture_choix_type": '$typeChoix',
                "amount": '$montantEnvoyer',
                "id_invoice": number,
              }
            : providerId == 7 && typeChoix == 1
            ? {
                "provider": '$providerId',
                "paiementChoix_phone": '$typeChoix',
                "offer": '$offerId',
                "number_phone": number,
                "name": name,
              }
            : providerId == 7 && typeChoix == 2
            ? {
                "provider": '$providerId',
                "paiementChoix_phone": '$typeChoix',
                "offer": '$offerId',
                "number_decoder": number,
                "name": name,
              }
            : {},
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendTransfertInternationalFacture(
    String name,
    dynamic montantEnvoyer,
    String number,
    int offerId,
    int typeChoix,
    int countryId,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/inters/store";

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: providerId == 54
            ? {
                "provider": '$providerId',
                "name": name,
                "amount": '$montantEnvoyer',
                "number_contract": number,
                "country": '$countryId',
                "provider_type": '5',
              }
            : providerId == 53
            ? {
                "provider": '$providerId',
                "name": name,
                "facture_choix_type": '$typeChoix',
                "amount": '$montantEnvoyer',
                "id_invoice": number,
                "country": '$countryId',
                "provider_type": '5',
              }
            : providerId == 52 && typeChoix == 1
            ? {
                "provider": '$providerId',
                "paiementChoix_phone": '$typeChoix',
                "offer": '$offerId',
                "number_phone": number,
                "country": '$countryId',
                "provider_type": '5',
                "name": name,
              }
            : providerId == 52 && typeChoix == 2
            ? {
                "provider": '$providerId',
                "paiementChoix_phone": '$typeChoix',
                "offer": '$offerId',
                "number_decoder": number,
                "country": '$countryId',
                "provider_type": '5',
                "name": name,
              }
            : {},
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  Future<dynamic> sendTransfertInternationalMobileMoney(
    String name,
    String number,
    dynamic montantEnvoyer,
    int countryId,
    int providerId,
    String? nameCustomer,
    String? numberCustomer,
    String? datePiece,
    String? nameReceiver,
    String? numberReceiver,
    String? bankName,
    File? rectoCommander,
    File? versoCommander,
    String? typeChoixFacture,
  ) async {
    try {
      final String myUrl = "${apiUrl}user/inters/store";
      final request = http.MultipartRequest('POST', Uri.parse(myUrl));

      request.headers.addAll(await getHeader());

      // Champs communs
      request.fields['provider'] = providerId.toString();
      request.fields['amount'] = montantEnvoyer.toString();
      request.fields['country'] = countryId.toString();
      request.fields['provider_type'] = '1';

      /// 🔹 Cas ROBUS
      if (name == 'Robus') {
        request.fields['number_compte'] = number;
      }
      /// 🔹 Cas Mobile Money / Banque
      else {
        request.fields['phone'] = number;

        if (nameCustomer != null)
          request.fields['name_custumer'] = nameCustomer;
        if (numberCustomer != null)
          request.fields['number_customer'] = numberCustomer;
        if (datePiece != null) request.fields['date_piece'] = datePiece;
        if (nameReceiver != null) request.fields['name_sender'] = nameReceiver;
        if (numberReceiver != null)
          request.fields['account_number'] = numberReceiver;
        if (bankName != null) request.fields['name'] = bankName;
        if (typeChoixFacture != null)
          request.fields['type_piece'] = typeChoixFacture;

        // Images optionnelles
        if (rectoCommander != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'image_piece',
              rectoCommander!.path,
            ),
          );
        }

        if (versoCommander != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'image_bakend',
              versoCommander!.path,
            ),
          );
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final data = json.decode(response.body);
      final status = response.body.contains('errors');

      if (status) {
        if (kDebugMode) {
          print('Erreur : ${data["error"] ?? response.body}');
        }
        return null;
      }

      return data;
    } catch (error) {
      if (kDebugMode) {
        print('Exception sendTransfertInternationalMobileMoney: $error');
      }
      return null;
    }
  }

  sendTransfertInternationalCredit(
    String phone,
    dynamic montantEnvoyer,
    int countryId,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/inters/store";
      final prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "phone": phone,
          "amount": '$montantEnvoyer',
          "country": '$countryId',
          "provider_type": '6',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendTransfertInternationalVersement(
    String phone,
    String compte,
    String firstname,
    String lastname,
    dynamic montantEnvoyer,
    int countryId,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/inters/store";
      final prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "firstname": firstname,
          "lastname": lastname,
          "phone": phone,
          "account_number": '$compte',
          "country": '$countryId',
          "provider_type": '7',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendTransfertInternationalPush(
    String phone,
    String name,
    dynamic montantEnvoyer,
    int countryId,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/inters/store";
      final prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "name_custumer": name,
          "phone": phone,
          "country": '$countryId',
          "provider_type": '1',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendTransfertInternationalDjamo(
    String phone,
    String name,
    dynamic montantEnvoyer,
    File rectoCommander,
    int countryId,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/inters/store";
      var request = http.MultipartRequest('POST', Uri.parse(myUrl));
      final prefs = await SharedPreferences.getInstance();
      request.headers.addAll(await getHeader());

      // Champs texte
      request.fields.addAll({
        'provider': providerId.toString(),
        'amount': montantEnvoyer.toString(),
        'phone': phone,
        'name_custumer': name,
        'provider_type': '1',
        'country': countryId.toString(),
      });

      // Ajouter le fichier image
      request.files.add(
        await http.MultipartFile.fromPath('image_piece', rectoCommander.path),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        bool status = response.body.contains('errors');
        if (status) {
        } else {
          return data;
        }
      } else {
        print('Erreur serveur: ${response.body}');
      }
    } catch (error) {}
  }

  sendTransfertInternationalRechargement(
    String carte,
    dynamic montantEnvoyer,
    String fullname,
    int countryId,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/inters/store";
      final prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "account_number": carte,
          "country": '$countryId',
          "name": fullname,
          "provider_type": '8',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendVirement(
    String phone,
    String compte,
    String firstname,
    String lastname,
    dynamic montantEnvoyer,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/virements/store";
      final prefs = await SharedPreferences.getInstance();
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "firstname": firstname,
          "lastname": lastname,
          "phone": phone,
          "number_compte": compte,
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendRechargement(
    String carte,
    dynamic montantEnvoyer,
    String fullname,
    int providerId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/reload_cards/store";
      final prefs = await SharedPreferences.getInstance();

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "amount": '$montantEnvoyer',
          "num_carte": '$carte',
          "name": fullname,
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendCommandeSoisMeme(String email, String address, int providerId) async {
    try {
      String myUrl = "${apiUrl}user/order_cards/store";
      final prefs = await SharedPreferences.getInstance();

      final uri = Uri.parse(myUrl);
      var response = http.MultipartRequest('POST', uri);
      response.headers['Content-Type'] = "multipart/form-data";
      response.headers['authorization'] =
          "Bearer ${json.decode(prefs.getString('userData')!)['token']}";
      response.fields['provider'] = '$providerId';
      response.fields['email'] = email;
      response.fields['address'] = address;
      http.Response resp = await http.Response.fromStream(
        await response.send(),
      );
      final extractedData = json.decode(resp.body);
      final data = extractedData;
      return data;
    } catch (error) {}
  }

  sendCommandeOther(
    String phone,
    String cardNumber,
    String email,
    String address,
    int providerId, {
    File? recto,
    File? verso,
  }) async {
    try {
      String myUrl = "${apiUrl}user/order_cards_other/create";
      final prefs = await SharedPreferences.getInstance();

      final uri = Uri.parse(myUrl);
      var response = http.MultipartRequest('POST', uri);
      response.headers['Content-Type'] = "multipart/form-data";
      response.headers['authorization'] =
          "Bearer ${json.decode(prefs.getString('userData')!)['token']}";
      response.fields['provider'] = '$providerId';
      response.fields['email'] = email;
      response.fields['address'] = address;
      response.fields['phone'] = phone;
      response.fields['number_card'] = cardNumber;
      if (recto != null) {
        final pic = await http.MultipartFile.fromPath(
          'recto',
          recto.path,
          filename: recto.path,
        );
        response.files.add(pic);
      }
      if (verso != null) {
        final pic1 = await http.MultipartFile.fromPath(
          'verso',
          verso.path,
          filename: verso.path,
        );
        response.files.add(pic1);
      }
      http.Response resp = await http.Response.fromStream(
        await response.send(),
      );
      final extractedData = json.decode(resp.body);
      final data = extractedData;
      return data;
    } catch (error) {}
  }

  sendCredit(String phone, dynamic montantEnvoyer, int providerId) async {
    try {
      String myUrl = "${apiUrl}user/phone_credits/store";
      final prefs = await SharedPreferences.getInstance();

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "phone": phone,
          "amount": '$montantEnvoyer',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  sendWave(String phone, dynamic montantEnvoyer, int providerId) async {
    try {
      String myUrl = "${apiUrl}user/wave/store";
      final prefs = await SharedPreferences.getInstance();

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "provider": '$providerId',
          "phone": phone,
          "amount": '$montantEnvoyer',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  retraitFirstStep(dynamic amount, String walletId) async {
    try {
      String myUrl = "${apiUrl}user/transactions/first_step";
      final prefs = await SharedPreferences.getInstance();

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {"provider": '9', "amount": '$amount', "num_wallet": walletId},
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  retraitSecondStep(String code, String walletId) async {
    try {
      String myUrl = "${apiUrl}user/transactions/second_step";
      final prefs = await SharedPreferences.getInstance();

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {"code_validated": code, "num_wallet": walletId},
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  game(
    String fullname,
    String code,
    String amount,
    String country,
    String city,
    String identifiant,
    String type,
    int? countryId,
  ) async {
    try {
      String myUrl = "${apiUrl}user/oneXbet/store";
      final prefs = await SharedPreferences.getInstance();

      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
        body: {
          "full_name": fullname,
          "code_compte": code,
          "amount": amount,
          "countrie": country,
          "citie": city,
          "id_compte": identifiant,
          "id_xbet": identifiant,
          "country": '$countryId',
          "provider": countryId != null ? '87' : '107',
          "choose_type_transaction": type == 'Dépôt 1XBET' ? '1' : '2',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  moneyConversion() async {
    try {
      String myUrl = "${apiUrl}user/merchants/update_drawal/commission_drawal";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  singleMoneyConversion(int amount, String key) async {
    try {
      String myUrl = "${apiUrl}user/remonte_commissions/$amount/$key/create";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: await getHeader(),
      );
      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  // AUTHENTIFICATION

  isAuth(context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString('userData') != null &&
          json.decode(prefs.getString('userData')!)['token'] != null)
        return Navigator.pushNamed(context, Pin.routeName);
      else
        return Navigator.pushNamed(context, LoginPage.routeName);
    } catch (error) {}
  }

  loginUserCustumers(String phone, String password) async {
    try {
      String myUrl = "${apiUrl}auth/login";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
        body: {"phone": phone, "password": password},
      );

      status = response.body.contains('errors');

      var data = json.decode(response.body);

      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        if (data["success"] == true && data["pending_validation"] != true) {
          final userInfo = json.encode({
            "user": data["user"],
            'token': data["access_token"],
            'token_type': data["token_type"],
            "code": password,
          });
          _save(userInfo, 'userData');
        }
        return data;
      }
    } catch (error) {
      if (kDebugMode) {
        print("ERROR: $error");
      }
    }
  }

  loginUser(String phone, String password, String code, device) async {
    try {
      String myUrl = "${apiUrl}auth/merchants/login";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
        body: {
          "email": phone,
          "password": password,
          "code": code,
          "device_meta_data": "$device" ?? 'Test',
          // "device_meta_data": 'Test',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        if (data["success"] == true) {
          final userInfo = json.encode({
            "user": data["user"],
            'token': data["access_token"],
            'token_type': data["token_type"],
            "code": password,
          });
          _save(userInfo, 'userData');
        }
        return data;
      }
    } catch (error) {}
  }

  registerUser(String phone, String email, String country, String ville) async {
    try {
      String myUrl = "${apiUrl}auth/signUp";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
        body: {
          "phone": phone,
          "email": email,
          "country": country,
          "citie": ville,
        },
      );

      status = response.body.contains('error');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  activeUser(
    String firstname,
    String lastname,
    String quartier,
    String password,
    String code,
  ) async {
    try {
      String myUrl = "${apiUrl}auth/active_account";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
        body: {
          "firstname": firstname,
          "lastname": lastname,
          "zone": quartier,
          "password": password,
          "activation_code": code,
        },
      );

      status = response.body.contains('error');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        if (data["success"] == true && data["pending_validation"] != true) {
          final userInfo = json.encode({
            "user": data["user"],
            'token': data["access_token"],
            'token_type': data["token_type"],
            "code": password,
          });
          _save(userInfo, 'userData');
        }
        return data;
      }
    } catch (error) {}
  }

  updatePassword(int country, String phone) async {
    try {
      String myUrl = "${apiUrl}user/forget_password";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
        body: {"country": '$country', "phone": phone},
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  resend(String phone) async {
    try {
      String myUrl = "${apiUrl}auth/resendCode";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
        body: {"phone": phone},
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  otp(String phone, otp, device) async {
    try {
      String myUrl = "${apiUrl}auth/resendCode";
      final response = await http.post(
        Uri.parse(myUrl),
        headers: {'Accept': 'application/json'},
        body: {
          "phone": phone,
          "code": otp,
          "device_meta_data": "$device" ?? '',
        },
      );

      status = response.body.contains('errors');
      var data = json.decode(response.body);
      if (status) {
        if (kDebugMode) {
          print('data : ${data["error"]}');
        }
      } else {
        return data;
      }
    } catch (error) {}
  }

  kyc({File? recto, File? verso, File? picture}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String myUrl = "${apiUrl}user/info/active_compte";
      final uri = Uri.parse(myUrl);
      var response = http.MultipartRequest('POST', uri);
      response.headers['Content-Type'] = "multipart/form-data";
      response.headers['authorization'] =
          "Bearer ${json.decode(prefs.getString('userData')!)['token']}";
      if (recto != null && verso != null && picture != null) {
        final pic = await http.MultipartFile.fromPath(
          'selfie',
          picture.path,
          filename: picture.path,
        );
        final pic1 = await http.MultipartFile.fromPath(
          'front',
          recto.path,
          filename: recto.path,
        );
        final pic2 = await http.MultipartFile.fromPath(
          'back',
          verso.path,
          filename: verso.path,
        );
        response.files.add(pic);
        response.files.add(pic1);
        response.files.add(pic2);
      } else if (recto != null && verso != null && picture == null) {
        final pic1 = await http.MultipartFile.fromPath(
          'front',
          recto.path,
          filename: recto.path,
        );
        final pic2 = await http.MultipartFile.fromPath(
          'back',
          verso.path,
          filename: verso.path,
        );
        response.files.add(pic1);
        response.files.add(pic2);
      } else {
        final pic = await http.MultipartFile.fromPath(
          'selfie',
          picture!.path,
          filename: picture.path,
        );
        response.files.add(pic);
      }
      http.Response resp = await http.Response.fromStream(
        await response.send(),
      );
      final extractedData = json.decode(resp.body);
      final data = extractedData;
      return data;
    } catch (error) {}
  }

  updateUser(
    String firstname,
    String lastname,
    String email,
    oldPin,
    pin, {
    File? fileName,
  }) async {
    try {
      String myUrl = "${apiUrl}user/info/update";
      final prefs = await SharedPreferences.getInstance();

      final uri = Uri.parse(myUrl);
      var response = http.MultipartRequest('POST', uri);
      response.headers['Content-Type'] = "multipart/form-data";
      response.headers['authorization'] =
          "Bearer ${json.decode(prefs.getString('userData')!)['token']}";
      response.fields['firstname'] = firstname;
      response.fields['lastname'] = lastname;
      response.fields['email'] = email;
      if (oldPin != null) response.fields['currency_password'] = oldPin;
      if (pin != null) response.fields['password'] = pin;
      if (fileName != null) {
        final pic = await http.MultipartFile.fromPath(
          'image',
          fileName.path,
          filename: fileName.path,
        );
        response.files.add(pic);
      }
      http.Response resp = await http.Response.fromStream(
        await response.send(),
      );

      final extractedData = json.decode(resp.body);
      if (pin != null) {
        final userInfo = json.encode({
          "user": extractedData["user"],
          'token': json.decode(prefs.getString('userData')!)['token'],
          'token_type': json.decode(prefs.getString('userData')!)['token_type'],
          "code": pin,
        });
        prefs.remove('userData');
        _save(userInfo, 'userData');
      }
      final data = extractedData;
      return data;
    } catch (error) {}
  }

  Future<Map<String, String>> getHeader() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'Accept': 'application/json',
      'Authorization':
          'Bearer ${json.decode(prefs.getString('userData')!)['token']}',
    };
  }

  _save(token, key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, token);
    } catch (error) {
      if (kDebugMode) {
        print('ERROR: $error');
      }
    }
  }

  // PUSHER
  Future<void> pusher(BuildContext context, userWalletId) async {
    PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();
    final prefs = await SharedPreferences.getInstance();
    final history = Provider.of<CombineProvider>(context, listen: false);

    try {
      // Configuration améliorée
      await pusher.init(
        apiKey: '1b59c82b6a43f178073f',
        cluster: 'eu',
        authEndpoint: 'https://test.robus.africa/broadcasting/auth',
        authParams: {
          'headers': {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization':
                'Bearer ${json.decode(prefs.getString('userData')!)['token']}',
          },
        },
        onConnectionStateChange: (currentState, previousState) {},
        onError: (String message, int? code, dynamic e) {
          debugPrint('❌ Pusher Error: $message (code: $code)');
        },
        onSubscriptionSucceeded: (String channelName, dynamic data) {},
        onEvent: (event) {
          _handlePusherEvent(event, history);
        },
        onSubscriptionError: (String message, dynamic e) {},
        onDecryptionFailure: (String event, String reason) {},
      );

      // S'abonner à TOUS vos canaux
      final channels = [
        // Canaux "choose"
        'wallet-phone-choose-created',
        'wallet-bank-choose-created',
        'wallet-transfers-choose-created',
        'wallet-paiement-choose-created',
        'wallet-card-choose-created',
        'wallet-inter-choose-created',
        'wallet-xbet-choose-created',
        'wallet-versement-choose-created',
        'wallet-tresort-choose-created',
        'wallet-push-choose-created',
        'wallet-drawal-choose-created',
        'wallet-djamo-choose-created',
        'wallet-drawal-created',

        // Canaux de création
        'wallet-phone-created',
        'wallet-bank-created',
        'wallet-xbet-created',
        'wallet-versement-created',
        'wallet-tresort-created',
        'wallet-push-created',
        'wallet-djamo-created',
        'wallet-paiement-created',
        'wallet-transfers-created',
        'wallet-inter-created',
        'wallet-card-created',
        'wallet-reload-created',

        // Canaux de mise à jour
        'updated_phone',
        'updated_bank',
        'updated_paiement',
        'updated_transfers',
        'updated_inter',
        'updated_card',
        'updated_order_card',

        // Autres
        'user-single',
        'card-bank-created',
        'phone-credit-created',
      ];

      // S'abonner progressivement
      for (final channel in channels) {
        try {
          await pusher.subscribe(channelName: channel);
          await Future.delayed(Duration(milliseconds: 50));
        } catch (e) {
          debugPrint('⚠️ Erreur canal $channel: $e');
        }
      }

      await pusher.connect();
    } catch (error) {
      debugPrint('❌ Erreur Pusher: $error');
    }
  }

  void _handlePusherEvent(PusherEvent event, CombineProvider history) {
    try {
      // ⚠️ FILTRER LES ÉVÉNEMENTS SYSTEME DE PUSHER
      if (event.eventName.startsWith('pusher:')) {
        return;
      }

      Map<String, dynamic> data = {};

      // Gestion flexible des données
      if (event.data == null) {
        return;
      } else if (event.data is String) {
        try {
          data = json.decode(event.data) as Map<String, dynamic>;
        } catch (e) {
          return;
        }
      } else if (event.data is Map) {
        final Map<dynamic, dynamic> rawMap =
            event.data as Map<dynamic, dynamic>;

        // Vérifier si la Map est vide (cas des événements système)
        if (rawMap.isEmpty) {
          return;
        }

        data = rawMap.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );
      } else {
        return;
      }

      // Vérifier si les données contiennent un userId
      if (!data.containsKey('userId') || data['userId'] == null) {
        return;
      }

      // Vérifier l'utilisateur
      final eventUserId = data['userId']?.toString();
      final currentUserId = history.user?['id']?.toString();

      if (eventUserId != currentUserId) {
        return;
      }

      // Traiter selon le canal
      switch (event.channelName) {
        case 'updated_phone':
          if (event.eventName == 'update_wallet_phone') {
            _processUpdatedPhone(data, history);
            _updateBalanceFromEvent(data, history);
          }
          break;

        case 'wallet-phone-choose-created':
          if (event.eventName == 'Created_wallet_phone_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'user-single':
          _processUserSingle(data, history);
          break;

        case 'wallet-phone-created':
          _updateBalanceFromEvent(data, history);
          break;

        case 'wallet-bank-created':
          _updateBalanceFromEvent(data, history);
          break;

        case 'updated_bank':
          if (event.eventName == 'update_wallet_bank') {
            _processUpdatedBank(data, history);
          }
          break;

        case 'updated_paiement':
          if (event.eventName == 'update_wallet_paiement') {
            _processUpdatedPaiement(data, history);
          }
          break;

        case 'updated_transfers':
          if (event.eventName == 'update_wallet_transfers') {
            _processUpdatedTransfers(data, history);
          }
          break;

        case 'updated_inter':
          if (event.eventName == 'update_wallet_inter') {
            _processUpdatedInter(data, history);
          }
          break;

        case 'updated_card':
          if (event.eventName == 'update_wallet_card') {
            _processUpdatedCard(data, history);
          }
          break;

        // Canaux "choose"
        case 'wallet-bank-choose-created':
          if (event.eventName == 'Created_wallet_bank_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-transfers-choose-created':
          if (event.eventName == 'Created_wallet_transfers_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-paiement-choose-created':
          if (event.eventName == 'Created_wallet_paiement_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-card-choose-created':
          if (event.eventName == 'Created_wallet_card_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-inter-choose-created':
          if (event.eventName == 'Created_wallet_inter_choose') {
            _processWalletInterChooseCreated(data, history);
          }
          break;

        case 'wallet-xbet-choose-created':
          if (event.eventName == 'Created_wallet_xbet_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-drawal-choose-created':
          if (event.eventName == 'Created_wallet_drawal_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-versement-choose-created':
          if (event.eventName == 'Created_wallet_versement_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-tresort-choose-created':
          if (event.eventName == 'Created_wallet_tresort_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-push-choose-created':
          if (event.eventName == 'Created_wallet_push_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-djamo-choose-created':
          if (event.eventName == 'Created_wallet_djamo_choose') {
            _processWalletPhoneChooseCreated(data, history);
          }
          break;

        case 'wallet-paiement-created':
          if (event.eventName == 'Created_wallet_paiement') {
            _processWalletPaiementCreated(data, history);
          }
          break;

        case 'wallet-transfers-created':
          if (event.eventName == 'Created_wallet_transfers') {
            _processWalletTransfersCreated(data, history);
          }
          break;

        case 'wallet-inter-created':
          if (event.eventName == 'Created_wallet_inter') {
            _processWalletInterCreated(data, history);
          }
          break;

        case 'wallet-card-created':
          if (event.eventName == 'Created_wallet_card') {
            _processWalletCardCreated(data, history);
          }
          break;

        case 'wallet-xbet-created':
          if (event.eventName == 'Created_wallet_xbet') {
            _processWalletXbetCreated(data, history);
          }
          break;

        case 'wallet-versement-created':
          if (event.eventName == 'Created_wallet_versement') {
            _processWalletVersementCreated(data, history);
          }
          break;

        case 'wallet-tresort-created':
          if (event.eventName == 'Created_wallet_tresort') {
            _processWalletTresortCreated(data, history);
          }
          break;

        case 'wallet-drawal-created':
          if (event.eventName == 'Created_wallet_drawal') {
            _processWalletTresortCreated(data, history);
          }
          break;
        case 'wallet-push-created':
          if (event.eventName == 'Created_wallet_push') {
            _processWalletPushCreated(data, history);
          }
          break;

        case 'wallet-djamo-created':
          if (event.eventName == 'Created_wallet_djamo') {
            _processWalletDjamoCreated(data, history);
          }
          break;

        // Autres canaux
        case 'card-bank-created':
          if (event.eventName == 'Created_card_bank') {
            _processCardBankCreated(data, history);
          }
          break;

        case 'phone-credit-created':
          if (event.eventName == 'Created_phone_credit') {
            _processPhoneCreditCreated(data, history);
          }
          break;

        default:
          debugPrint(
            '🔔 Canal non traité: ${event.channelName} - ${event.eventName}',
          );
          // Pour les canaux non explicitement traités, mettre à jour le solde si possible
          _updateBalanceFromEvent(data, history);
          break;
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Erreur traitement événement: $e');
      debugPrint('📝 Stack trace: $stackTrace');
    }
  }

  void _processWalletPhoneChooseCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(WalletPhoneChooseModel.fromJson(data));
  }

  void _processUserSingle(Map<String, dynamic> data, CombineProvider history) {
    history.notifications.clear();
    if (data['notifications'] != null &&
        data['notifications']['data'] != null) {
      for (final element in data['notifications']['data']) {
        history.addNotifiation(
          NotificationModel(
            id: element['id'] ?? '',
            data: element['data'] ?? {},
            readAt: element['read_at'] ?? '',
            createdAt: element['created_at'] ?? '',
          ),
        );
      }
      debugPrint(
        '🔔 Notifications mises à jour: ${data['notifications']['data'].length}',
      );
    }
  }

  void _updateBalanceFromEvent(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    try {
      if (data['amount_wallet'] != null) {
        final currentSolde = int.tryParse(history.solde.toString()) ?? 0;
        final amount = int.tryParse(data['amount_wallet'].toString()) ?? 0;
        // final newSolde = currentSolde - amount;

        // if (newSolde >= 0) {
        //   history.changeSolde(newSolde);
        // } else {}
      }
    } catch (e) {
      debugPrint('❌ Erreur calcul solde: $e');
    }
  }

  void _processUpdatedCard(Map<String, dynamic> data, CombineProvider history) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processUpdatedTransfers(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      TransfertModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['inter_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        userSenderTransfert: data['name_user_send'] ?? '',
        userPhoneSenderTransfert: data['phone_user_send'] ?? '',
        countrySenderTransfert: data['country_send'] ?? '',
        amountReceiver: data['amount_received'] ?? '0',
        amountDrawal: data['amount_solde_drawal'] ?? '0',
        userReceiverTransfert: data['name_user_desti'] ?? '',
        userPhoneReceiverTransfert: data['phone_user_desti'] ?? '',
        walletReceiverTransfert: data['num_wallet'] ?? '',
        countryReceiverTransfert: data['country_desti'] ?? '',
        reference: data['Reference'] ?? '',
        numberCompte: data['number_compte'] ?? '',
        phone: data['phone'] ?? '',
        devise: data['devise'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
        // Envoi
        walletReceiverEnvoi: data['num_wallet'] ?? '',
        userSenderEnvoi: data['name_user_send'] ?? '',
        userPhoneSenderEnvoi: data['phone_user_send'] ?? '',
        userReceiverEnvoi: data['name_user_desti'] ?? '',
        userPhoneReceiverEnvoi: data['phone_user_desti'] ?? '',
        numberPhoneEnvoi: data['number_phone'] ?? '',
        // Facture
        nameFacture: data['name'] ?? '',
        numberDecoderFacture: data['number_decoder'] ?? '',
        idInvoiceFacture: data['id_invoice'] ?? '',
        offerFacture: data['offer'] ?? '',
        numberContractFacture: data['number_contract'] ?? '',
        numberPhoneFacture: data['number_phone'] ?? '',
        // Versement
        clientFullnameVersement: data['client'] != null
            ? '${data['client']['firstname']} ${data['client']['lastname']}'
            : '',
        clientPhoneVersement: data['client'] != null
            ? data['client']['phone']
            : '',
        numberCompteVersement: data['number_compte'] ?? '',
        // Rechargement
        nameRechargement: data['name'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        // Credit
        phoneCredit: data['phone'] ?? '',
      ),
    );
  }

  void _processUpdatedPhone(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      CreditModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['phone_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        phoneCredit: data['phone'] ?? '',
        devise: data['devise'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processUpdatedBank(Map<String, dynamic> data, CombineProvider history) {
    history.addInverseHistoryItem(
      VirementModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['phone_cost_percent'] ?? '0.0',
        clientPhoneVersement: data['client']['phone'] ?? '',
        amount: data['amount'] ?? '0',
        clientFullnameVersement: data['client']['firstname'] != null
            ? '${data['client']['firstname']} ${data['client']['lastname']}'
            : '',
        reference: data['Reference'] ?? '',
        numberCompteVersement: data['number_compte'] ?? '',
        phoneCredit: data['phone'] ?? '',
        devise: data['devise'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processUpdatedPaiement(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      FactureModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameFacture: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['payment_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        numberDecoderFacture: data['number_decoder'] ?? '',
        idInvoiceFacture: data['id_invoice'] ?? '',
        offerFacture: data['offer'] ?? '',
        numberContractFacture: data['number_contract'] ?? '',
        numberPhoneFacture: data['number_phone'] ?? '',
        paiementChoixPhone: data['paiementChoix_phone'] ?? '',
        factureChoixType: data['factureChoix_type'] ?? '',
        devise: data['devise'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processUpdatedInter(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      TransfertModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['inter_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        userSenderTransfert: data['name_user_send'] ?? '',
        userPhoneSenderTransfert: data['phone_user_send'] ?? '',
        countrySenderTransfert: data['country_send'] ?? '',
        amountReceiver: data['amount_received'] ?? '0',
        amountDrawal: data['amount_solde_drawal'] ?? '0',
        userReceiverTransfert: data['name_user_desti'] ?? '',
        userPhoneReceiverTransfert: data['phone_user_desti'] ?? '',
        walletReceiverTransfert: data['num_wallet'] ?? '',
        countryReceiverTransfert: data['country_desti'] ?? '',
        reference: data['Reference'] ?? '',
        numberCompte: data['number_compte'] ?? '',
        phone: data['phone'] ?? '',
        devise: data['devise'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
        // Envoi
        walletReceiverEnvoi: data['num_wallet'] ?? '',
        userSenderEnvoi: data['name_user_send'] ?? '',
        userPhoneSenderEnvoi: data['phone_user_send'] ?? '',
        userReceiverEnvoi: data['name_user_desti'] ?? '',
        userPhoneReceiverEnvoi: data['phone_user_desti'] ?? '',
        numberPhoneEnvoi: data['number_phone'] ?? '',
        // Facture
        nameFacture: data['name'] ?? '',
        numberDecoderFacture: data['number_decoder'] ?? '',
        idInvoiceFacture: data['id_invoice'] ?? '',
        offerFacture: data['offer'] ?? '',
        numberContractFacture: data['number_contract'] ?? '',
        numberPhoneFacture: data['number_phone'] ?? '',
        // Versement
        clientFullnameVersement: data['client'] != null
            ? '${data['client']['firstname']} ${data['client']['lastname']}'
            : '',
        clientPhoneVersement: data['client'] != null
            ? data['client']['phone']
            : '',
        numberCompteVersement: data['number_compte'] ?? '',
        // Rechargement
        nameRechargement: data['name'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        // Credit
        phoneCredit: data['phone'] ?? '',
      ),
    );
  }

  void _processPhoneCreditCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processCardBankCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      CommandModel(
        id: data['id'],
        providerCommand: data['provider'] ?? '',
        description: 'Demande de commande de carte',
        type: data['type'] ?? '',
        percent: data['percent_order_card'] ?? '0.0',
        amount: data['amount'] ?? '0',
        devise: data['devise'] ?? '',
        cardIdCommand: data['number_card'] ?? '',
        phoneCommand: data['phone'] ?? '',
        emailCommand: data['email'] ?? '',
        adressCommand: data['address'] ?? '',
        reference: data['ref_card'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletDjamoCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletPushCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletTresortCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletVersementCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletXbetCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletCardCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletInterCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      TransfertModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['inter_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        userSenderTransfert: data['name_user_send'] ?? '',
        userPhoneSenderTransfert: data['phone_user_send'] ?? '',
        countrySenderTransfert: data['country_send'] ?? '',
        amountReceiver: data['amount_received'] ?? '0',
        amountDrawal: data['amount_solde_drawal'] ?? '0',
        userReceiverTransfert: data['name_user_desti'] ?? '',
        userPhoneReceiverTransfert: data['phone_user_desti'] ?? '',
        walletReceiverTransfert: data['num_wallet'] ?? '',
        countryReceiverTransfert: data['country_desti'] ?? '',
        reference: data['Reference'] ?? '',
        numberCompte: data['number_compte'] ?? '',
        phone: data['phone'] ?? '',
        devise: data['devise'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
        // Envoi
        walletReceiverEnvoi: data['num_wallet'] ?? '',
        userSenderEnvoi: data['name_user_send'] ?? '',
        userPhoneSenderEnvoi: data['phone_user_send'] ?? '',
        userReceiverEnvoi: data['name_user_desti'] ?? '',
        userPhoneReceiverEnvoi: data['phone_user_desti'] ?? '',
        numberPhoneEnvoi: data['number_phone'] ?? '',
        // Facture
        nameFacture: data['name'] ?? '',
        numberDecoderFacture: data['number_decoder'] ?? '',
        idInvoiceFacture: data['id_invoice'] ?? '',
        offerFacture: data['offer'] ?? '',
        numberContractFacture: data['number_contract'] ?? '',
        numberPhoneFacture: data['number_phone'] ?? '',
        // Versement
        clientFullnameVersement: data['client'] != null
            ? '${data['client']['firstname']} ${data['client']['lastname']}'
            : '',
        clientPhoneVersement: data['client'] != null
            ? data['client']['phone']
            : '',
        numberCompteVersement: data['number_compte'] ?? '',
        // Rechargement
        nameRechargement: data['name'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        // Credit
        phoneCredit: data['phone'] ?? '',
      ),
    );
  }

  void _processWalletTransfersCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      EnvoiModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        name: data['name'] ?? '',
        type: data['type'] ?? '',
        walletReceiverEnvoi: data['num_wallet'] ?? '',
        description: data['description'] ?? '',
        percent: data['payment_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        userSenderEnvoi: data['name_user_send'] ?? '',
        userPhoneSenderEnvoi: data['phone_user_send'] ?? '',
        amountReceiver: data['amount_received'] ?? '0',
        amountDrawal: data['amount_solde_drawal'] ?? '0',
        userReceiverEnvoi: data['name_user_desti'] ?? '',
        userPhoneReceiverEnvoi: data['phone_user_desti'] ?? '',
        reference: data['Reference'] ?? '',
        numberDecoder: data['number_decoder'] ?? '',
        idInvoice: data['id_invoice'] ?? '',
        offer: data['offer'] ?? '',
        numberContract: data['number_contract'] ?? '',
        numberPhoneEnvoi: data['number_phone'] ?? '',
        paiementChoixPhone: data['paiementChoix_phone'] ?? '',
        factureChoixType: data['factureChoix_type'] ?? '',
        devise: data['devise'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletPaiementCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }

  void _processWalletInterChooseCreated(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    history.addInverseHistoryItem(
      RechargeModel(
        id: data['id'] ?? 0,
        provider: data['provider'] ?? '',
        nameRechargement: data['name'] ?? '',
        type: data['type'] ?? '',
        description: data['description'] ?? '',
        percent: data['deposit_cost_percent'] ?? '0.0',
        amount: data['amount'] ?? '0',
        reference: data['Reference'] ?? '',
        devise: data['devise'] ?? '',
        numCarteRechargement: data['num_carte'] ?? '',
        status: data['status'] ?? '',
        dateCreated: data['date_created'] ?? '',
        dateTreatment: data['date_treatment'] ?? '',
        solde: data['solde_account'] ?? '',
      ),
    );
  }
}
