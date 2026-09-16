class PixelMobileZoneModel {
  final int id;
  final String type;
  final String description;
  final String provider;
  final String reference;

  // Montants
  final String amount;
  final String amountReceived;
  final String senderFee;
  final String recipientFee;
  final String totalFee;
  final String currency;
  final String senderCurrency;
  final String recipientCurrency;

  // Expéditeur
  final String senderPhone;
  final String senderCountry;
  final String senderOperator;
  final String senderServiceName;

  // Destinataire
  final String recipientPhone;
  final String recipientCountry;
  final String recipientOperator;
  final String recipientServiceName;

  // Statuts
  final String status;
  final String senderStatus;
  final String recipientStatus;

  // IDs Pixel Innov
  final String senderTransactionId;
  final String recipientTransactionId;

  // Soldes Pixel
  final String? pixelWalletBefore;
  final String? pixelWalletAfter;

  // Commissions
  final String? commissions;
  final String? commissionCompanie;

  // Remboursement
  final String? refundStatus;
  final String? refundTransactionId;
  final String? refundedAt;

  // Dates
  final String dateCreated;
  final String dateTreatment;

  // Alias pour compatibilité avec les vues génériques
  String get devise => currency;

  PixelMobileZoneModel({
    required this.id,
    required this.type,
    required this.description,
    required this.provider,
    required this.reference,
    required this.amount,
    required this.amountReceived,
    required this.senderFee,
    required this.recipientFee,
    required this.totalFee,
    required this.currency,
    this.senderCurrency = 'XOF',
    this.recipientCurrency = 'XOF',
    required this.senderPhone,
    required this.senderCountry,
    required this.senderOperator,
    required this.senderServiceName,
    required this.recipientPhone,
    required this.recipientCountry,
    required this.recipientOperator,
    required this.recipientServiceName,
    required this.status,
    required this.senderStatus,
    required this.recipientStatus,
    required this.senderTransactionId,
    required this.recipientTransactionId,
    this.pixelWalletBefore,
    this.pixelWalletAfter,
    this.commissions,
    this.commissionCompanie,
    this.refundStatus,
    this.refundTransactionId,
    this.refundedAt,
    required this.dateCreated,
    required this.dateTreatment,
  });

  factory PixelMobileZoneModel.fromJson(Map<String, dynamic> json) {
    return PixelMobileZoneModel(
      id:                     json['id'] ?? 0,
      type:                   json['type'] ?? 'Envoi Mobile Zone',
      description:            json['description'] ?? '',
      provider:               json['provider'] ?? 'Pixel Innov',
      reference:              json['reference'] ?? '',
      amount:                 json['amount']?.toString() ?? '0',
      amountReceived:         json['amount_received']?.toString() ?? '0',
      senderFee:              json['sender_fee']?.toString() ?? '0',
      recipientFee:           json['recipient_fee']?.toString() ?? '0',
      totalFee:               json['total_fee']?.toString() ?? '0',
      currency:               json['currency'] ?? 'XOF',
      senderCurrency:         json['sender_currency'] ?? json['currency'] ?? 'XOF',
      recipientCurrency:      json['recipient_currency'] ?? json['currency'] ?? 'XOF',
      senderPhone:            json['sender_phone'] ?? '',
      senderCountry:          json['sender_country'] ?? '',
      senderOperator:         json['sender_operator'] ?? '',
      senderServiceName:      json['sender_service_name'] ?? '',
      recipientPhone:         json['recipient_phone'] ?? '',
      recipientCountry:       json['recipient_country'] ?? '',
      recipientOperator:      json['recipient_operator'] ?? '',
      recipientServiceName:   json['recipient_service_name'] ?? '',
      status:                 json['status'] ?? 'PENDING',
      senderStatus:           json['sender_status'] ?? 'PENDING',
      recipientStatus:        json['recipient_status'] ?? 'PENDING',
      senderTransactionId:    json['sender_transaction_id'] ?? '',
      recipientTransactionId: json['recipient_transaction_id'] ?? '',
      pixelWalletBefore:      json['pixel_wallet_before'],
      pixelWalletAfter:       json['pixel_wallet_after'],
      commissions:            json['commissions']?.toString(),
      commissionCompanie:     json['commission_companie']?.toString(),
      refundStatus:           json['refund_status'],
      refundTransactionId:    json['refund_transaction_id'],
      refundedAt:             json['refunded_at'],
      dateCreated:            json['date_created'] ?? '',
      dateTreatment:          json['date_treatment'] ?? '',
    );
  }
}
