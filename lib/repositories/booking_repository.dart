import '../services/api_client.dart';
import '../models/booking_slot.dart';
import '../models/booking.dart';

class BookingRepository {
  final ApiClient _api;
  BookingRepository(this._api);

  Future<List<BookingSlot>> slots(int serviceId, DateTime date) async {
    final res = await _api.get('/api/jadwal/available', query: {
      'service_id': serviceId,
      'date': date.toIso8601String().split('T').first,
    });
    final items = (res['data'] ?? res['jadwal'] ?? []) as List;
    return items.map((e) => BookingSlot.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Booking> create({required int serviceId, required DateTime dateTime}) async {
    final res = await _api.post('/api/bookings', body: {
      'service_id': serviceId,
      'date_time': dateTime.toIso8601String(),
    });
    return Booking.fromJson(res['data'] ?? res);
  }
}
