class CommissionModel {
  late int id;
  late String amount;
  late String solde;
  late String type;
  late String? provider;
  late String status;
  late String devise;
  late String dateCreated;
  late String dateTreatment;
  late String reference;
  // Envoi
  late String numberPhoneEnvoi;
  late String walletReceiverEnvoi;
  late String userSenderEnvoi;
  late String userPhoneSenderEnvoi;
  late String userReceiverEnvoi;
  late String userPhoneReceiverEnvoi;
  // Command
  late String cardIdCommand;
  late String phoneCommand;
  late String emailCommand;
  late String adressCommand;
  late String providerCommand;
  // Transfert
  late String userSenderTransfert;
  late String userPhoneSenderTransfert;
  late String countrySenderTransfert;
  late String amountReceiverTransfert;
  late String userReceiverTransfert;
  late String userPhoneReceiverTransfert;
  late String walletReceiverTransfert;
  late String countryReceiverTransfert;
  // Facture
  late String numberContractFacture;
  late String numberDecoderFacture;
  late String idInvoiceFacture;
  late String nameFacture;
  late String offerFacture;
  late String numberPhoneFacture;
  // Versement
  late String numberCompteVersement;
  late String clientFullnameVersement;
  late String clientPhoneVersement;
  // Rechargement
  late String nameRechargement;
  late String numCarteRechargement;
  // Credit
  late String phoneCredit;
  late String choiseType;
  late String balance_before;
  late String amount_solde_before_drawal;
  late String costs;
  late String type_received;

  late String num_piece;
  late String validated_date;
  late String phone_benef;
  late String name_benef;
  late String bank_code;
  late String guichet_code;
  late String num_authers;
  late String type_piece;
  late String provider_type;


  CommissionModel({
    required this.id,
    this.provider_type = '',
    this.provider ='',
    required this.amount,
    required this.solde,
    required this.type,
    required this.status,
    required this.devise,
    required this.dateCreated,
    required this.dateTreatment,
    required this.reference,
    // Envoi
      this.numberPhoneEnvoi = '',
      this.walletReceiverEnvoi = '',
      this.userSenderEnvoi = '',
      this.userPhoneSenderEnvoi = '',
      this.userReceiverEnvoi = '',
      this.userPhoneReceiverEnvoi = '',
    // Command
    this.cardIdCommand = '',
    this.phoneCommand = '',
    this.emailCommand = '',
    this.adressCommand = '',
    this.providerCommand = '',
    // Transfert
    this.userSenderTransfert = '',
    this.userPhoneSenderTransfert = '',
    this.countrySenderTransfert = '',
    this.amountReceiverTransfert = '',
    this.userReceiverTransfert = '',
    this.userPhoneReceiverTransfert = '',
    this.walletReceiverTransfert = '',
    this.countryReceiverTransfert = '',
    // Facture
    this.numberContractFacture = '',
    this.numberDecoderFacture = '',
    this.idInvoiceFacture = '',
    this.nameFacture = '',
    this.type_received = '',
    this.offerFacture = '',
    this.numberPhoneFacture = '',
    // Versement
    this.numberCompteVersement = '',
    this.clientFullnameVersement = '',
    this.clientPhoneVersement = '',
    // Rechargement
    this.nameRechargement = '',
    this.numCarteRechargement = '',
    // Credit
    this.phoneCredit = '',
    this.choiseType = '',
    this.balance_before ='',
    this.amount_solde_before_drawal = '',
    this.costs = '',
      this.num_piece = '',
    this.validated_date = '',
    this.phone_benef = '',
    this.name_benef = '',
    this.bank_code = '',
    this.guichet_code = '',
    this.num_authers = '',
    this.type_piece = '',


  });

  factory CommissionModel.fromJson(Map<String, dynamic> json) {
    return CommissionModel(
      id: json['id'],
      amount: json['amount_with_draw'] ?? '',
      provider: json['provider'] ?? '',
      solde: json['solde_account'] ?? '',
      type: json['type'] ?? '',
      status: json['status'] ?? '',
      devise: json['devise'] ?? '',
      costs: json['frais'] ?? '',

      choiseType: json['choose_transaction'] ?? 'Commission',
      dateCreated: json['date_created'] ?? '',
      dateTreatment: json['date_treatment'] ?? '',
      reference: json['reference'] ?? '',
      balance_before: json['balance_before'] ?? '',
    );
  }
}