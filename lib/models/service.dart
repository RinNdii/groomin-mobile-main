class Service {
  final int id;
  final String name;
  final String description;
  final double price;
  final double rating;
  final String? imageUrl;

  Service(
      {required this.id,
      required this.name,
      required this.description,
      required this.price,
      required this.rating,
      this.imageUrl});

  factory Service.fromJson(Map<String, dynamic> json) {
    final priceRaw = json['price'] ?? json['harga'] ?? 0;
    final ratingRaw = json['rating'] ?? 0;
    return Service(
      id: (json['id'] ?? 0) is String ? int.parse(json['id']) : json['id'] ?? 0,
      name: json['name'] ?? json['nama'] ?? json['nama_layanan'] ?? '',
      description: json['description'] ?? json['deskripsi'] ?? '',
      price: priceRaw is String
          ? double.tryParse(priceRaw) ?? 0
          : (priceRaw as num).toDouble(),
      rating: ratingRaw is String
          ? double.tryParse(ratingRaw) ?? 0
          : (ratingRaw as num).toDouble(),
      imageUrl: json['image_url'] ?? json['gambar'],
    );
  }
}
