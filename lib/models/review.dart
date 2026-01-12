class Review {
  final int id;
  final int serviceId;
  final String userName;
  final double rating;
  final String comment;

  Review({required this.id, required this.serviceId, required this.userName, required this.rating, required this.comment});

  factory Review.fromJson(Map<String, dynamic> json) {
    final ratingRaw = json['rating'] ?? 0;
    return Review(
      id: (json['id'] ?? 0) is String ? int.parse(json['id']) : json['id'] ?? 0,
      serviceId: (json['service_id'] ?? json['layanan_id'] ?? 0) is String
          ? int.parse(json['service_id'] ?? json['layanan_id'])
          : json['service_id'] ?? json['layanan_id'] ?? 0,
      userName: json['user_name'] ?? json['nama_user'] ?? '',
      rating: ratingRaw is String ? double.tryParse(ratingRaw) ?? 0 : (ratingRaw as num).toDouble(),
      comment: json['comment'] ?? json['komentar'] ?? '',
    );
  }
}
