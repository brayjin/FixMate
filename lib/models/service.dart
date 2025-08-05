class Service {
  final String id;
  final String name;
  final String? category;
  final double? basePrice;
  final int? duration; // in minutes
  final DateTime? createdAt;

  Service({
    required this.id,
    required this.name,
    this.category,
    this.basePrice,
    this.duration,
    this.createdAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String?,
      basePrice: (json['base_price'] as num?)?.toDouble(),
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
      'category': category,
      'base_price': basePrice,
      'duration': duration,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}