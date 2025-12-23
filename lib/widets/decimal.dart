import 'package:flutter/services.dart';

class Decimal {
  var keyboardType = const TextInputType.numberWithOptions(decimal: true);
  var inputFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
  ];
}