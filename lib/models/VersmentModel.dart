class VersmentModel {
  late int id;
  late String provider;
  late String full_name;
  late String type;
  late String walletReceiverEnvoi;
  late String description;
  late String type_received;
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
  late String numberAccompte;
  late String bankCode;
  late String numberAuther;
  late String numberGuichet;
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

  VersmentModel({
    required this.id,
    required this.provider,
    required this.full_name,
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
    this.type_received = '',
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
    this.clientPhoneVersement = '',
    // Rechargement
    this.nameRechargement = '',
    this.numCarteRechargement = '',
    // Credit
    this.phoneCredit = '',
    this.bankCode = '',
    this.numberAccompte = '',
    this.numberAuther = '',
    this.numberGuichet = '',
    this.choiseType = '',
    this.balance_before = '',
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


  factory VersmentModel.fromJson(Map<String, dynamic> json) {
    return VersmentModel(
      id: json['id'],
      provider: json['provider'] ?? '',
      full_name: json['full_name'] ?? '',
      type: json['type'] ?? '',
      walletReceiverEnvoi: json['num_wallet'] ?? '',
      amount: json['amount'] ?? '',
      userSenderEnvoi: json['full_name'] ?? '',
      userPhoneSenderEnvoi: json['phone'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      amountDrawal: json['amount_solde_drawal'] ?? '',
      userReceiverEnvoi: json['name_user_desti'] ?? '',
      userPhoneReceiverEnvoi: json['phone_user_desti'] ?? '',
      reference: json['Reference'] ?? '',
      description: json['description'] ?? '',
      percent: json['with_cost_percent'] ?? '',
      numberDecoder: json['num_accompte'] ?? '',
      idInvoice: json['bank_code'] ?? '',
      offer: json['num_authers'] ?? '',
      numberContract: json['guichet_code'] ?? '',
      numberPhoneEnvoi: json['phone'] ?? '',
      choiseType: json['choose_transaction'] ?? 'Transfert',
      costs: json['frais'] ?? '',

      numberAccompte: json['num_accompte'] ?? '',
      bankCode: json['bank_code'] ?? '',
      numberAuther: json['num_authers'] ?? '',
      numberGuichet: json['guichet_code'] ?? '',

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
