class TransfertModel {
  late int id;
  late String provider;
  late String type;
  late String description;
  late String percent;
  late String amount;
  late String userSenderTransfert;
  late String userPhoneSenderTransfert;
  late String countrySenderTransfert;
  late String amountReceiver;
  late String amountDrawal;
  late String type_received;
  late String userReceiverTransfert;
  late String userPhoneReceiverTransfert;
  late String walletReceiverTransfert;
  late String countryReceiverTransfert;
  late String reference;
  late String numberCompte;
  late String phone;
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
  // Envoi
  late String numberPhoneEnvoi;
  late String walletReceiverEnvoi;
  late String userSenderEnvoi;
  late String userPhoneSenderEnvoi;
  late String userReceiverEnvoi;
  late String userPhoneReceiverEnvoi;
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

  TransfertModel({
    required this.id,
    required this.provider,
    required this.type,
    required this.description,
    required this.percent,
    required this.amount,
    required this.userSenderTransfert,
    required this.userPhoneSenderTransfert,
    required this.countrySenderTransfert,
    required this.amountReceiver,
    required this.amountDrawal,
    required this.userReceiverTransfert,
    required this.userPhoneReceiverTransfert,
    required this.walletReceiverTransfert,
    required this.countryReceiverTransfert,
    required this.reference,
    required this.numberCompte,
    required this.phone,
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
    required this.numberPhoneEnvoi,
    required this.walletReceiverEnvoi,
    required this.userSenderEnvoi,
    required this.userPhoneSenderEnvoi,
    required this.userReceiverEnvoi,
    required this.userPhoneReceiverEnvoi,
    // Facture
    required this.numberContractFacture,
    required this.numberDecoderFacture,
    required this.idInvoiceFacture,
    required this.nameFacture,
    required this.offerFacture,
    required this.numberPhoneFacture,
    // Versement
    required this.numberCompteVersement,
    required this.clientFullnameVersement,
    required this.clientPhoneVersement,
    // Rechargement
    required this.nameRechargement,
    required this.numCarteRechargement,
    // Credit
    required this.phoneCredit,
    this.choiseType = '',
    this.type_received = '',
    this.balance_before ='',
    this.amount_solde_before_drawal = '',
    this.costs = ''

  });

  factory TransfertModel.fromJson(Map<String, dynamic> json) {
    return TransfertModel(
      id: json['id'],
      provider: json['provider'] ?? '',
      type: json['type'] ?? '',
      amount: json['amount'] ?? '',
      userSenderTransfert: json['name_user_send'] ?? '',
      userPhoneSenderTransfert: json['phone_user_send'] ?? '',
      countrySenderTransfert: json['country'] ?? '',
      amountReceiver: json['amount_received'] ?? '',
      amountDrawal: json['amount_solde_drawal'] ?? '',
      userReceiverTransfert: json['name_user_desti'] ?? '',
      userPhoneReceiverTransfert: json['phone_user_desti'] ?? '',
      walletReceiverTransfert: json['num_wallet'] ?? '',
      countryReceiverTransfert: json['country'] ?? '',
      amount_solde_before_drawal: json['amount_solde_before_drawal'] ?? '',
      reference: json['Reference'] ?? '',
      description: json['description'] ?? '',
      percent: json['inter_cost_percent'] ?? '',
      numberCompte: json['number_compte'] ?? '',
      phone: json['phone'] ?? '',
      devise: json['devise'] ?? '',
      status: json['status'] ?? '',
      dateCreated: json['date_created'] ?? '',
      dateTreatment: json['date_treatment'] ?? '',
      choiseType: json['choose_transaction'] ?? 'Transfert',
      // Envoi
      walletReceiverEnvoi: json['num_wallet'] ?? '',
      userSenderEnvoi: json['name_user_send'] ?? '',
      userPhoneSenderEnvoi: json['phone_user_send'] ?? '',
      userReceiverEnvoi: json['name_user_desti'] ?? '',
      userPhoneReceiverEnvoi: json['phone_user_desti'] ?? '',
      numberPhoneEnvoi: json['number_phone'] ?? '',
      costs: json['frais'] ?? '',

      // Facture
      nameFacture: json['name'] ?? '',
      numberDecoderFacture: json['number_decoder'] ?? '',
      idInvoiceFacture: json['id_invoice'] ?? '',
      offerFacture: json['offer'] ?? '',
      numberContractFacture: json['number_contract'] ?? '',
      numberPhoneFacture: json['number_phone'] ?? '',
      // Versement
      clientFullnameVersement: json['client']['firstname'] != null
          ? '${json['client']['firstname']} ${json['client']['lastname']}'
          : '',
      clientPhoneVersement: json['client']['phone'] ?? '',
      numberCompteVersement: json['number_compte'] ?? '',
      // Rechargement
      nameRechargement: json['name'] ?? '',
      numCarteRechargement: json['num_carte'] ?? '',
      // Credit
      phoneCredit: json['phone'] ?? '',
      solde: json['solde_account'] ?? '',
      balance_before: json['balance_before'] ?? '',

    );
  }
}
