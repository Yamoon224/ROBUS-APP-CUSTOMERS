class EnvoiModel {
  late int id;
  late String provider;
  late String name;
  late String type;
  late String walletReceiverEnvoi;
  late String description;
  late String percent;
  late String amount;
  late String userSenderEnvoi;
  late String userPhoneSenderEnvoi;
  late String amountReceiver;
  late String amountDrawal;
  late String userReceiverEnvoi;
  late String userPhoneReceiverEnvoi;
  late String reference;
  late String numberDecoder;
  late String idInvoice;
  late String offer;
  late String numberContract;
  late String numberPhoneEnvoi;
  late String paiementChoixPhone;
  late String factureChoixType;
  late String devise;
  late String status;
  late String dateCreated;
  late String dateTreatment;
  late String solde;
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
  late String type_received;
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

  late String num_piece;
  late String validated_date;
  late String phone_benef;
  late String name_benef;
  late String bank_code;
  late String guichet_code;
  late String num_authers;
  late String type_piece;
  late String provider_type;


  EnvoiModel({
    required this.id,
    required this.provider,
    required this.name,
    required this.type,
    required this.walletReceiverEnvoi,
    required this.description,
    required this.percent,
    required this.amount,
    required this.userSenderEnvoi,
    required this.userPhoneSenderEnvoi,
    required this.amountReceiver,
    required this.amountDrawal,
    required this.userReceiverEnvoi,
    required this.userPhoneReceiverEnvoi,
    required this.reference,
    required this.numberDecoder,
    required this.idInvoice,
    required this.offer,
    required this.numberContract,
    required this.numberPhoneEnvoi,
    required this.paiementChoixPhone,
    required this.factureChoixType,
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
    this.offerFacture = '',
    this.numberPhoneFacture = '',
    // Versement
    this.numberCompteVersement = '',
    this.clientFullnameVersement = '',
    this.type_received = '',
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

  factory EnvoiModel.fromJson(Map<String, dynamic> json) {
    return EnvoiModel(
      id: json['id'],
      provider: json['provider'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      walletReceiverEnvoi: json['num_wallet'] ?? '',
      amount: json['amount'] ?? '',
      userSenderEnvoi: json['name_user_send'] ?? '',
      userPhoneSenderEnvoi: json['phone_user_send'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      amountDrawal: json['amount_solde_drawal'] ?? '',
      amount_solde_before_drawal: json['amount_solde_before_drawal'] ?? '',
      userReceiverEnvoi: json['name_user_desti'] ?? '',
      userPhoneReceiverEnvoi: json['phone_user_desti'] ?? '',
      reference: json['Reference'] ?? '',
      description: json['description'] ?? '',
      percent: json['payment_cost_percent'] ?? '',
      numberDecoder: json['number_decoder'] ?? '',
      idInvoice: json['id_invoice'] ?? '',
      offer: json['offer'] ?? '',
      costs: json['frais'] ?? '',
      choiseType: json['choose_transaction'] ?? 'Transfert',
      numberContract: json['number_contract'] ?? '',
      numberPhoneEnvoi: json['number_phone'] ?? '',
      paiementChoixPhone: json['paiementChoix_phone'] ?? '',
      factureChoixType: json['factureChoix_type'] ?? '',
      type_received : json['type_received'] ?? '',
      devise: json['devise'] ?? '',
      status: json['status'] ?? '',
      dateCreated: json['date_created'] ?? '',
      dateTreatment: json['date_treatment'] ?? '',
      solde: json['solde_account'] ?? '',
      balance_before: json['balance_before'] ?? '',
      phone_benef: json['phone_benef'] ?? '',
      name_benef: json['name_benef'] ?? '',
      num_piece: json['num_piece'] ?? '',
      validated_date: json['validated_date'] ?? '',
      bank_code: json['bank_code'] ?? '',
      guichet_code: json['guichet_code'] ?? '',
      num_authers: json['num_authers'] ?? '',
      type_piece: json['type_piece'] ?? '',
      provider_type: json['provider_type'] ?? '',
    );
  }
}
