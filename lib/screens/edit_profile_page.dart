import 'package:flutter/material.dart';
import '../repositories/user_repository.dart';

class EditProfilePage extends StatefulWidget {
  final UserRepository users;
  const EditProfilePage({super.key, required this.users});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _alamat = TextEditingController();
  final _jenis_kelamin = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _load() async {
    final u = await widget.users.me();
    _name.text = u.username;
    _email.text = u.email;
    _phone.text = u.phone ?? '';

    _alamat.text = u.alamat ?? '';
    _jenis_kelamin.text = u.jenisKelamin ?? '';
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.users.update(
        username: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),

        alamat: _alamat.text.trim(),
        jenisKelamin: _jenis_kelamin.text.trim(),
      );
      // Password update logic would go here if backend supported it
      if (!mounted) return;
      Navigator.pop(context, true); // Return true to indicate update
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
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
          'Edit Profil',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFB85C18)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFD6E4FF), // Light blue background
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/illustrations/login.png', // Placeholder cat image
                        width: 60,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 16, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Text(
                    _name.text.isEmpty ? 'Nama Pengguna' : _name.text,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    _email.text.isEmpty
                        ? 'namapengguna@gmail.com'
                        : _email.text,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildTextField(label: 'Nama', controller: _name),
            const SizedBox(height: 16),
            _buildTextField(label: 'Email', controller: _email),
            const SizedBox(height: 16),
            _buildTextField(label: 'Nomor Hp.', controller: _phone),
            const SizedBox(height: 16),
            _buildTextField(
                label: 'Password', controller: _password, obscureText: true),
            const SizedBox(height: 24),
            _buildTextField(label: 'Alamat.', controller: _alamat),
            const SizedBox(height: 16),
            _buildTextField(
                label: 'Jenis_Kelamin.', controller: _jenis_kelamin),
            const SizedBox(height: 16),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB85C18),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Simpan',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: Colors.black87)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFEEEAE4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}
