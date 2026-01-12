import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../repositories/services_repository.dart';
import '../repositories/user_repository.dart';
import '../models/user.dart';
import 'anabul_saya.dart';
import 'add_anabul_page.dart';
import 'grooming_packages_page.dart';

class ServicesListPage extends StatefulWidget {
  final ServicesRepository services;
  final UserRepository users;
  final Function(String)? onCategorySelected;
  final String greeting;

  const ServicesListPage({
    super.key,
    required this.services,
    required this.users,
    this.onCategorySelected,
    required this.greeting,
  });

  @override
  State<ServicesListPage> createState() => _ServicesListPageState();
}

class _ServicesListPageState extends State<ServicesListPage> {
  // --- 1. DATA & VARIABLE ---
  late Future<User> _futureUser;
  int _currentNewsIndex = 0;
  final PageController _promoPageController = PageController();

  // Data Dummy Awal untuk Anabul (Disimpan di RAM sementara)
  List<Map<String, String>> _myAnabuls = [
    {
      'id': '1',
      'name': 'Sumbul',
      'species': 'Kucing',
      'breed': 'Domestik',
      'age': '1 tahun',
      'weight': '4',
      'gender': 'Jantan',
      'notes': '-',
      'avatar': ''
    }
  ];

  final List<Map<String, String>> _newsList = [
    {
      "title": "MITOS KUCING INDOOR",
      "desc": "Mitos yang Sering Keliru Tentang Kucing Indoor",
      "color": "0xFFF57C00", // Orange
      "url": "https://www2.zoetis.co.id/artikel-dan-berita/fakta-yang-salah-tentang-kucing-indoor"
    },
    {
      "title": "BAHASA TUBUH ANABUL",
      "desc": "Tips memahami bahasa tubuh hewan kesayangan",
      "color": "0xFF43A047", // Hijau
      "url": "https://www.google.com" 
    },
  ];

  @override
  void initState() {
    super.initState();
    _futureUser = widget.users.me();
  }

  // --- 2. FUNGSI NAVIGASI (INTI ALUR DATA) ---

  // A. Buka Halaman Tambah -> Terima Data Baru -> Simpan ke List
  Future<void> _navigateToAddAnabul() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddAnabulPage()),
    );

    // Jika user menekan tombol 'Simpan' di halaman Add, data dikembalikan kesini
    if (result != null && result is Map<String, String>) {
      setState(() {
        _myAnabuls.add(result); // Masukkan ke list
      });
      
      // Opsional: Langsung buka list anabul untuk melihat hasilnya
      _navigateToAnabulSaya(); 
    }
  }

  // B. Buka Halaman List -> Kirim List Terbaru -> Terima Update (Jika ada edit/hapus)
  Future<void> _navigateToAnabulSaya() async {
    final updatedList = await Navigator.push(
      context,
      MaterialPageRoute(
        // Kita kirim data _myAnabuls ke halaman list
        builder: (context) => AnabulSayaPage(pets: _myAnabuls),
      ),
    );

    // Jika user menekan tombol 'Back' dari halaman list, kita update data di dashboard
    if (updatedList != null && updatedList is List<Map<String, String>>) {
      setState(() {
        _myAnabuls = updatedList;
      });
    }
  }

  // --- 3. FUNGSI UTILITIES ---
  Future<void> _bukaLinkBerita(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('Tidak bisa membuka link $url');
      }
    } catch (e) {
      debugPrint('Error membuka link: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- A. HEADER (Sapaan) ---
              FutureBuilder<User>(
                future: _futureUser,
                builder: (context, snapshot) {
                  String displayName = "Pelanggan"; 
                  if (snapshot.hasData && snapshot.data != null) {
                    if (snapshot.data!.username.isNotEmpty) {
                      displayName = snapshot.data!.username;
                    }
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hai, $displayName👋',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.greeting, 
                            style: const TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple[50],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.pets, color: Colors.purpleAccent),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // --- B. SLIDER BERITA ---
              SizedBox(
                height: 180,
                child: PageView.builder(
                  controller: _promoPageController,
                  itemCount: _newsList.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentNewsIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final item = _newsList[index];
                    return GestureDetector(
                      onTap: () {
                        if (item['url'] != null) _bukaLinkBerita(item['url']!);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(int.parse(item["color"]!)),
                              Colors.orangeAccent,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text('Info & Tips Hewan',
                                      style: TextStyle(color: Colors.white, fontSize: 10)),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item["title"]!,
                                  style: const TextStyle(
                                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                Text(
                                  item["desc"]!,
                                  maxLines: 2,
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Baca Selengkapnya',
                                        style: TextStyle(
                                            color: Color(int.parse(item["color"]!)),
                                            fontWeight: FontWeight.bold, fontSize: 10),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_ios, 
                                        size: 10, color: Color(int.parse(item["color"]!)))
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // --- C. INDIKATOR TITIK ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_newsList.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentNewsIndex == index ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentNewsIndex == index ? Colors.deepOrange : Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              // --- D. TOMBOL ANABUL SAYA (Sudah pakai Fungsi Baru) ---
              GestureDetector(
                onTap: _navigateToAnabulSaya, // <--- Memanggil fungsi navigasi yang benar
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3EFEF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      'Anabul Saya',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- E. GRID MENU (TAMBAH & BOOKING) ---
              Row(
                children: [
                  // Tombol Tambah Anabul
                  Expanded(
                    child: GestureDetector(
                      onTap: _navigateToAddAnabul, // <--- Memanggil fungsi tambah yang benar
                      // Semantics: make this tappable even if child consumes gestures
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 140,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EFEF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: Colors.deepOrange,
                                  borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.add, color: Colors.white, size: 32),
                            ),
                            const SizedBox(height: 12),
                            const Text('Tambah\nAnabul',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Tombol Booking (opens GroomingPackagesPage)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => GroomingPackagesPage(services: widget.services)),
                        );
                      },
                      child: Container(
                        height: 140,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EFEF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.calendar_month, color: Colors.deepOrange, size: 56),
                            SizedBox(height: 8),
                            Text('Booking\nGrooming',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}