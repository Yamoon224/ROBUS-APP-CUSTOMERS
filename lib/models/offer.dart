class OfferModel {
  late int id;
  late String name;
  late int amount;
  late int status;

  OfferModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.status,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      amount: json['amount'] ?? 0,
      status: json['status'] ?? 0,
    );
  }
}
