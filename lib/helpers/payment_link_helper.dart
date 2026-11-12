import 'package:url_launcher/url_launcher.dart';

Uri? normalizePaymentLink(String? link) {
  final value = link?.trim();
  if (value == null || value.isEmpty) return null;

  final uri = Uri.tryParse(value);
  if (uri == null) return null;
  if (uri.hasScheme) return uri;

  return Uri.tryParse('https://$value');
}

Future<bool> openPaymentLink(String? link) async {
  final uri = normalizePaymentLink(link);
  if (uri == null) return false;

  // On ne conditionne pas à canLaunchUrl (faux négatif possible sur Android 11+).
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return true;
  } catch (_) {}
  try {
    return await launchUrl(uri, mode: LaunchMode.platformDefault);
  } catch (_) {
    return false;
  }
}
