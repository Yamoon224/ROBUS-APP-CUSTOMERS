class NotificationModel {
  late String id;
  late Map data;
  late String readAt;
  late String createdAt;
  late String image = '';

  NotificationModel({
    required this.id,
    required this.data,
    required this.readAt,
    this.image = '',
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      data: json['data'],
      readAt: json['read_at'] ?? '',
      image: json['image'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}
