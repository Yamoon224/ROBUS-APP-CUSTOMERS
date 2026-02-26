class BankSend {
  late int id;
  late String provider;
  late String full_name;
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
  late String numberPhoneFacture;
  // Versement
  late String numberCompteVersement;
  late String clientFullnameVersement;
  late String clientPhoneVersement;
  // Rechargement
  late String nameRechargement;
  late String imageCard;
  late String type_received;
  late String numCarteRechargement;
  // Credit
  late String phoneCredit;
  late String choiseType;
  late String userPhone;
  late String userNumCompte;
  late String userNameAll;
  late String userPiece;
  late String userNameBenef;
  late String userValidated;
  late String userCountrySend;
  late String userCountryDesti;
  late String userSwit;
  late String userName;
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

  BankSend({
    required this.id,
    required this.provider,
    required this.full_name,
    required this.imageCard,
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
    this.clientPhoneVersement = '',
    // Rechargement
    this.nameRechargement = '',
    this.numCarteRechargement = '',
    this.choiseType = '',
    // Credit
    this.phoneCredit = '',
    this.userPhone = '',
    this.userNumCompte = '',
    this.userNameAll = '',
    this.userPiece = '',
    this.userNameBenef = '',
    this.userValidated = '',
    this.userCountrySend = '',
    this.userCountryDesti = '',
    this.userSwit = '',
    this.userName = '',
    this.balance_before = '',
    this.type_received = '',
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

  factory BankSend.fromJson(Map<String, dynamic> json) {
    return BankSend(
      id: json['id'],
      provider: json['provider'] ?? '',
      full_name: json['full_name'] ?? '',
      type: json['type'] ?? '',
      walletReceiverEnvoi: json['num_wallet'] ?? '',
      amount: json['amount'] ?? '',
      userSenderEnvoi: json['full_name'] ?? '',
      userPhone: json['phone'] ?? '',
      userNumCompte: json['number_compte'] ?? '',
      userNameAll: json['name_complet'] ?? '',
      userPiece: json['num_piece'] ?? '',
      userNameBenef: json['name_benef'] ?? '',
      type_piece: json['type_piece'] ?? '',
      userValidated: json['validated_date'] ?? '',
      userCountrySend: json['country_send'] ?? '',
      userCountryDesti: json['country_desti'] ?? '',
      userSwit: json['swit_code'] ?? '',
      userName: json['name'] ?? '',
      costs: json['frais'] ?? '',
      userPhoneSenderEnvoi: json['phone_user_send'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      imageCard: json['image'] ?? '',
      amountDrawal: json['amount_solde_drawal'] ?? '',
      userReceiverEnvoi: json['name_user_desti'] ?? '',
      userPhoneReceiverEnvoi: json['phone_user_desti'] ?? '',
      reference: json['Reference'] ?? '',
      description: json['description'] ?? '',
      percent: json['with_cost_percent'] ?? '',
      numberDecoder: json['number_decoder'] ?? '',
      idInvoice: json['choose_transaction'] ?? '',
      choiseType: json['choose_transaction'] ?? '',
      offer: json['offer'] ?? '',
      numberContract: json['number_contract'] ?? '',
      numberPhoneEnvoi: json['number_phone'] ?? '',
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
