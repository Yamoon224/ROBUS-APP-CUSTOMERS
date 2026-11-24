import 'package:flutter/material.dart';

enum PixelConfirmType { ussdOtp, ussdDebit, smsPush, qrCode, app, smsLink }

class PixelConfirmInfo {
  final PixelConfirmType type;
  final String? ussdCode;
  final String instruction;
  final String shortLabel;

  const PixelConfirmInfo({
    required this.type,
    required this.instruction,
    required this.shortLabel,
    this.ussdCode,
  });

  /// true = l'utilisateur doit saisir un code OTP dans l'app (om_otp requis)
  bool get requiresAppOtp => type == PixelConfirmType.ussdOtp;
}

class PixelConfirmHelper {
  // Clé : "provider_iso2" (tout en minuscules)
  static const Map<String, PixelConfirmInfo> _table = {
    // ── Côte d'Ivoire ────────────────────────────────────────────────────────
    'orange_ci': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144*82#',
      shortLabel: 'Code OTP Orange CI',
      instruction:
          'Composez #144*82# sur votre téléphone Orange pour générer votre code OTP, puis validez la transaction.',
    ),
    'mtn_ci': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*133#',
      shortLabel: 'USSD MTN CI',
      instruction:
          'Après réception du SMS de débit MTN, composez *133# pour confirmer le paiement.',
    ),
    'moov_ci': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Moov CI',
      instruction:
          'Vous recevrez un SMS push Moov Money. Saisissez votre code secret pour valider.',
    ),
    'wave_ci': PixelConfirmInfo(
      type: PixelConfirmType.app,
      shortLabel: 'App Wave CI',
      instruction:
          'Ouvrez l\'application Wave et confirmez le paiement en attente.',
    ),

    // ── Sénégal ──────────────────────────────────────────────────────────────
    'orange_sn': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144#391#',
      shortLabel: 'Code OTP Orange SN',
      instruction:
          'Composez #144#391# sur votre téléphone Orange Sénégal pour générer votre code OTP.',
    ),
    'expresso_sn': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*444*3*3#',
      shortLabel: 'USSD Expresso SN',
      instruction:
          'Après réception du SMS de débit, composez *444*3*3# pour confirmer.',
    ),
    'free_sn': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Free SN',
      instruction:
          'Vous recevrez un SMS push. Saisissez votre code secret Free Money pour valider.',
    ),
    'wave_sn': PixelConfirmInfo(
      type: PixelConfirmType.app,
      shortLabel: 'App Wave SN',
      instruction:
          'Ouvrez l\'application Wave et confirmez le paiement en attente.',
    ),

    // ── Mali ─────────────────────────────────────────────────────────────────
    'orange_ml': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144#77#',
      shortLabel: 'Code OTP Orange ML',
      instruction:
          'Composez #144#77# sur votre téléphone Orange Mali pour générer votre code OTP.',
    ),
    'moov_ml': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Moov ML',
      instruction:
          'Vous recevrez un SMS push Moov Money. Saisissez votre code secret pour valider.',
    ),

    // ── Togo ─────────────────────────────────────────────────────────────────
    'tmoney_tg': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push T-Money TG',
      instruction:
          'Vous recevrez un SMS push T-Money. Saisissez votre code secret pour valider.',
    ),
    'flooz_tg': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Flooz TG',
      instruction:
          'Vous recevrez un SMS push Flooz. Saisissez votre code secret pour valider.',
    ),

    // ── Bénin ────────────────────────────────────────────────────────────────
    'moov_bj': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*855*7*8#',
      shortLabel: 'USSD Moov BJ',
      instruction:
          'Composez *855*7*8# après réception du SMS pour confirmer le paiement Moov Money.',
    ),
    'mtn_bj': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push MTN BJ',
      instruction:
          'Vous recevrez un SMS push MTN MoMo. Saisissez votre code secret pour valider.',
    ),

    // ── Burkina Faso ─────────────────────────────────────────────────────────
    'orange_bf': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '*144*4*6*Montant*PIN#',
      shortLabel: 'Code OTP Orange BF',
      instruction:
          'Composez *144*4*6*[Montant]*[PIN]# sur votre téléphone Orange Burkina pour valider.',
    ),
    'moov_bf': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*555*6#',
      shortLabel: 'USSD Moov BF',
      instruction:
          'Composez *555*6# après réception du SMS pour confirmer le paiement Moov BF.',
    ),

    // ── Cameroun ─────────────────────────────────────────────────────────────
    'orange_cm': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '#150*50#',
      shortLabel: 'USSD Orange CM',
      instruction:
          'Composez #150*50# après réception du SMS pour confirmer le paiement Orange CM.',
    ),
    'express union_cm': PixelConfirmInfo(
      type: PixelConfirmType.app,
      shortLabel: 'App Express Union',
      instruction:
          'Confirmez la transaction depuis l\'application Express Union CM.',
    ),
    'mtn_cm': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*126#',
      shortLabel: 'USSD MTN CM',
      instruction:
          'Composez *126# après réception du SMS pour confirmer le paiement MTN CM.',
    ),
    'mtnmoney_cm': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*126#',
      shortLabel: 'USSD MTN CM',
      instruction:
          'Composez *126# après réception du SMS pour confirmer le paiement MTN CM.',
    ),

    // ── RD Congo ─────────────────────────────────────────────────────────────
    'orange_cd': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Orange CD',
      instruction:
          'Vous recevrez un SMS push Orange Money Congo. Saisissez votre code secret.',
    ),
    'orange_cg': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Orange Congo',
      instruction:
          'Vous recevrez un SMS push Orange Money Congo. Saisissez votre code secret.',
    ),
    'm pesa_cd': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push M-Pesa CD',
      instruction:
          'Vous recevrez un SMS push M-Pesa. Saisissez votre code secret pour valider.',
    ),
    'mpesa_cd': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push M-Pesa CD',
      instruction:
          'Vous recevrez un SMS push M-Pesa. Saisissez votre code secret pour valider.',
    ),
    'mpesa_cg': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push M-Pesa Congo',
      instruction:
          'Vous recevrez un SMS push M-Pesa. Saisissez votre code secret pour valider.',
    ),
    'airtel_cd': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Airtel CD',
      instruction:
          'Vous recevrez un SMS push Airtel Money. Saisissez votre code secret.',
    ),
    'airtel_cg': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push Airtel Congo',
      instruction:
          'Vous recevrez un SMS push Airtel Money. Saisissez votre code secret.',
    ),

    // ── Gambie ───────────────────────────────────────────────────────────────
    'afrimoney_gm': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*777#',
      shortLabel: 'USSD AfriMoney GM',
      instruction:
          'Composez *777# sur votre ligne Africell/AfriMoney Gambie après réception de la demande, puis confirmez avec votre code secret.',
    ),
    'qmoney_gm': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*323#',
      shortLabel: 'USSD QMoney GM',
      instruction:
          'Composez *323# sur votre ligne QCell/QMoney Gambie après réception de la demande, puis confirmez avec votre code secret.',
    ),
    'q_money_gm': PixelConfirmInfo(
      type: PixelConfirmType.ussdDebit,
      ussdCode: '*323#',
      shortLabel: 'USSD QMoney GM',
      instruction:
          'Composez *323# sur votre ligne QCell/QMoney Gambie après réception de la demande, puis confirmez avec votre code secret.',
    ),

    // ── Guinée ───────────────────────────────────────────────────────────────
    'orange_gn': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144#',
      shortLabel: 'Code OTP Orange GN',
      instruction:
          'Composez #144# → choisissez l\'option 4 puis l\'option 2 pour générer votre code OTP Orange Guinée.',
    ),
    'mtn_gn': PixelConfirmInfo(
      type: PixelConfirmType.smsPush,
      shortLabel: 'SMS push MTN GN',
      instruction:
          'Vous recevrez un SMS push MTN MoMo Guinée. Saisissez votre code secret.',
    ),
  };

  // Cash Out Orange : OTP requis par Orange Money même pour recevoir (sécurité réseau Orange).
  // L'instruction est différente du Cash In : le client confirme la réception, pas le débit.
  static const Map<String, PixelConfirmInfo> _cashOutOverrides = {
    'orange_ci': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144*82#',
      shortLabel: 'Code OTP Orange CI',
      instruction:
          'Composez #144*82# sur votre téléphone Orange pour générer le code OTP et confirmer la réception des fonds.',
    ),
    'orange_sn': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144#391#',
      shortLabel: 'Code OTP Orange SN',
      instruction:
          'Composez #144#391# sur votre téléphone Orange Sénégal pour générer le code OTP et confirmer la réception.',
    ),
    'orange_ml': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144#77#',
      shortLabel: 'Code OTP Orange ML',
      instruction:
          'Composez #144#77# sur votre téléphone Orange Mali pour générer le code OTP et confirmer la réception.',
    ),
    'orange_bf': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '*144*4*6*Montant*PIN#',
      shortLabel: 'Code OTP Orange BF',
      instruction:
          'Composez *144*4*6*[Montant]*[PIN]# sur votre téléphone Orange Burkina pour confirmer la réception.',
    ),
    'orange_gn': PixelConfirmInfo(
      type: PixelConfirmType.ussdOtp,
      ussdCode: '#144#',
      shortLabel: 'Code OTP Orange GN',
      instruction:
          'Composez #144# → option 4 → option 2 sur votre téléphone Orange Guinée pour confirmer la réception.',
    ),
  };

  /// Retourne les infos de confirmation pour un service Pixel Innov.
  /// [provider] : valeur retournée par l'API (ex: "Orange Money", "MTN MoMo", "Wave")
  /// [countryIso2] : code pays (ex: "CI", "SN", "BF")
  /// [operationType] : "Cash In" ou "Cash Out"
  /// Le code OTP Orange n'est plus utilisé : aucune consigne ni champ OTP n'est affiché.
  static PixelConfirmInfo? getInfo(
    String? provider,
    String? countryIso2, {
    String? operationType,
  }) {
    // Les services ussdOtp (ex. Orange CI) doivent rester visibles : bandeau USSD + champ om_otp requis par Pixel.
    return _getInfoRaw(provider, countryIso2, operationType: operationType);
  }

  static PixelConfirmInfo? _getInfoRaw(
    String? provider,
    String? countryIso2, {
    String? operationType,
  }) {
    if (provider == null || countryIso2 == null) return null;
    final iso2 = countryIso2.toLowerCase().trim();

    // Génère plusieurs variantes de clés à tester
    final normalized = provider.toLowerCase().trim();
    final noHyphen = normalized.replaceAll('-', ''); // "t-money" → "tmoney"
    final compact = normalized.replaceAll(RegExp(r'[^a-z0-9]'), '');
    final firstWord = normalized.split(RegExp(r'\s+')).first;
    final firstWordNoHyphen = firstWord.replaceAll('-', '');
    final keys = <String>{
      '${normalized}_$iso2', // "orange money_ci"
      '${firstWord}_$iso2', // "orange_ci"
      '${noHyphen}_$iso2', // "tmoney_tg"
      '${compact}_$iso2', // "m-pesa_cd" -> "mpesa_cd"
      '${firstWordNoHyphen}_$iso2', // "mpesa_cd"
      '${normalized.replaceAll(' ', '_')}_$iso2', // "orange_money_ci"
    };

    for (final key in keys) {
      if (operationType == 'Cash Out' && _cashOutOverrides.containsKey(key)) {
        return _cashOutOverrides[key];
      }
      if (_table.containsKey(key)) return _table[key];
    }
    return null;
  }

  /// Widget bandeau affiché dans le formulaire AVANT soumission.
  static Widget buildFormBanner(
    String? provider,
    String? countryIso2,
    BuildContext context, {
    String? operationType,
  }) {
    final info = getInfo(provider, countryIso2, operationType: operationType);
    if (info == null) return const SizedBox.shrink();

    final color = _bannerColor(info.type);
    final icon = _bannerIcon(info.type);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                info.shortLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          if (info.ussdCode != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                info.ussdCode!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 1.2,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            info.instruction,
            style: TextStyle(
              fontSize: 12,
              color: color.withValues(alpha: 0.85),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// Widget affiché dans le dialog de résultat APRÈS soumission.
  /// Si [smsLink] est fourni et non vide, l'instruction est remplacée par
  /// "Appuyez sur le lien ci-dessus" quel que soit le provider.
  static Widget buildResultBanner(
    String? provider,
    String? countryIso2,
    BuildContext context, {
    String? operationType,
    String? smsLink,
  }) {
    final PixelConfirmInfo? info;
    if (smsLink != null && smsLink.isNotEmpty) {
      info = const PixelConfirmInfo(
        type: PixelConfirmType.smsLink,
        shortLabel: 'Lien de paiement',
        instruction:
            'Appuyez sur le lien ci-dessus pour ouvrir l\'application de paiement et confirmer.',
      );
    } else {
      info = getInfo(provider, countryIso2, operationType: operationType);
    }
    if (info == null) return const SizedBox.shrink();

    final color = _bannerColor(info.type);
    final icon = _bannerIcon(info.type);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Action requise — ${info.shortLabel}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (info.ussdCode != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    info.ussdCode!,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: color,
                      letterSpacing: 1.0,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Text(
            info.instruction,
            style: TextStyle(
              fontSize: 12,
              color: color.withValues(alpha: 0.85),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  static Color _bannerColor(PixelConfirmType type) {
    switch (type) {
      case PixelConfirmType.ussdOtp:
        return Colors.deepOrange;
      case PixelConfirmType.ussdDebit:
        return Colors.blue.shade700;
      case PixelConfirmType.smsPush:
        return Colors.teal;
      case PixelConfirmType.qrCode:
        return Colors.purple;
      case PixelConfirmType.app:
        return Colors.indigo;
      case PixelConfirmType.smsLink:
        return Colors.orange.shade700;
    }
  }

  static IconData _bannerIcon(PixelConfirmType type) {
    switch (type) {
      case PixelConfirmType.ussdOtp:
        return Icons.dialpad;
      case PixelConfirmType.ussdDebit:
        return Icons.dialpad;
      case PixelConfirmType.smsPush:
        return Icons.sms;
      case PixelConfirmType.qrCode:
        return Icons.qr_code_2;
      case PixelConfirmType.app:
        return Icons.phone_android;
      case PixelConfirmType.smsLink:
        return Icons.link;
    }
  }
}
