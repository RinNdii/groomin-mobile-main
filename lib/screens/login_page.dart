import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';
// Asumsi APIClient berisi kelas ApiException, import sudah benar
import '../services/api_client.dart'; 

class LoginPage extends StatefulWidget {
  final AuthRepository auth;
  final VoidCallback onLoggedIn;
  const LoginPage({super.key, required this.auth, required this.onLoggedIn});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.auth.login(_email.text.trim(), _password.text);
      
      // --- PERBAIKAN 1: Cek mounted sebelum menggunakan context/callback ---
      if (!mounted) return; 
      
      widget.onLoggedIn();
      
    } catch (e) {
      // --- PERBAIKAN 2: Cek mounted sebelum setState di catch block ---
      if (!mounted) return; 

      setState(() {
        if (e.toString().contains('Connection refused') ||
            e.toString().contains('Failed to fetch')) {
          _error =
              'Gagal terhubung ke server.\nPastikan Laragon berjalan.\nJika di Emulator, gunakan 10.0.2.2 bukan localhost.';
        } else if (e is ApiException) {
          _error = e.message;
        } else {
          _error = e.toString();
        }
      });
    } finally {
      // --- PERBAIKAN 3: Cek mounted sebelum setState di finally block ---
      if (mounted) { 
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Tombol kembali (leading) dipertahankan, karena fungsi Navigator.pop(context) sudah benar untuk Login
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/illustrations/login.png',
                height: 300,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 28),
            // --- PERBAIKAN 4: Pemusatan Teks Sambutan ---
            Center( // Bungkus dengan Center untuk memposisikan teks di tengah horizontal
              child: const Text(
                'Selamat Datang Kembali\ndi GroomIn',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center, // Penting untuk teks multibaris
              ),
            ),
            const SizedBox(height: 32),
            
            // --- Input Fields ---
            _buildTextField(controller: _email, label: 'Email'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _password, label: 'Password', obscureText: true),
            const SizedBox(height: 12),
            
            // --- Pesan Error Kondisional ---
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
              
            const SizedBox(height: 24),
            
            // --- Tombol Masuk ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB85C18),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text(
                        'Masuk',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            
            // --- Tautan Daftar ---
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Belum punya akun? ',
                      style: TextStyle(color: Colors.black54)),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushReplacementNamed(context, '/register'),
                    child: const Text(
                      'Daftar disini',
                      style: TextStyle(
                        color: Color(0xFFCC8D4E),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // --- Widget _buildTextField (Tidak ada perubahan) ---
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.orange),
            ),
          ),
        ),
      ],
    );
  }
}