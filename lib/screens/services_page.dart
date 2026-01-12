import 'package:flutter/material.dart';
import '../repositories/services_repository.dart';
import '../models/service.dart';

class ServicesPage extends StatefulWidget {
  final ServicesRepository services;
  final String? initialCategory; // Tambahkan ini

  const ServicesPage({
    super.key,
    required this.services,
    this.initialCategory, // Tambahkan ini
  });

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<Service>> _futureServices;
  String _currentFilter = 'Semua'; // Filter aktif saat ini

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Set filter awal dari parameter, default ke 'Semua'
    _currentFilter = widget.initialCategory ?? 'Semua';
    _loadServices();
  }

  void _loadServices() {
    if (_currentFilter == 'Semua') {
      _futureServices = widget.services.listServices();
    } else {
      _futureServices = widget.services.listServicesByCategory(_currentFilter);
    }
  }

  // Update services jika parent mengubah konfigurasi
  @override
  void didUpdateWidget(ServicesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      setState(() {
        _currentFilter = widget.initialCategory ?? 'Semua';
        _loadServices();
      });
    }
  }

  // Fungsi ganti filter
  void _onFilterChanged(String category) {
    setState(() {
      _currentFilter = category;
      _loadServices();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hapus logika ModalRoute di sini karena kita pakai state management dari parent (HomePage)
    // atau biarkan sebagai fallback jika dipush via Navigator.pushNamed
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && widget.initialCategory == null) {
      // Hanya override jika initialCategory tidak diset dari parent
      // Update filter internal juga
      _currentFilter = args;
      _futureServices = widget.services.listServicesByCategory(args);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              // Filter Toggle Section with better styling
              Container(
                height: 45,
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border:
                      Border.all(color: const Color(0xFFF2994A), width: 1.5),
                ),
                child: Row(
                  children: [
                    _buildFilterButton('Kucing'),
                    _buildFilterButton('Anjing'),
                  ],
                ),
              ),
              Container(
                color: Colors.white,
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xFFF2994A),
                  ),
                  unselectedLabelColor: const Color(0xFF8B5A2B),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  dividerColor: Colors.transparent,
                  padding: const EdgeInsets.all(4),
                  tabs: const [
                    Tab(text: 'Layanan'),
                    Tab(text: 'Paket'),
                    Tab(text: 'Review'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildServiceGrid(), // Tab Layanan
          _buildServiceGrid(), // Tab Paket (sementara pakai data yg sama)
          _buildReviews(), // Tab Review
        ],
      ),
    );
  }

  // Widget tombol filter
  Widget _buildFilterButton(String category) {
    final isSelected = _currentFilter == category;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onFilterChanged(category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF2994A) : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            category,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFFF2994A),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceGrid() {
    return FutureBuilder<List<Service>>(
      future: _futureServices,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Gagal memuat layanan: ${snapshot.error}'));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const Center(child: Text('Belum ada layanan'));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75, // Sedikit lebih tinggi untuk konten
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => _ServiceCard(service: items[i]),
        );
      },
    );
  }

  Widget _buildReviews() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Center(
          child: Column(
            children: [
              Text(
                '4.5',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 28),
                  Icon(Icons.star, color: Colors.amber, size: 28),
                  Icon(Icons.star, color: Colors.amber, size: 28),
                  Icon(Icons.star, color: Colors.amber, size: 28),
                  Icon(Icons.star_half, color: Colors.amber, size: 28),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        _ReviewItem(
          name: 'Naila Salma',
          content:
              'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
          rating: 5.0,
        ),
        _ReviewItem(
          name: 'Naila Salma',
          content: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
          rating: 5.0,
        ),
        _ReviewItem(
          name: 'Naila Salma',
          content:
              'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet.',
          rating: 5.0,
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final Service service;
  const _ServiceCard({required this.service});

  String _formatCurrency(double price) {
    // Simple currency formatter without intl dependency
    return 'Rp. ${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/service_detail', arguments: service.id);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Container(
                  color: const Color(0xFFFFF5EE), // Background color for image
                  width: double.infinity,
                  padding: const EdgeInsets.all(12.0),
                  child: Image.asset(
                    service.imageUrl ?? 'assets/illustrations/layanan.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            // Content Section
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatCurrency(service.price),
                          style: const TextStyle(
                            color: Color(0xFFB85C18),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/service_detail',
                          arguments: service.id);
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFB85C18), // Primary color
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final String name;
  final String content;
  final double rating;

  const _ReviewItem({
    required this.name,
    required this.content,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFE0E0E0),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(
            5,
            (index) => Icon(
              index < rating ? Icons.star : Icons.star_border,
              color: Colors.amber,
              size: 16,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Divider(thickness: 1, color: Color(0xFFF0F0F0)),
        const SizedBox(height: 16),
      ],
    );
  }
}
