class VirementModel {
  late int id;
  late String provider;
  late String type;
  late String clientFullnameVersement;
  late String clientPhoneVersement;
  late String description;
  late String percent;
  late String amount;
  late String reference;
  late String numberCompteVersement;
  late String devise;
  late String status;
  late String dateCreated;
  late String dateTreatment;
  late String type_received;
  late String solde;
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
  // Facture
  late String numberContractFacture;
  late String numberDecoderFacture;
  late String idInvoiceFacture;
  late String nameFacture;
  late String offerFacture;
  late String numberPhoneFacture;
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
  late String amountReceiver;
  late String numberDecoder;
  late String idInvoice;
  late String offer;
  late String numberContract;
  late String provider_type;

  VirementModel({
    required this.id,
    required this.provider,
    required this.type,
    required this.clientFullnameVersement,
    required this.clientPhoneVersement,
    required this.description,
    required this.percent,
    required this.amount,
    required this.reference,
    required this.numberCompteVersement,
    required this.devise,
    required this.status,
    required this.dateCreated,
    required this.dateTreatment,
    required this.solde,
    this.numberDecoder = '',
    this.idInvoice = '',
    this.offer = '',
    this.numberContract = '',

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
    this.countrySenderTransfert = '',
    this.amountReceiverTransfert = '',
    this.userReceiverTransfert = '',
    this.userPhoneReceiverTransfert = '',
    this.walletReceiverTransfert = '',
    this.countryReceiverTransfert = '',
    // Facture
    this.type_received = '',
    this.numberContractFacture = '',
    this.numberDecoderFacture = '',
    this.idInvoiceFacture = '',
    this.nameFacture = '',
    this.offerFacture = '',
    this.numberPhoneFacture = '',
    // Rechargement
    this.nameRechargement = '',
    this.numCarteRechargement = '',
    // Credit
    this.phoneCredit = '',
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
    this.amountReceiver = '',
    this.provider_type = '',
  });

  factory VirementModel.fromJson(Map<String, dynamic> json) {
    return VirementModel(
      id: json['id'],
      provider: json['provider'] ?? '',
      type: json['type'] ?? '',
      clientFullnameVersement: json['client']['firstname'] != null
          ? '${json['client']['firstname']} ${json['client']['lastname']}'
          : '',
      userReceiverEnvoi: json['client']['firstname'] != null
          ? '${json['client']['firstname']} ${json['client']['lastname']}'
          : '',
      clientPhoneVersement: json['client']['phone'] ?? '',
      amount: json['amount'] ?? '',
      reference: json['Reference'] ?? '',
      description: json['description'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      userPhoneReceiverEnvoi: json['phone'] ?? '',
      percent: json['bank_cost_percent'] ?? '',
      numberCompteVersement: json['number_compte'] ?? '',
      devise: json['devise'] ?? '',
      status: json['status'] ?? '',
      numberDecoder: json['number_compte'] ?? '',
      costs: json['frais'] ?? '',
      choiseType: json['choose_transaction'] ?? 'Tranfert',
      dateCreated: json['date_created'] ?? '',
      dateTreatment: json['date_treatment'] ?? '',
      solde: json['solde_account'] ?? '',
      balance_before: json['balance_before'] ?? '',
    );
  }
}
