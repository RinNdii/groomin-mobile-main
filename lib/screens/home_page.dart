import 'package:flutter/material.dart';
import '../repositories/services_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/auth_repository.dart';
import 'services_list_page.dart';
import 'services_page.dart';
import 'profile_page.dart';
import 'riwayat_page.dart';

class HomePage extends StatefulWidget {
  final ServicesRepository services;
  final UserRepository users;
  final AuthRepository auth;
  const HomePage(
      {super.key,
      required this.services,
      required this.users,
      required this.auth});


  @override
  State<HomePage> createState() => _HomePageState();
}
//data dummy untuk berita
final List<Map<String, String>> news = [
    {  "title": "MITOS KUCING INDOOR",
      "desc": "Mitos yang Sering Keliru Tentang Kucing Indoor",
      "color": "0xFFF57C00", // Orange
    },
    {
      "title": "MAKANAN SEHAT",
      "desc": "Tips memilih makanan basah vs kering",
      "color": "0xFF43A047", // Hijau
    },
  ];

class _HomePageState extends State<HomePage> {
  // --- FUNGSI SAPAAN OTOMATIS (getSalam) ---
  String getSalam() {
    final now = DateTime.now();
    final hour = now.hour; // Mengambil jam dalam format 24 jam (0-23)

    if (hour >= 4 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  int _selectedIndex = 0;
  String? _selectedCategory; // State untuk menyimpan kategori yang dipilih

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category; // Set kategori
      _selectedIndex = 1; // Pindah ke tab Layanan (index 1)
    });
  }

  @override
  Widget build(BuildContext context) {
    // Panggil fungsi sapaan di sini
    final String currentGreeting = getSalam(); 
    
    final pages = [
      ServicesListPage(
        services: widget.services,
        users: widget.users,
        onCategorySelected: _onCategorySelected, // Pass callback
        // --- TERUSKAN SAPAAN SEBAGAI PROPERTI ---
        greeting: currentGreeting, // <--- BARIS INI PENTING!
      ), // Beranda (List Layanan)
      ServicesPage(
        services: widget.services,
        initialCategory: _selectedCategory, // Pass kategori terpilih
      ), // Halaman Layanan Baru dengan Tab (Layanan, Paket, Review)
      const RiwayatPage(),  // Halaman Riwayat
      ProfilePage(users: widget.users, auth: widget.auth), // Profil
    ];
    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepOrange, // Warna ikon aktif (Orange)
        unselectedItemColor: Colors.grey,     // Warna ikon mati
        showUnselectedLabels: true,
        backgroundColor: Colors.white,        // Background bar putih
        elevation: 0,                         // Menghilangkan bayangan jika ingin flat
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pets),
            label: 'Layanan',
          ),
          // ITEM BARU: RIWAYAT
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ], 
      ),
    );
  }
}