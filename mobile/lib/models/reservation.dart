// Modèle réservation : quantité, prix total et statut confirmé.
class Reservation {
  final int id;
  final int eventId;
  final String eventTitle;
  final int quantity;
  final double totalPrice;
  final String status;
  final String? createdAt;

  const Reservation({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    this.createdAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      eventId: json['event_id'] is int
          ? json['event_id']
          : int.parse(json['event_id'].toString()),
      eventTitle: json['event_title'] ?? '',
      quantity: json['quantity'] ?? 0,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0,
      status: json['status'] ?? 'confirmed',
      createdAt: json['created_at'],
    );
  }
}
