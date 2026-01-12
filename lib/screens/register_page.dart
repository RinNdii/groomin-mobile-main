import 'package:flutter/material.dart';
// Pastikan path import WelcomeScreen sudah benar
import 'package:groomin_mobile/screens/welcome_screen.dart'; 
import '../repositories/auth_repository.dart';

class RegisterPage extends StatefulWidget {
  final AuthRepository auth;
  // Jika onRegistered tidak lagi digunakan untuk navigasi, Anda dapat menghapusnya.
  // Saya mempertahankannya, tetapi tidak dipanggil lagi di _submit().
  final VoidCallback onRegistered; 
  const RegisterPage(
      {super.key, required this.auth, required this.onRegistered});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _alamat = TextEditingController();
  String? _selectedGender;
  bool _loading = false;
  String? _error;

  // Hapus getter 'child' yang tidak diperlukan, itu menyebabkan warning atau error:
  // get child => null; 

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.auth.register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
          alamat: _alamat.text.trim(),
          jenisKelamin: _selectedGender,
          );

      // --- PERBAIKAN 1: CEK mounted sebelum menggunakan context ---
      // Ini mencegah warning/error 'Don't use BuildContexts across async gaps'.
      if (!mounted) return; 
      
      // --- Navigasi ke WelcomeScreen (Sudah benar menggunakan pushReplacement) ---
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const WelcomeScreen(),
        ),
      );
      
      // widget.onRegistered(); // Tidak dipanggil untuk mencegah navigasi ganda

    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      // --- PERBAIKAN 2: Cek mounted sebelum setState di finally block ---
      // Sama seperti di atas, ini adalah praktik terbaik.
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
        // Tombol kembali telah dinonaktifkan (otomatis)
        automaticallyImplyLeading: false, 
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/illustrations/register.png', 
                height: 200,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            // --- Pemusatan Teks Sambutan (Sudah benar) ---
            Center( 
              child: const Text(
                'Selamat datang di\nGroomIn',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            
            // --- TextFields ---
            _buildTextField(controller: _name, label: 'Nama Lengkap'),
            const SizedBox(height: 16),
            _buildTextField(controller: _email, label: 'Email'),
            const SizedBox(height: 16),
            _buildTextField(controller: _phone, label: 'No. Hp'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _password, label: 'Password', obscureText: true),
            const SizedBox(height: 12),
            _buildTextField(
                controller: _alamat, label: 'Alamat Lengkap', maxLines: 3),
            const SizedBox(height: 16),
            Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text(
      'Jenis Kelamin',
      style: TextStyle(
        fontSize: 14,
        color: Colors.black87,
        fontWeight: FontWeight.w500,
      ),
    ),
    const SizedBox(height: 8),
    Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _selectedGender,
          hint: const Text('Pilih Jenis Kelamin'),
          style: const TextStyle(color: Colors.black87, fontSize: 16),
          items: const [
            DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
            DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
          ],
          onChanged: (String? newValue) {
            setState(() {
              _selectedGender = newValue;
            });
          },
        ),
      ),
    ),
  ],
),
const SizedBox(height: 12),
            // --- PERBAIKAN 3: Menambahkan Kondisi if untuk Pesan Error ---
            // Hindari memanggil _error! jika _error == null, yang dapat menyebabkan error runtime.
            if (_error != null) 
              Text(_error!, style: const TextStyle(color: Colors.red)),
              
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                // ... (style tombol)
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
                        'Daftar',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            
            // --- Tautan Login (Sudah benar) ---
            Center( 
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun? ',
                      style: TextStyle(color: Colors.black54)),
                  GestureDetector(
                    // Navigasi ke rute LOGIN (sudah benar)
                    onTap: () =>
                        Navigator.pushReplacementNamed(context, '/login'), 
                    child: const Text(
                      'login disini',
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool obscureText = false,
    int? maxLines = 1,
  }) {
    // ... (Fungsi _buildTextField tidak berubah dan sudah benar)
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
            fillColor: const Color(0xFFF5F5F5), // Warna abu-abu muda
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