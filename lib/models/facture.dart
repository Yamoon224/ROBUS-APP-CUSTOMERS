class FactureModel {
  late int id;
  late String provider;
  late String nameFacture;
  late String type;
  late String description;
  late String percent;
  late String amount;
  late String reference;
  late String numberDecoderFacture;
  late String idInvoiceFacture;
  late String offerFacture;
  late String numberContractFacture;
  late String numberPhoneFacture;
  late String paiementChoixPhone;
  late String factureChoixType;
  late String devise;
  late String status;
  late String dateCreated;
  late String dateTreatment;
  late String solde;
  late String amountReceiver;

  // Command
  late String cardIdCommand;
  late String phoneCommand;
  late String emailCommand;
  late String adressCommand;
  late String providerCommand;
  // Envoi
  late String numberPhoneEnvoi;
  late String walletReceiverEnvoi;
  late String userSenderEnvoi;
  late String userPhoneSenderEnvoi;
  late String userReceiverEnvoi;
  late String userPhoneReceiverEnvoi;
  // Transfert
  late String userSenderTransfert;
  late String userPhoneSenderTransfert;
  late String countrySenderTransfert;
  late String amountReceiverTransfert;
  late String userReceiverTransfert;
  late String userPhoneReceiverTransfert;
  late String walletReceiverTransfert;
  late String countryReceiverTransfert;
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
  late String type_received;
  late String balance_before;
  late String amount_solde_before_drawal;
  late String costs;

  late String num_piece;
  late String validated_date;
  late String phone_benef;
  late String name_benef;
  late String bank_code;
  late String guichet_code;
  late String num_authers;
  late String type_piece;
  late String provider_type;


  FactureModel({
    required this.id,
    required this.provider,
    required this.nameFacture,
    required this.type,
    required this.description,
    required this.percent,
    required this.amount,
    required this.reference,
    required this.numberDecoderFacture,
    required this.idInvoiceFacture,
    required this.offerFacture,
    required this.numberContractFacture,
    required this.numberPhoneFacture,
    required this.paiementChoixPhone,
    required this.factureChoixType,
    this.amountReceiver = '',
    required this.devise,
    required this.status,
    required this.dateCreated,
    required this.dateTreatment,
    required this.solde,
    // Command
    this.cardIdCommand = '',
    this.phoneCommand = '',
    this.emailCommand = '',
    this.adressCommand = '',
    this.providerCommand = '',
    // Envoi
    this.numberPhoneEnvoi = '',
    this.walletReceiverEnvoi = '',
    this.userSenderEnvoi = '',
    this.userPhoneSenderEnvoi = '',
    this.userReceiverEnvoi = '',
    this.userPhoneReceiverEnvoi = '',
    // Transfert
    this.userSenderTransfert = '',
    this.userPhoneSenderTransfert = '',
    this.type_received = '',
    this.countrySenderTransfert = '',
    this.amountReceiverTransfert = '',
    this.userReceiverTransfert = '',
    this.userPhoneReceiverTransfert = '',
    this.walletReceiverTransfert = '',
    this.countryReceiverTransfert = '',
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
    this.provider_type = '',

  });

  factory FactureModel.fromJson(Map<String, dynamic> json) {
    return FactureModel(
      id: json['id'],
      provider: json['provider'] ?? '',
      nameFacture: json['name'] ?? '',
      type: json['type'] ?? '',
      amount: json['amount'] ?? '',
      reference: json['Reference'] ?? '',
      description: json['description'] ?? '',
      percent: json['payment_cost_percent'] ?? '',
      costs: json['frais'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      numberDecoderFacture: json['number_decoder'] ?? '',
      idInvoiceFacture: json['id_invoice'] ?? '',
      offerFacture: json['offer'] ?? '',
      choiseType: json['choose_transaction'] ?? 'Transfert',
      numberContractFacture: json['number_contract'] ?? '',
      numberPhoneFacture: json['number_phone'] ?? '',
      paiementChoixPhone: json['paiementChoix_phone'] ?? '',
      factureChoixType: json['factureChoix_type'] ?? '',
      devise: json['devise'] ?? '',
      status: json['status'] ?? '',
      dateCreated: json['date_created'] ?? '',
      dateTreatment: json['date_treatment'] ?? '',
      solde: json['solde_account'] ?? '',
      balance_before: json['balance_before'] ?? '',

    );
  }
}
