class Rating {
  final double rating;

  Rating({required this.rating});

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      rating: (json['rating'] as num).toDouble(),
    );
  }
}