import '../services/api_client.dart';

class CartRepository {
  final ApiClient _api;
  CartRepository(this._api);

  Future<dynamic> addToCart({
    required int serviceId,
    required int userId,
    int quantity = 1,
  }) async {
    final res = await _api.post('/api/keranjang', body: {
      'service_id': serviceId,
      'id_user': userId,
      'qty': quantity,
    });
    return res;
  }

  Future<List<dynamic>> getCart(int userId) async {
    final res = await _api.get('/api/keranjang', query: {'user_id': userId});
    final items = res is List ? res : (res['data'] ?? []);
    return items as List;
  }
}
