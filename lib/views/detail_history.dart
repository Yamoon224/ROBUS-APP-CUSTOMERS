import 'dart:convert';

import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:robus/constant.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/settings/path.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:robus/models/pixel_mobile_zone_model.dart';

class DetailHistory extends StatefulWidget {
  final dynamic item;

  const DetailHistory({super.key, required this.item});

  @override
  State<DetailHistory> createState() => _DetailHistoryState();
}

class _DetailHistoryState extends State<DetailHistory> {
  String _formatDate(String date) {
    if (date.isNotEmpty) {
      try {
        final converted = DateTime.parse(date);
        return formatDate(converted, [
          dd,
          '/',
          mm,
          '/',
          yyyy,
          ' à ',
          HH,
          ':',
          nn,
        ]);
      } catch (e) {
        return date;
      }
    }
    return '';
  }

  String _translateDisplayType(String? type) {
    switch (type) {
      case 'Cash In':
        return 'Dépôt';
      case 'Cash Out':
        return 'Retrait';
      default:
        return type ?? 'Transaction';
    }
  }

  String _translateMobileZoneStatus(String status) {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
      case 'SUCCESSFUL':
        return 'Réussi';
      case 'FAILED':
        return 'Échoué';
      case 'PENDING':
        return 'En attente';
      case 'PROCESSING':
        return 'En cours';
      case 'REFUNDED':
        return 'Remboursé';
      default:
        return status;
    }
  }

  Color _mobileZoneStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
      case 'SUCCESSFUL':
        return Colors.green;
      case 'FAILED':
        return Colors.red;
      case 'REFUNDED':
        return Colors.orange;
      case 'PROCESSING':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _generateShareMessage() {
    final item = widget.item;
    if (item == null) return 'Transaction indisponible';

    double amountValue = double.tryParse(item.amount?.toString() ?? '') ?? 0;

    double amountReceiverValue =
        double.tryParse(item.amountReceiver?.toString() ?? '') ?? 0;

    final amount = amountValue > 0 ? amountValue : amountReceiverValue;

    final type = item.type ?? 'N/A';
    final devise = item.devise ?? '';
    final reference = item.reference ?? 'N/A';
    final date = item.dateTreatment != null
        ? _formatDate(item.dateTreatment!)
        : 'N/A';
    final status = item.status != null ? translateStatus(item.status!) : 'N/A';

    return '''
    💰 Transaction Robus'
    ━━━━━━━━━━━━━━━━━━
    💳 Montant: $amount $devise
    📱 Référence: $reference
    📅 Date: $date
    ✅ Statut: $status

    ━━━━━━━━━━━━━━━━━━
    Téléchargez Robus pour gérer vos finances facilement!
    ━━━━━━━━━━━━━━━━━━''';
  }

  Future<void> _shareOnWhatsApp() async {
    final message = _generateShareMessage();
    final whatsappUrl = Uri.parse(
      'whatsapp://send?text=${Uri.encodeComponent(message)}',
    );

    try {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (_) {
      final webUrl = Uri.parse(
        'https://wa.me/?text=${Uri.encodeComponent(message)}',
      );
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    }
  }

  final commissionTypes = [
    'Commission sur Moneys',
    'Commission sur Paiements',
    'Commission sur Transactions',
    'Commission sur Crédits',
    'Commission sur International',
    'Commission sur Rechargements',
    'Commission sur Depots',
    'Commission sur Retraits',
    'Commission sur Commande de carte',
    'Commission sur Virements',
    'COMMISSION',
  ];

  String translateStatus(String? status) {
    if (status == null) return 'Inconnu';
    switch (status.toLowerCase()) {
      case 'success':
        return 'Réussi';
      case 'failed':
        return 'Échoué';
      case 'error':
        return 'Échoué';
      case 'abandoned':
        return 'Annulé';
      case 'cancelled':
        return 'Annulé';
      case 'pending':
        return 'En attente';
      case 'PROCESSING':
        return 'En cours';
      case 'processing':
        return 'En cours';
      default:
        return 'Inconnu';
    }
  }

  Widget _buildStatusIcon(CombineProvider provider) {
    final size = MediaQuery.of(context).size.shortestSide * 0.15;

    if (widget.item.type == 'Réequilibrage') {
      final isReceiver =
          widget.item.walletReceiverEnvoi == provider.wallet ||
          widget.item.walletReceiverTransfert == provider.wallet;

      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isReceiver
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
          border: Border.all(
            color: isReceiver ? Colors.green : Colors.red,
            width: 2,
          ),
        ),
        child: Icon(
          isReceiver ? Icons.arrow_downward : Icons.arrow_upward,
          color: isReceiver ? Colors.green : Colors.red,
          size: size * 0.6,
        ),
      );
    }

    if (widget.item.status == 'SUCCESS' || widget.item.status == 'success') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.green.withOpacity(0.1),
          border: Border.all(color: Colors.green, width: 2),
        ),
        child: Icon(Icons.check_circle, color: Colors.green, size: size * 0.6),
      );
    }

    if (widget.item.status == 'ERROR' ||
        widget.item.status == 'FAILED' ||
        widget.item.status == 'cancelled' ||
        widget.item.status == 'failed' ||
        widget.item.status == 'abandoned') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.red.withOpacity(0.1),
          border: Border.all(color: Colors.red, width: 2),
        ),
        child: Icon(Icons.error_outline, color: Colors.red, size: size * 0.6),
      );
    }

    if (widget.item.status == 'PENDING' || widget.item.status == 'pending') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.orange.withOpacity(0.1),
          border: Border.all(color: Colors.orange, width: 2),
        ),
        child: Icon(Icons.schedule, color: Colors.orange, size: size * 0.6),
      );
    }

    if (widget.item.status == 'PROCESSING' ||
        widget.item.status == 'processing') {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.blue.withOpacity(0.1),
          border: Border.all(color: Colors.blue, width: 2),
        ),
        child: Icon(Icons.schedule, color: Colors.blue, size: size * 0.6),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.withOpacity(0.1),
        border: Border.all(color: Colors.grey, width: 2),
      ),
      child: Icon(Icons.info_outline, color: Colors.grey, size: size * 0.6),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    IconData? icon,
    Color? iconColor,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: icon != null
            ? Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color:
                      iconColor?.withOpacity(0.1) ??
                      Colors.grey.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor ?? Colors.grey, size: 18),
              )
            : null,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: CommonVariable.color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildAmountSection(CombineProvider provider) {
    if (widget.item is PixelMobileZoneModel) {
      final tx = widget.item as PixelMobileZoneModel;
      final statusColor = _mobileZoneStatusColor(tx.status);
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text('Montant envoyé', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
            const SizedBox(height: 4),
            Text('${tx.amount} ${tx.senderCurrency}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.red)),
            const SizedBox(height: 8),
            Text('Montant reçu par destinataire : ${tx.amountReceived} ${tx.recipientCurrency}',
                style: TextStyle(fontSize: 14, color: Colors.green.shade700, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(_translateMobileZoneStatus(tx.status), style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ],
        ),
      );
    }

    final bool isReceiver = widget.item.walletReceiverEnvoi != provider.wallet;

    final bool isReceiverDepot =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Depot';
    final bool isReceiverRequilibrage =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Réequilibrage';
    final bool isDrawlCompense =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Compense';
    final bool isReceiverInterDepot =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Transfert international';

    final bool isWithdraw = widget.item.type == 'Retrait';
    final bool isWithdrawAuther = widget.item.choiseType == 'Retrait';

    final Color amountColor = isReceiver ? Colors.green : Colors.red;
    final bool isWithdrawMessage =
        widget.item.type == 'Retrait' &&
        widget.item.walletReceiverEnvoi != null;

    final String prefix =
        (widget.item.status == "ERROR" || widget.item.status == "error")
        ? ''
        : (isReceiverDepot ||
              isReceiverInterDepot ||
              isReceiverRequilibrage ||
              widget.item.provider == "Paystack" ||
              (widget.item.provider == "Push" && widget.item.choiseType == 2) ||
              (widget.item.provider == "Djamo" &&
                  widget.item.choiseType == 2) ||
              (widget.item.provider == "Tresort Money" &&
                  widget.item.choiseType == 2) ||
              (widget.item.provider == "Orange" && isWithdraw) ||
              (widget.item.provider == "Mtn" && isWithdraw) ||
              (widget.item.provider == "Moov" && isWithdraw) ||
              (widget.item.provider == "Push" && isWithdrawAuther) ||
              (widget.item.provider == "Djamo" && isWithdrawAuther) ||
              (widget.item.provider == "Tresort Money" && isWithdrawAuther) ||
              (widget.item.provider == "1Xbet" &&
                  widget.item.type == 'Retrait 1Xbet') ||
              (widget.item.type == "Achat UV"))
                  
        ? '+'
        : '-';

    String amountText;
    String subTitle;
    String title;

    // 🔹 TITRE
    if (isWithdrawMessage) {
      title = 'Montant reçu';
    } else if (isWithdraw || isDrawlCompense) {
      title = 'Montant retiré';
    } else if (isReceiver) {
      title = 'Montant reçu';
    } else if (isReceiverInterDepot || isReceiverRequilibrage) {
      title = 'Montant reçu';
    } else {
      title = 'Montant envoyé';
    }

    // 🔹 MONTANT
    if (widget.item.type == 'Bank Send' &&
        widget.item.provider == "Bank send") {
      amountText = '${widget.item.amountReceiver}';
      subTitle = widget.item.description ?? '';
    } else if (widget.item.provider == 'Compense') {
      amountText = '${widget.item.amountReceiver} ${widget.item.devise ?? ''}';
      subTitle = widget.item.description ?? '';
    } else if (widget.item.type == 'Compense') {
      amountText = '${widget.item.amountReceiver} ${widget.item.devise ?? ''}';
      subTitle = widget.item.description ?? '';
    } else if (isReceiver &&
        (widget.item.type == 'Transfert' ||
            widget.item.type == 'Depot' ||
            widget.item.type == 'Réequilibrage')) {
      amountText = '${widget.item.amountReceiver} ${widget.item.devise ?? ''}';
      subTitle = widget.item.descbodyription ?? '';
    } else if (isReceiver && (widget.item.type == 'Transfert international')) {
      amountText = '${widget.item.amountReceiver}';
      subTitle = widget.item.description ?? '';
    } else if (widget.item.provider == 'Robus' &&
        (widget.item.type == 'Transfert international')) {
      amountText = '${widget.item.amountReceiver}';
      subTitle = widget.item.description ?? '';
    } else {
      amountText = '${widget.item.amountReceiver} ${widget.item.devise ?? ''}';
      subTitle = widget.item.description ?? _translateDisplayType(widget.item.type);
    }

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              '$prefix $amountText',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: amountColor,
                fontFamily: 'Roboto-Bold',
              ),
            ),
            if (subTitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subTitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: amountColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _translateDisplayType(widget.item.type),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: amountColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTransactionDetails(CombineProvider provider) {
    final details = <Widget>[];

    // ── Envoi Mobile Zone (Pixel Innov) ──────────────────────────────────────
    if (widget.item is PixelMobileZoneModel) {
      final tx = widget.item as PixelMobileZoneModel;

      details.add(_buildSectionHeader('Expéditeur'));
      details.add(_buildInfoCard(title: 'Opérateur', value: tx.senderOperator, icon: Icons.phone_android_rounded, iconColor: Colors.blue));
      details.add(_buildInfoCard(title: 'Numéro', value: tx.senderPhone, icon: Icons.phone_rounded, iconColor: Colors.blue));
      details.add(_buildInfoCard(title: 'Pays', value: tx.senderCountry, icon: Icons.flag_rounded, iconColor: Colors.blue));

      details.add(_buildSectionHeader('Destinataire'));
      details.add(_buildInfoCard(title: 'Opérateur', value: tx.recipientOperator, icon: Icons.phone_android_rounded, iconColor: Colors.green));
      details.add(_buildInfoCard(title: 'Numéro', value: tx.recipientPhone, icon: Icons.phone_rounded, iconColor: Colors.green));
      details.add(_buildInfoCard(title: 'Pays', value: tx.recipientCountry, icon: Icons.flag_rounded, iconColor: Colors.green));

      details.add(_buildSectionHeader('Montants'));
      details.add(_buildInfoCard(title: 'Montant envoyé', value: '${tx.amount} ${tx.senderCurrency}', icon: Icons.upload_rounded, iconColor: Colors.red));
      details.add(_buildInfoCard(title: 'Frais totaux', value: '${tx.totalFee} ${tx.senderCurrency}', icon: Icons.receipt_rounded, iconColor: Colors.orange));
      details.add(_buildInfoCard(title: 'Montant reçu', value: '${tx.amountReceived} ${tx.recipientCurrency}', icon: Icons.download_rounded, iconColor: Colors.green));

      details.add(_buildSectionHeader('Suivi de l\'opération'));
      details.add(_buildInfoCard(title: 'Statut Cash Out (débit)', value: _translateMobileZoneStatus(tx.senderStatus), icon: Icons.swap_horiz_rounded, iconColor: _mobileZoneStatusColor(tx.senderStatus)));
      details.add(_buildInfoCard(title: 'ID Cash Out', value: tx.senderTransactionId.isNotEmpty ? tx.senderTransactionId : 'N/A', icon: Icons.tag_rounded, iconColor: Colors.grey));
      details.add(_buildInfoCard(title: 'Statut Cash In (crédit)', value: _translateMobileZoneStatus(tx.recipientStatus), icon: Icons.swap_horiz_rounded, iconColor: _mobileZoneStatusColor(tx.recipientStatus)));
      if (tx.recipientTransactionId.isNotEmpty) {
        details.add(_buildInfoCard(title: 'ID Cash In', value: tx.recipientTransactionId, icon: Icons.tag_rounded, iconColor: Colors.grey));
      }


      if (tx.refundStatus != null) {
        details.add(_buildSectionHeader('Remboursement'));
        details.add(_buildInfoCard(title: 'Statut remboursement', value: _translateMobileZoneStatus(tx.refundStatus!), icon: Icons.replay_rounded, iconColor: _mobileZoneStatusColor(tx.refundStatus!)));
        if (tx.refundTransactionId != null && tx.refundTransactionId!.isNotEmpty) {
          details.add(_buildInfoCard(title: 'ID Remboursement', value: tx.refundTransactionId!, icon: Icons.tag_rounded, iconColor: Colors.grey));
        }
        if (tx.refundedAt != null && tx.refundedAt!.isNotEmpty) {
          details.add(_buildInfoCard(title: 'Remboursé le', value: _formatDate(tx.refundedAt!), icon: Icons.calendar_today_rounded, iconColor: Colors.grey));
        }
      }

      details.add(_buildSectionHeader('Dates'));
      details.add(_buildInfoCard(title: 'Date de création', value: _formatDate(tx.dateCreated), icon: Icons.calendar_today_rounded, iconColor: Colors.grey));

      return details;
    }

    // ── Autres types ─────────────────────────────────────────────────────────
    final bool isReceiverDepot =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Depot';
    final bool isReceiverDrawal =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Retrait';
    final bool isReceiverDrawalUnder =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Retrait' &&
        widget.item.type_received != null;
    final bool isReceiverCustmerWallet =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type_received == 'Transfert';
    final bool isSendCustmerWallet =
        widget.item.walletReceiverEnvoi != provider.wallet &&
        widget.item.type_received == 'Transfert';
    final bool isReceiverNoCustmerWallet =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type_received != 'Transfert';
    final bool isPaiementUnderWallet =
        widget.item.walletReceiverEnvoi != provider.wallet &&
        widget.item.type_received == 'Paiement';
    final bool isReceiverDrawalCustmerWallet =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type_received == 'Depot';
    final bool isReceiverNoDrawalCustmerWallet =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type_received != 'Depot';

    // Provider type

    int? providerTypeInt;
    if (widget.item.provider_type is String) {
      providerTypeInt = int.tryParse(widget.item.provider_type);
    } else if (widget.item.provider_type is int) {
      providerTypeInt = widget.item.provider_type;
    }

    // Informations de base
    if (widget.item.type != 'COMMISSION') {
      details.add(_buildSectionHeader('Détails de la transaction'));

      if (widget.item.amount != null && widget.item.amount != '') {
        final bool isIncoming =
            widget.item.walletReceiverEnvoi == provider.wallet ||
            widget.item.walletReceiverTransfert == provider.wallet_id;

        final bool isWithdraw = widget.item.type == 'Retrait';
        final bool isWithdrawMessage =
            widget.item.type == 'Retrait' &&
            widget.item.walletReceiverEnvoi != null;

        String title;
        if (isWithdrawMessage) {
          title = 'Montant reçu';
        } else if (isWithdraw) {
          title = 'Montant retiré';
        } else if (isIncoming) {
          title = 'Montant envoyé';
        } else if (widget.item.provider == '1XBET' ||
            widget.item.provider == 'UV Wave') {
          title = _translateDisplayType(widget.item.type);
        } else {
          title = 'Montant envoyé';
        }

        IconData icon;
        Color iconColor;

        if (isIncoming) {
          icon = Icons.download_rounded;
          iconColor = Colors.green;
        } else {
          icon = Icons.upload_rounded;
          iconColor = Colors.red;
        }

        details.add(
          _buildInfoCard(
            title: title,
            value: '${widget.item.amount} ${widget.item.devise ?? ''}',
            icon: icon,
            iconColor: iconColor,
          ),
        );
      }

      // Rééquilibrage reçu : le solde de l'expéditeur n'est pas affiché au bénéficiaire
      final bool isReceiverReequilibrage = widget.item.type == 'Réequilibrage' &&
          (widget.item.walletReceiverEnvoi == provider.wallet ||
              widget.item.walletReceiverTransfert == provider.wallet_id ||
              widget.item.walletReceiverTransfert == provider.wallet);

      if (!isReceiverReequilibrage &&
          (widget.item.type == 'Réequilibrage' ||
          widget.item.type == 'Compense' ||
          (widget.item.type == 'Transfert international' &&
              widget.item.provider == 'Robus'))) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.amount_solde_before_drawal,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.amountDrawal,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if ((widget.item.provider == "CANAL" ||
              widget.item.provider == "CIE" ||
              widget.item.provider == "SODECI") &&
          (widget.item.type != "Transfert international")) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }
      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          isReceiverNoCustmerWallet &&
          isReceiverNoDrawalCustmerWallet &&
          !isReceiverDrawal &&
          widget.item.type != 'Réequilibrage' &&
          widget.item.type != 'Compense') {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          isSendCustmerWallet &&
          widget.item.provider == 'Robus' &&
          widget.item.type != 'Réequilibrage' &&
          widget.item.type != 'Compense') {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          widget.item.provider == 'Robus' &&
          isReceiverNoCustmerWallet &&
          isReceiverNoDrawalCustmerWallet &&
          !isReceiverDrawalUnder &&
          widget.item.type != 'Réequilibrage' &&
          widget.item.type != 'Compense' &&
          (isReceiverDepot || isReceiverDrawal)) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: isReceiverDepot
                ? widget.item.amount_solde_before_drawal
                : widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: isReceiverDepot
                ? widget.item.amountDrawal
                : widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          widget.item.provider == 'Robus' &&
          isReceiverNoCustmerWallet &&
          isReceiverNoDrawalCustmerWallet &&
          isReceiverDrawalUnder &&
          widget.item.type != 'Réequilibrage' &&
          widget.item.type != 'Compense' &&
          (isReceiverDepot || isReceiverDrawal)) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.amount_solde_before_drawal,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.amountDrawal,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          widget.item.provider == 'Robus' &&
          isPaiementUnderWallet) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.provider != 'Robus' &&
          widget.item.type == "Transfert international" &&
          providerTypeInt != null &&
          providerTypeInt >= 1 &&
          providerTypeInt <= 13) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
              widget.item.solde != '' &&
              widget.item.provider != 'Robus' &&
              widget.item.type == 'Credit téléphonique' ||
          widget.item.type == "Rechargement de carte" ||
          widget.item.type == "Bank Send" ||
          widget.item.type == "Push" ||
          widget.item.type == "Djamo" ||
          widget.item.type == "Tresort Money" ||
          widget.item.type == "ACHAT D'UV" ||
          widget.item.type == "Achat UV" ||
          widget.item.type == "Achat UV par Wave" ||
          (widget.item.type == "Transfert international" &&
              widget.item.type_received == null) ||
          widget.item.type == 'Virement') {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }
      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          widget.item.provider != 'Robus' &&
          (widget.item.type == "Retrait" ||
              widget.item.type == "Depot 1Xbet" ||
              widget.item.type == "Retrait 1Xbet")) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.provider != 'Robus' &&
          (widget.item.walletReceiverEnvoi == null ||
              widget.item.walletReceiverEnvoi!.isEmpty) &&
          widget.item.type == 'Depot') {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          widget.item.provider == 'Robus' &&
          widget.item.type != 'Réequilibrage' &&
          widget.item.type != 'Compense' &&
          widget.item.type != 'Transfert international' &&
          (isReceiverCustmerWallet)) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: isReceiverDepot
                ? widget.item.amount_solde_before_drawal
                : widget.item.balance_before,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: isReceiverDepot
                ? widget.item.amountDrawal
                : widget.item.solde,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      if (widget.item.solde != null &&
          widget.item.solde != '' &&
          widget.item.provider == 'Robus' &&
          widget.item.type != 'Réequilibrage' &&
          widget.item.type != 'Compense' &&
          (isReceiverDrawalCustmerWallet)) {
        details.add(
          _buildInfoCard(
            title: 'Solde avant opération',
            value: widget.item.amount_solde_before_drawal,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
        details.add(
          _buildInfoCard(
            title: 'Solde après opération',
            value: widget.item.amountDrawal,
            icon: Icons.account_balance_wallet,
            iconColor: CommonVariable.color,
          ),
        );
      }

      details.add(
        _buildInfoCard(
          title: 'Frais',
          value: widget.item.costs.isNotEmpty ? widget.item.costs : "",
          icon: Icons.account_balance_wallet,
          iconColor: CommonVariable.color,
        ),
      );
    }

    if (!commissionTypes.contains(widget.item.type)) {
      final specificInfo = _buildSpecificInfo(provider);
      details.add(_buildSectionHeader('Informations supplémentaires'));
      details.addAll(specificInfo);
    }

    return details;
  }

  List<Widget> _buildSpecificInfo(CombineProvider provider) {
    final info = <Widget>[];
    final isReceiver =
        widget.item.walletReceiverEnvoi == provider.wallet ||
        widget.item.walletReceiverTransfert == provider.wallet;

    final bool isReceiverDrawal =
        widget.item.walletReceiverEnvoi == provider.wallet &&
        widget.item.type == 'Retrait';

    // Command
    _addIfNotEmpty(
      info,
      'Type de carte',
      widget.item.providerCommand,
      Icons.credit_card,
    );
    _addIfNotEmpty(
      info,
      'Numéro de carte',
      widget.item.cardIdCommand,
      Icons.numbers,
    );

    _addIfNotEmpty(info, 'Téléphone', widget.item.phoneCommand, Icons.phone);

    if (isReceiver) {
      _addIfNotEmpty(
        info,
        isReceiverDrawal ? 'Agent de retrait' : 'Expéditeur',
        widget.item.userSenderEnvoi ?? widget.item.userSenderTransfert,
        Icons.person_outline,
      );
      _addIfNotEmpty(
        info,
        isReceiverDrawal ? 'Téléphone expéditeur' : 'Téléphone',
        widget.item.userPhoneSenderEnvoi ??
            widget.item.userPhoneSenderTransfert,
        Icons.phone,
      );

      _addIfNotEmpty(
        info,
        'Type de transaction',
        _translateDisplayType(widget.item.type) ?? 'Transfert',
        _getTransactionTypeIcon(widget.item.choiseType),
      );

      if (widget.item.countrySenderTransfert != null &&
          widget.item.countrySenderTransfert != '') {
        info.add(
          _buildInfoCard(
            title: 'Pays expéditeur',
            value: widget.item.countrySenderTransfert,
            icon: Icons.flag,
            iconColor: Colors.blue,
          ),
        );
      }
    } else {
      if (widget.item.type == "Rechargement de carte") {
        _addIfNotEmpty(info, 'Nom & Prénom', widget.item.nameRechargement, Icons.person);
        _addIfNotEmpty(info, 'Numéro de carte / compte', widget.item.numCarteRechargement, Icons.credit_card);
        _addIfNotEmpty(info, 'Montant crédité', widget.item.amountReceiver, Icons.download_rounded, iconColor: Colors.green);
        _addIfNotEmpty(info, 'Frais', widget.item.costs, Icons.receipt_rounded, iconColor: Colors.orange);
        _addIfNotEmpty(info, 'Opérateur', widget.item.provider, Icons.business, iconColor: Colors.blue);
        _addIfNotEmpty(info, 'Solde avant', widget.item.balance_before, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
        _addIfNotEmpty(info, 'Solde après', widget.item.solde, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
      }

      if (widget.item.type == "ACHAT D'UV" ||
          widget.item.type == "Achat UV" ||
          widget.item.type == "Achat UV par Wave" ||
          widget.item.type == "Rechargement d'UV") {
        _addIfNotEmpty(info, 'Produit UV', widget.item.name, Icons.bolt_rounded, iconColor: Colors.amber);
        _addIfNotEmpty(info, 'UV reçus', widget.item.amountReceiver, Icons.download_rounded, iconColor: Colors.green);
        _addIfNotEmpty(info, 'Frais', widget.item.costs, Icons.receipt_rounded, iconColor: Colors.orange);
        _addIfNotEmpty(info, 'Opérateur', widget.item.provider, Icons.business, iconColor: Colors.blue);
        _addIfNotEmpty(info, 'Téléphone destinataire', widget.item.userPhoneReceiverEnvoi, Icons.phone_rounded, iconColor: Colors.teal);
        _addIfNotEmpty(info, 'Destinataire', widget.item.userReceiverEnvoi, Icons.person_rounded, iconColor: Colors.teal);
        _addIfNotEmpty(info, 'Solde avant', widget.item.solde, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
        _addIfNotEmpty(info, 'Solde après', widget.item.balance_before, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
      }

      if (widget.item.type == 'Cash In') {
        _addIfNotEmpty(info, 'Opérateur', widget.item.provider, Icons.business, iconColor: Colors.blue);
        _addIfNotEmpty(info, 'Téléphone bénéficiaire', widget.item.userPhoneReceiverEnvoi, Icons.phone_rounded, iconColor: Colors.teal);
        _addIfNotEmpty(info, 'Montant reçu', widget.item.amountReceiver, Icons.download_rounded, iconColor: Colors.green);
        _addIfNotEmpty(info, 'Frais', widget.item.costs, Icons.receipt_rounded, iconColor: Colors.orange);
        _addIfNotEmpty(info, 'Solde avant', widget.item.solde, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
        _addIfNotEmpty(info, 'Solde après', widget.item.balance_before, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
      }

      if (widget.item.type == 'Cash Out') {
        _addIfNotEmpty(info, 'Opérateur', widget.item.provider, Icons.business, iconColor: Colors.blue);
        _addIfNotEmpty(info, 'Téléphone', widget.item.userPhoneSenderEnvoi, Icons.phone_rounded, iconColor: Colors.teal);
        _addIfNotEmpty(info, 'Montant retiré', widget.item.amountReceiver, Icons.upload_rounded, iconColor: Colors.redAccent);
        _addIfNotEmpty(info, 'Frais', widget.item.costs, Icons.receipt_rounded, iconColor: Colors.orange);
        _addIfNotEmpty(info, 'Solde avant', widget.item.solde, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
        _addIfNotEmpty(info, 'Solde après', widget.item.balance_before, Icons.account_balance_wallet, iconColor: Colors.blueGrey);
      }

      if (widget.item.type == 'Transfert international') {
        _addIfNotEmpty(
          info,
          'Nom & Prénom du bénéficiaire',
          widget.item.name_benef,
          Icons.person,
        );
        _addIfNotEmpty(
          info,
          'Numéro de télephone',
          widget.item.phone ?? widget.item.phoneCredit,
          Icons.phone,
        );

        _addIfNotEmpty(
          info,
          'Nom & Prénom',
          widget.item.nameRechargement,
          Icons.person,
        );

        _addIfNotEmpty(
          info,
          'Numéro de compte',
          widget.item.numCarteRechargement,
          Icons.business,
        );

        _addIfNotEmpty(
          info,
          'Type de pièce',
          widget.item.type_piece,
          Icons.badge,
        );

        _addIfNotEmpty(
          info,
          'Pays d\'envoie',
          widget.item.countrySenderTransfert,
          Icons.send_outlined,
        );

        // Numéro de pièce
        _addIfNotEmpty(
          info,
          'Numéro pièce',
          widget.item.num_piece,
          Icons.confirmation_number,
        );

        _addIfNotEmpty(
          info,
          'Numéro bénéficiaire',
          widget.item.phone_benef,
          Icons.confirmation_number,
        );

        _addIfNotEmpty(
          info,
          'Nom & Prénom du bénéficiaire',
          widget.item.name_benef,
          Icons.person,
        );

        _addIfNotEmpty(
          info,
          'Date de validatée',
          widget.item.validated_date,
          Icons.date_range,
        );

        _addIfNotEmpty(
          info,
          'Numéro du compte',
          widget.item.walletReceiverTransfert,
          Icons.business,
          iconColor: Colors.blue,
        );

        _addIfNotEmpty(
          info,
          'Code banque',
          widget.item.bank_code,
          Icons.business,
          iconColor: Colors.indigo,
        );

        _addIfNotEmpty(
          info,
          'Clé RIB',
          widget.item.num_authers,
          Icons.vpn_key,
          iconColor: Colors.green,
        );

        _addIfNotEmpty(
          info,
          'Code guichet',
          widget.item.guichet_code,
          Icons.confirmation_number,
          iconColor: Colors.orange,
        );
      }

      if (widget.item.type == "Depot 1Xbet" ||
          widget.item.type == "Retrait 1Xbet") {
        _addIfNotEmpty(
          info,
          'Nom & Prénom',
          widget.item.full_name,
          Icons.person,
        );
        _addIfNotEmpty(
          info,
          'Numero de compte',
          widget.item.numberContract,
          Icons.business,
        );
        _addIfNotEmpty(
          info,
          'Code de retrait',
          widget.item.numberDecoder,
          Icons.account_balance_wallet,
        );
      }

      if ((widget.item.provider == "CANAL" ||
              widget.item.provider == "CIE" ||
              widget.item.provider == "1Xbet" ||
              widget.item.provider == "SODECI") &&
          widget.item.type != 'Transfert international') {
        _addIfNotEmpty(
          info,
          'Nom & Prénom',
          widget.item.nameFacture,
          Icons.person,
        );
      }
      if (widget.item.type == 'Push' ||
          widget.item.type == "Djamo" ||
          widget.item.type == 'Tresort Money') {
        _addIfNotEmpty(
          info,
          'Nom & Prénom',
          widget.item.full_name,
          Icons.person,
        );
      }

      if (widget.item.provider == "Paystack") {
        _addIfNotEmpty(
          info,
          'Operateur',
          'Robus',
          Icons.account_balance,
          iconColor: Colors.blue,
        );
      }

      if (widget.item.provider == "Bank send") {
        _addIfNotEmpty(
          info,
          'Nom du bénéficiaire',
          widget.item.userNameBenef,
          Icons.person,
          iconColor: Colors.blue,
        );

        _addIfNotEmpty(
          info,
          'Type de pièce',
          widget.item.type_piece,
          Icons.badge,
        );
        _addIfNotEmpty(
          info,
          'Numéro de la pièce',
          widget.item.userPiece,
          Icons.credit_card,
          iconColor: Colors.indigo,
        );

        _addIfNotEmpty(
          info,
          'Date de validation',
          widget.item.userValidated,
          Icons.date_range, // icône calendrier
          iconColor: Colors.indigo,
        );

        _addIfNotEmpty(
          info,
          'Numéro du compte',
          widget.item.userNumCompte,
          Icons.account_balance_wallet, // compte bancaire
          iconColor: Colors.indigo,
        );

        _addIfNotEmpty(
          info,
          'Numéro SWIFT',
          widget.item.userSwit,
          Icons.vpn_key, // clé pour SWIFT
          iconColor: Colors.green,
        );

        _addIfNotEmpty(
          info,
          'Pays destinataire',
          widget.item.userCountryDesti,
          Icons.public,
          iconColor: Colors.orange,
        );
      }

      if (widget.item.provider == "UBA" ||
          widget.item.provider == "GT BANK" ||
          widget.item.provider == "VERSUS BANK" ||
          widget.item.provider == "NSIA" ||
          widget.item.provider == "ATLANTIQUE BANQUE" ||
          widget.item.provider == "BNI" ||
          widget.item.provider == "SGBCI" ||
          widget.item.provider == "SIB" ||
          widget.item.provider == "BANK OF AFRICA(BOA)" ||
          widget.item.provider == "AFG" ||
          widget.item.provider == "BDA" ||
          widget.item.provider == "BDA" ||
          widget.item.type == "Virement" ||
          widget.item.provider == "BRIDGE BANK" ||
          widget.item.provider == "ORABANK") {
        _addIfNotEmpty(
          info,
          'Numéro du compte',
          widget.item.numberDecoder,
          Icons.business,
          iconColor: Colors.blue,
        );

        _addIfNotEmpty(
          info,
          'Code banque',
          widget.item.idInvoice,
          Icons.business,
          iconColor: Colors.indigo,
        );

        _addIfNotEmpty(
          info,
          'Clé RIB',
          widget.item.offer,
          Icons.vpn_key,
          iconColor: Colors.green,
        );

        _addIfNotEmpty(
          info,
          'Code guichet',
          widget.item.numberContract,
          Icons.confirmation_number,
          iconColor: Colors.orange,
        );
      }

      _addIfNotEmpty(
        info,
        'Destinataire',
        widget.item.userReceiverEnvoi ?? widget.item.userReceiverTransfert,
        Icons.person,
      );
      _addIfNotEmpty(
        info,
        'Téléphone destinataire',
        widget.item.userPhoneReceiverEnvoi ??
            widget.item.userPhoneReceiverTransfert,
        Icons.phone,
      );
      if (widget.item.countryReceiverTransfert != null &&
          widget.item.countryReceiverTransfert != '') {
        info.add(
          _buildInfoCard(
            title: 'Pays destinataire',
            value: widget.item.countryReceiverTransfert,
            icon: Icons.flag,
            iconColor: Colors.blue,
          ),
        );
      }
    }

    // Facture
    _addIfNotEmpty(
      info,
      'Numéro facture',
      widget.item.idInvoiceFacture,
      Icons.receipt,
    );
    _addIfNotEmpty(
      info,
      'Contrat',
      widget.item.numberContractFacture,
      Icons.description,
    );
    _addIfNotEmpty(info, 'Offre', widget.item.offerFacture, Icons.sell);

    return info;
  }

  void _addIfNotEmpty(
    List<Widget> list,
    String title,
    String? value,
    IconData icon, {
    Color? iconColor,
  }) {
    if (value != null && value.isNotEmpty && value != 'null') {
      list.add(
        _buildInfoCard(
          title: title,
          value: value,
          icon: icon,
          iconColor: iconColor,
        ),
      );
    }
  }

  IconData _getTransactionTypeIcon(String? type) {
    final value = (type ?? '').toLowerCase();

    if (value.contains('retrait')) {
      return Icons.account_balance_wallet_outlined;
    } else if (value.contains('transfert')) {
      return Icons.swap_horiz_rounded;
    } else if (value.contains('depot')) {
      return Icons.south_west_rounded;
    } else {
      return Icons.compare_arrows_rounded; // fallback
    }
  }

  Widget _buildMetadataSection() {
    final metadata = <Widget>[];

    if (widget.item.dateTreatment != null && widget.item.dateTreatment != '') {
      metadata.add(
        _buildInfoCard(
          title: 'Date et heure',
          value: _formatDate(widget.item.dateTreatment),
          icon: Icons.calendar_today,
          iconColor: Colors.purple,
        ),
      );
    }

    if (widget.item.reference != null &&
        widget.item.reference != '' &&
        widget.item.type != 'COMMISSION') {
      metadata.add(
        _buildInfoCard(
          title: 'Référence',
          value: widget.item.reference,
          icon: Icons.tag,
          iconColor: Colors.blue,
        ),
      );
    }

    if (widget.item.status != null && widget.item.status != '') {
      Color statusColor;
      IconData statusIcon;

      switch (widget.item.status) {
        case 'SUCCESS':
          statusColor = Colors.green;
          statusIcon = Icons.check_circle;
          break;
        case 'ERROR':
        case 'FAILED':
          statusColor = Colors.red;
          statusIcon = Icons.error;
          break;
        case 'PENDING' || 'PROCESSING':
          statusColor = Colors.orange;
          statusIcon = Icons.schedule;
          break;
        default:
          statusColor = Colors.grey;
          statusIcon = Icons.info;
      }

      metadata.add(
        _buildInfoCard(
          title: 'Statut',
          value: translateStatus(widget.item.status),
          icon: statusIcon,
          iconColor: statusColor,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildSectionHeader('Informations générales'), ...metadata],
    );
  }

  @override
  Widget build(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Détails Transaction',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Bouton de partage
          PopupMenuButton<String>(
            icon: const Icon(Icons.share_rounded),
            onSelected: (value) {
              switch (value) {
                case 'whatsapp':
                  _shareOnWhatsApp();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'whatsapp',
                child: Row(
                  children: [
                    Icon(Icons.message, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Partager sur WhatsApp'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Header avec icône de statut
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                _buildStatusIcon(combineProvider),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    _translateDisplayType(widget.item.type),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                if (!commissionTypes.contains(widget.item.type) &&
                    widget.item.description != null &&
                    widget.item.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      widget.item.description!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),

          // Contenu principal
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _buildAmountSection(combineProvider),
                ..._buildTransactionDetails(combineProvider),
                _buildMetadataSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
