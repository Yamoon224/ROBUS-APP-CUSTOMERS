// models/wallet_phone_choose.dart
class WalletPhoneChooseModel {
  final int id;
  final int updatedBy;
  final int userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Ajoutez d'autres champs selon votre API
  
  WalletPhoneChooseModel({
    required this.id,
    required this.updatedBy,
    required this.userId,
    this.createdAt,
    this.updatedAt,
  });
  
  factory WalletPhoneChooseModel.fromJson(Map<String, dynamic> json) {
    return WalletPhoneChooseModel(
      id: json['id'] ?? 0,
      updatedBy: json['updated_by'] ?? 0,
      userId: json['userId'] ?? 0,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'updated_by': updatedBy,
      'userId': userId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}