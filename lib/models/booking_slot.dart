class BookingSlot {
  final String time;
  final bool available;

  BookingSlot({required this.time, required this.available});

  factory BookingSlot.fromJson(Map<String, dynamic> json) {
    return BookingSlot(
      time: json['time'] ?? json['jam'] ?? '',
      available: json['available'] ?? json['tersedia'] ?? false,
    );
  }
}
