class RechargeModel {
  late int id;
  late String provider;
  late String nameRechargement;
  late String type;
  late String description;
  late String percent;
  late String amount;
  late String reference;
  late String devise;
  late String numCarteRechargement;
  late String status;
  late String dateCreated;
  late String dateTreatment;
  late String solde;
  late String provider_type;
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
  late String type_received;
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
  // Versement
  late String numberCompteVersement;
  late String clientFullnameVersement;
  late String clientPhoneVersement;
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
  late String cost_conversion;
  late String amount_conversion;
  late String numberDecoder;
  late String offer;
  late String idInvoice;
  late String numberContract;

  RechargeModel({
    required this.id,
    required this.provider,
    required this.nameRechargement,
    required this.type,
    required this.description,
    required this.percent,
    required this.amount,
    required this.reference,
    required this.devise,
    required this.numCarteRechargement,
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
    this.cost_conversion = '',
    this.amount_conversion = '',
    this.provider_type = '',
    this.offer = '',
    // Command
    this.numberDecoder = '',
    this.idInvoice = '',
    this.numberContract = '',
  });

  factory RechargeModel.fromJson(Map<String, dynamic> json) {
    return RechargeModel(
      id: json['id'],
      provider: json['provider'] ?? '',
      nameRechargement: json['name'] ?? '',
      type: json['type'] ?? '',
      amount: json['amount'] ?? '',
      reference: json['Reference'] ?? '',
      description: json['description'] ?? '',
      percent: json['deposit_cost_percent'] ?? '',
      devise: json['devise'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      numCarteRechargement: json['num_carte'] ?? '',
      status: json['status'] ?? '',
      costs: json['frais'] ?? '',
      choiseType: json['choose_transaction'] ?? 'Transfert',
      dateCreated: json['date_created'] ?? '',
      dateTreatment: json['date_treatment'] ?? '',
      solde: json['solde_account'] ?? '',
      balance_before: json['balance_before'] ?? '',
    );
  }
}
