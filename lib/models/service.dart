class Service {
  final String id;
  final String name;
  final String title; // For display purposes
  final String description;
  final String? category;
  final double price; // Changed from basePrice to price
  final double rating;
  final String providerId;
  final int? duration; // in minutes
  final DateTime? createdAt;

  Service({
    required this.id,
    required this.name,
    required this.title,
    required this.description,
    required this.price,
    required this.rating,
    required this.providerId,
    this.category,
    this.duration,
    this.createdAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as String,
      name: json['name'] as String,
      title: json['title'] as String? ?? json['name'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? (json['base_price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      providerId: json['provider_id'] as String? ?? '',
      duration: json['duration'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'rating': rating,
      'provider_id': providerId,
      'duration': duration,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}