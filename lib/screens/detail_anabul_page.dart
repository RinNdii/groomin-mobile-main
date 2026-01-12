import 'package:flutter/material.dart';
import 'edit_anabul_page.dart';

class DetailAnabulPage extends StatefulWidget {
  final Map<String, String> pet;
  const DetailAnabulPage({super.key, required this.pet});

  @override
  State<DetailAnabulPage> createState() => _DetailAnabulPageState();
}

class _DetailAnabulPageState extends State<DetailAnabulPage> {
  late Map<String, String> _pet;

  @override
  void initState() {
    super.initState();
    _pet = Map.from(widget.pet);
  }

  @override
  Widget build(BuildContext context) {
    final name = _pet['name'] ?? 'Anabul';
    final species = _pet['species'] ?? '';
    final breed = _pet['breed'] ?? _pet['species'] ?? '';
    final age = _pet['age'] ?? '';
    final gender = _pet['gender'] ?? _pet['jenis_kelamin'] ?? '';
    final weight = _pet['weight'] ?? _pet['berat_badan'] ?? '';
    final avatar = _pet['avatar'] ?? '';
    final notes = _pet['notes'] ?? 'Tidak ada catatan khusus';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F4),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.black87),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Detail Anabul',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  TextButton(
                    onPressed: _openEditor,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.orange.shade100,
                      foregroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Edit', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),

            // Image
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: avatar.isNotEmpty ? Image.network(avatar, fit: BoxFit.cover) : const Icon(Icons.pets, size: 96, color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Info Card
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Informasi Anabul', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        children: [
                          _infoRow('Nama', name),
                          const Divider(),
                          _infoRow('Jenis', species),
                          const Divider(),
                          _infoRow('Ras', breed),
                          const Divider(),
                          _infoRow('Umur', age),
                          const Divider(),
                          _infoRow('Jenis Kelamin', gender),
                          const Divider(),
                          _infoRow('Berat Badan', weight),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                    const Text('Catatan Khusus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Text(notes),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/schedule');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 255, 202, 166),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Booking Grooming', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditor() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => EditAnabulPage(pet: _pet)),
    );
    if (result != null) {
      setState(() {
        _pet = Map.from(result);
      });
    }
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Expanded(flex: 3, child: Text(label + ' :', style: const TextStyle(color: Colors.black54))),
        Expanded(flex: 7, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
      ],
    );
  }
}
