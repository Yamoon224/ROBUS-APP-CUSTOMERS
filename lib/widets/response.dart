// ignore_for_file: avoid_init_to_null, curly_braces_in_flow_control_structures

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/widets/toast.dart';

class Response {
  response(BuildContext context, dynamic data, {page = null, dialog = true}) {
    EasyLoading.dismiss();
    final bool ok = data is Map && data['success'] == true;
    if (ok) {
      Toast().successToast(context, data['message']);
      if (page != null)
        Timer(const Duration(seconds: 3), () => Helper.nextPage(context, page));
    } else {
      // Message du serveur (ou 1re erreur de validation) ; sinon message générique
      String message = 'Une erreur est survenue';
      if (data is Map) {
        final dynamic msg = data['message'];
        final dynamic errors = data['errors'];
        if (msg != null && msg.toString().trim().isNotEmpty) {
          message = msg.toString();
        } else if (errors is Map && errors.isNotEmpty) {
          final dynamic first = errors.values.first;
          message = (first is List && first.isNotEmpty ? first.first : first).toString();
        }
      }
      Toast().errorToast(context, message);
    }
  }
}
