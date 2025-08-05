class Booking {
  final String id;
  final String userId;
  final String providerId;
  final String serviceId;
  final DateTime date;
  final String time;
  final String status;
  final String? notes;
  final String? receiptUrl;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.serviceId,
    required this.date,
    required this.time,
    required this.status,
    this.notes,
    this.receiptUrl,
    required this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      providerId: json['provider_id'] as String,
      serviceId: json['service_id'] as String,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'provider_id': providerId,
      'service_id': serviceId,
      'date': date.toIso8601String().split('T').first, // Format date as YYYY-MM-DD
      'time': time,
      'status': status,
      'notes': notes,
      'receipt_url': receiptUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}