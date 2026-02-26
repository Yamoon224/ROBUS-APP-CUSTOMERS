class CommandModel {
  late int id;
  late String providerCommand;
  late String description;
  late String provider;
  late String type;
  late String percent;
  late String amount;
  late String devise;
  late String cardIdCommand;
  late String phoneCommand;
  late String emailCommand;
  late String adressCommand;
  late String reference;
  late String status;
  late String dateCreated;
  late String dateTreatment;
  late String solde;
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
  late String type_received;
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
  late String amountReceiver;

  late String num_piece;
  late String validated_date;
  late String phone_benef;
  late String name_benef;
  late String bank_code;
  late String guichet_code;
  late String num_authers;
  late String type_piece;
  late String provider_type;


  CommandModel({
    required this.id,
    required this.providerCommand,
    required this.description,
    required this.type,
    this.provider = '',
    required this.percent,
    required this.amount,
    required this.devise,
    required this.cardIdCommand,
    required this.phoneCommand,
    required this.emailCommand,
    required this.adressCommand,
    required this.reference,
     this.amountReceiver = '',
    required this.status,
    required this.dateCreated,
    required this.dateTreatment,
    required this.solde,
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
    this.provider_type = '',

  });

  factory CommandModel.fromJson(Map<String, dynamic> json) {
    return CommandModel(
      id: json['id'],
      provider: json['provider'] ?? '',
      providerCommand: json['provider'] ?? '',
      description: 'Demande de commande de carte',
      type: json['type'] ?? '',
      amount: json['amount'] ?? '',
      cardIdCommand: json['number_card'] ?? '',
      phoneCommand: json['phone'] ?? '',
      emailCommand: json['email'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      costs: json['frais'] ?? '',
      adressCommand: json['address'] ?? '',
      reference: json['ref_card'] ?? '',
      percent: json['percent_order_card'] ?? '',
      devise: json['devise'] ?? '',
      choiseType: json['choose_transaction'] ?? 'Transfert',
      status: json['status'],
      dateCreated: json['date_created'] ?? '',
      dateTreatment: json['date_treatment'] ?? '',
      solde: json['solde_account'] ?? '',
      balance_before: json['balance_before'] ?? '',
    );
  }
}
