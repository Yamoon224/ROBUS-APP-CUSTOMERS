class ProviderModel {
  late List name;

  ProviderModel({
    required this.name,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      name: json['name'],
    );
  }
}
