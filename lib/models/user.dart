class User {
  final String id;
  final String? name;
  final String? email;
  final String? phone;
  final String? type;
  final String? location;
  final String? bio;
  final String? profilePic;
  final DateTime? createdAt;

  User({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.type,
    this.location,
    this.bio,
    this.profilePic,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      type: json['type'] as String?,
      location: json['location'] as String?,
      bio: json['bio'] as String?,
      profilePic: json['profile_pic'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'type': type,
      'location': location,
      'bio': bio,
      'profile_pic': profilePic,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}