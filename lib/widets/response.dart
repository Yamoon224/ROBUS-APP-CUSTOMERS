// ignore_for_file: avoid_init_to_null, curly_braces_in_flow_control_structures

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/widets/toast.dart';

class Response {
  response(BuildContext context, dynamic data, {page = null, dialog = true}) {
    EasyLoading.dismiss();
    if (data['success']) {
      Toast().successToast(context, data['message']);
      if (page != null)
        Timer(const Duration(seconds: 3), () => Helper.nextPage(context, page));
    } else
      Toast().errorToast(context, data['message']);
  }
}
