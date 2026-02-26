class SousDistributeur {
  final int id;
  final String firstname;
  final String lastname;
  final String email;
  final String phone;
  final String? zone;
  final int status;
  final String? image;
  final String typeUsers;
  final String? walletId;
  final String country;
  final String? city;
  final int isCustumers;
  final int isUnderDistributer;
  

  SousDistributeur({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.email,
    required this.phone,
    this.zone,
    required this.status,
    this.image,
    required this.typeUsers,
    this.walletId,
    required this.country,
    this.city,
    required this.isCustumers,
    required this.isUnderDistributer,
  });

  String get fullName => '$firstname $lastname';
  String get location {
    String loc = country;
    if (city != null && city!.isNotEmpty) {
      loc += ', $city';
    }
    if (zone != null && zone!.isNotEmpty) {
      loc += ' - $zone';
    }
    return loc;
  }

  bool get isActive => status == 1;
}