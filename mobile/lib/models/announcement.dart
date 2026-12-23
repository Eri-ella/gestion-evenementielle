// Modèle annonce d'un événement (titre, message, date de création).
class Announcement {
  final int id;
  final int eventId;
  final String title;
  final String message;
  final String? createdAt;
  final String? imageUrl;

  const Announcement({
    required this.id,
    required this.eventId,
    required this.title,
    required this.message,
    this.createdAt,
    this.imageUrl,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      eventId: json['event_id'] is int
          ? json['event_id']
          : int.parse(json['event_id'].toString()),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      createdAt: json['created_at'],
      imageUrl: json['image_url'],
    );
  }
}
