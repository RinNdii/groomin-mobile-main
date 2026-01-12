import 'package:flutter/material.dart';
import '../repositories/services_repository.dart';
import '../repositories/cart_repository.dart'; // Tambahkan import
import '../repositories/user_repository.dart'; // Tambahkan import
import '../models/service.dart';

class BookingSummaryPage extends StatefulWidget {
  final int? serviceId; // Ubah jadi nullable
  final ServicesRepository services;
  final CartRepository? cart; // Tambahkan
  final UserRepository? users; // Tambahkan

  const BookingSummaryPage({
    super.key,
    this.serviceId,
    required this.services,
    this.cart,
    this.users,
  });

  @override
  State<BookingSummaryPage> createState() => _BookingSummaryPageState();
}

class _BookingSummaryPageState extends State<BookingSummaryPage> {
  late Future<List<dynamic>> _futureItems; // Ubah tipe future

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    // Jika ada serviceId, muat 1 layanan itu saja (Direct Order)
    if (widget.serviceId != null) {
      _futureItems =
          widget.services.getService(widget.serviceId!).then((s) => [s]);
    }
    // Jika tidak ada serviceId, coba muat dari keranjang (Cart Order)
    else if (widget.cart != null && widget.users != null) {
      _futureItems = widget.users!.me().then((user) {
        return widget.cart!.getCart(user.id);
      }).then((cartItems) async {
        // Cart items biasanya berisi {id_layanan: 1, qty: 2, ...}
        // Kita perlu fetch detail layanan untuk setiap item
        // Catatan: Idealnya backend mengirim detail layanan via JOIN.
        // Di sini kita asumsikan kita fetch detail manual atau backend sudah kirim.

        // Jika backend keranjang belum join, kita fetch manual:
        // Namun agar efisien, anggap saja backend sudah kirim atau kita fetch satu per satu.
        List<dynamic> results = [];
        for (var item in cartItems) {
          // Sesuaikan dengan struktur response backend keranjang Anda
          // Jika response backend keranjang belum ada detail layanan, kita fetch:
          int sId = int.tryParse(item['id_layanan'].toString()) ?? 0;
          if (sId > 0) {
            try {
              final s = await widget.services.getService(sId);
              results.add(s); // Tambahkan object Service
            } catch (e) {
              print('Gagal load service $sId: $e');
            }
          }
        }
        return results;
      });
    } else {
      _futureItems = Future.value([]);
    }
  }

  String _formatCurrency(double price) {
    return 'Rp.${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Rincian Pesanan',
          style:
              TextStyle(color: Color(0xFFB85C18), fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFB85C18)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _futureItems,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('Tidak ada item pesanan'));
          }

          // Hitung total
          double total = 0;
          for (var item in items) {
            if (item is Service) {
              total += item.price;
            }
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5E6D8),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // List Items
                      ...items.map((item) {
                        if (item is Service) {
                          return Column(
                            children: [
                              _buildItem(item.name, item.price),
                              const SizedBox(height: 12),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                      const SizedBox(height: 8),
                      const Divider(color: Color(0xFFB85C18)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF5D4037),
                            ),
                          ),
                          Text(
                            _formatCurrency(total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF5D4037),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      // Jika multiple items, mungkin logic jadwalnya beda
                      // Untuk sementara ambil serviceId item pertama untuk navigasi
                      int? firstId;
                      if (items.isNotEmpty && items.first is Service) {
                        firstId = (items.first as Service).id;
                      }

                      if (firstId != null) {
                        Navigator.pushNamed(context, '/schedule',
                            arguments: {'serviceId': firstId});
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB85C18),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Atur Jadwal',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildItem(String name, double price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF5D4037),
          ),
        ),
        Text(
          _formatCurrency(price),
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF5D4037),
          ),
        ),
      ],
    );
  }
}
