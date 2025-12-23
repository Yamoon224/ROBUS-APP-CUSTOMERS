class NotificationModel {
  late String id;
  late Map data;
  late String readAt;
  late String createdAt;

  NotificationModel(
      {required this.id,
      required this.data,
      required this.readAt,
      required this.createdAt});

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
        id: json['id'],
        data: json['data'],
        readAt: json['read_at'] ?? '',
        createdAt: json['created_at'] ?? '');
  }
}
