import '../services/api_client.dart';
import '../models/service.dart';
import '../models/review.dart';

class ServicesRepository {
  final ApiClient _api;
  ServicesRepository(this._api);

  Future<List<Service>> listServices() async {
    final res = await _api.get('/api/services');
    // Jika res langsung berupa List, gunakan itu. Jika Map, cari key data/services/dll.
    final raw = res is List
        ? res
        : (res['data'] ??
            res['services'] ??
            res['layanan'] ??
            res['items'] ??
            res);
    final items = raw is List ? raw : <dynamic>[];
    return items
        .map((e) => Service.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Service>> listServicesByCategory(String category) async {
    final res = await _api.get('/api/services', query: {'kategori': category});
    // Sama seperti listServices, tangani jika res langsung berupa List
    final raw = res is List
        ? res
        : (res['data'] ??
            res['services'] ??
            res['layanan'] ??
            res['items'] ??
            res);
    final items = raw is List ? raw : <dynamic>[];
    return items
        .map((e) => Service.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Service> getService(int id) async {
    final res = await _api.get('/api/services/$id');
    final raw = res['data'] ?? res['service'] ?? res['layanan'] ?? res;
    return Service.fromJson(Map<String, dynamic>.from(raw is Map ? raw : {}));
  }

  Future<List<Review>> reviews(int id) async {
    final res = await _api.get('/api/services/$id/reviews');
    final raw = res['data'] ?? res['reviews'] ?? res['ulasan'] ?? res;
    final items = raw is List ? raw : <dynamic>[];
    return items
        .map((e) => Review.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
