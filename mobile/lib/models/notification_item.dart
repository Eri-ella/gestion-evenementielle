// Modèle notification utilisateur : message, lu ou non, date de création.
class NotificationItem {
  final int id;
  final int eventId;
  final String message;
  final bool isRead;
  final String? createdAt;

  const NotificationItem({
    required this.id,
    required this.eventId,
    required this.message,
    required this.isRead,
    this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      eventId: json['event_id'] is int
          ? json['event_id']
          : int.parse(json['event_id'].toString()),
      message: json['message'] ?? '',
      isRead: json['is_read'] == true,
      createdAt: json['created_at'],
    );
  }
}
