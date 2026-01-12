class Booking {
  final int id;
  final int serviceId;
  final DateTime dateTime;
  final double price;

  Booking({required this.id, required this.serviceId, required this.dateTime, required this.price});

  factory Booking.fromJson(Map<String, dynamic> json) {
    final priceRaw = json['price'] ?? json['harga'] ?? 0;
    final dtRaw = json['date_time'] ?? json['waktu'];
    return Booking(
      id: (json['id'] ?? 0) is String ? int.parse(json['id']) : json['id'] ?? 0,
      serviceId: (json['service_id'] ?? json['layanan_id'] ?? 0) is String
          ? int.parse(json['service_id'] ?? json['layanan_id'])
          : json['service_id'] ?? json['layanan_id'] ?? 0,
      dateTime: dtRaw is String ? DateTime.parse(dtRaw) : DateTime.fromMillisecondsSinceEpoch((dtRaw ?? 0) as int),
      price: priceRaw is String ? double.tryParse(priceRaw) ?? 0 : (priceRaw as num).toDouble(),
    );
  }
}
