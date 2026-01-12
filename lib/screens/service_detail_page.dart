import 'package:flutter/material.dart';
import '../repositories/services_repository.dart';
import '../repositories/cart_repository.dart'; // Tambahkan import
import '../repositories/user_repository.dart'; // Tambahkan import
import '../models/service.dart';

class ServiceDetailPage extends StatefulWidget {
  final int serviceId;
  final ServicesRepository services;
  final CartRepository? cart; // Tambahkan field
  final UserRepository? users; // Tambahkan field

  const ServiceDetailPage({
    super.key,
    required this.serviceId,
    required this.services,
    this.cart,
    this.users,
  });

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  late Future<Service> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.services.getService(widget.serviceId);
  }

  String _formatCurrency(double price) {
    return 'Rp. ${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  Future<void> _addToCart() async {
    if (widget.cart == null || widget.users == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fitur keranjang belum siap')),
      );
      return;
    }

    try {
      // Ambil user ID dulu
      final user = await widget.users!.me();
      await widget.cart!.addToCart(
        serviceId: widget.serviceId,
        userId: user.id,
        quantity: 1,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil masuk keranjang'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal tambah keranjang: $e')),
        );
      }
    }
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
          'Layanan GroomIn',
          style:
              TextStyle(color: Color(0xFFB85C18), fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFB85C18)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<Service>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snapshot.data;
          if (s == null) {
            return const Center(child: Text('Data layanan tidak ditemukan'));
          }
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: 300,
                        alignment: Alignment.center,
                        child: Image.asset(
                          s.imageUrl ?? 'assets/illustrations/layanan.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _formatCurrency(s.price),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB85C18),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Rincian :',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.description.isEmpty
                          ? 'Merapikan bulu anabul di area tertentu (Wajah, Kaki, Area Higienis)'
                          : s.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _addToCart, // Panggil fungsi add to cart
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF2994A),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Keranjang',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/summary',
                                  arguments: {'serviceId': s.id});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFB85C18),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Pesan Sekarang',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
