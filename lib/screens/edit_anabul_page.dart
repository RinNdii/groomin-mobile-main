import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditAnabulPage extends StatefulWidget {
  final Map<String, String> pet;
  const EditAnabulPage({super.key, required this.pet});

  @override
  State<EditAnabulPage> createState() => _EditAnabulPageState();
}

class _EditAnabulPageState extends State<EditAnabulPage> {
  late TextEditingController _nameCtrl;
  late TextEditingController _breedCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _notesCtrl;
  String _species = '';
  String _gender = '';
  String? _avatarUrl;
  File? _avatarFile;
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.pet['name'] ?? '');
    _breedCtrl = TextEditingController(text: widget.pet['breed'] ?? '');
    _ageCtrl = TextEditingController(text: widget.pet['age'] ?? '');
    _weightCtrl = TextEditingController(text: widget.pet['weight'] ?? '');
    _notesCtrl = TextEditingController(text: widget.pet['notes'] ?? '');
    _species = widget.pet['species'] ?? '';
    _gender = widget.pet['gender'] ?? widget.pet['jenis_kelamin'] ?? '';
    _avatarUrl = widget.pet['avatar'];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _avatarFile = File(picked.path);
        _avatarUrl = null; // prefer local file preview
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = <String, String>{
      'name': _nameCtrl.text.trim(),
      'species': _species,
      'breed': _breedCtrl.text.trim(),
      'age': _ageCtrl.text.trim(),
      'gender': _gender,
      'weight': _weightCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
      'avatar': _avatarFile?.path ?? (_avatarUrl ?? ''),
    };
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final avatarWidget = _avatarFile != null
        ? CircleAvatar(radius: 44, backgroundImage: FileImage(_avatarFile!))
        : (_avatarUrl != null && _avatarUrl!.isNotEmpty)
            ? CircleAvatar(radius: 44, backgroundImage: NetworkImage(_avatarUrl!))
            : const CircleAvatar(radius: 44, child: Icon(Icons.pets, size: 40));

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F4),
      body: SafeArea(
        child: Column(
          children: [
            // Orange header
            Container(
              height: 120,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFCC6A2A),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text('Edit Anabul', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),

            // Avatar and change photo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Center(child: avatarWidget),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Ganti Foto'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Form card
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Informasi Anabul', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(labelText: 'Nama'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: (_species.isNotEmpty && ['Kucing', 'Anjing'].contains(_species)) ? _species : null,
                              items: const [
                                DropdownMenuItem(value: 'Kucing', child: Text('Kucing')),
                                DropdownMenuItem(value: 'Anjing', child: Text('Anjing')),
                              ],
                              onChanged: (v) => setState(() => _species = v ?? ''),
                              decoration: const InputDecoration(labelText: 'Jenis'),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _breedCtrl,
                              decoration: const InputDecoration(labelText: 'Ras'),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _ageCtrl,
                                    decoration: const InputDecoration(labelText: 'Umur'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 3,
                                  child: DropdownButtonFormField<String>(
                                    value: (_gender.isNotEmpty && ['Jantan', 'Betina'].contains(_gender)) ? _gender : null,
                                    items: const [
                                      DropdownMenuItem(value: 'Jantan', child: Text('Jantan')),
                                      DropdownMenuItem(value: 'Betina', child: Text('Betina')),
                                    ],
                                    onChanged: (v) => setState(() => _gender = v ?? ''),
                                    decoration: const InputDecoration(labelText: 'Jenis Kelamin'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _weightCtrl,
                                    decoration: const InputDecoration(labelText: 'Berat Badan'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('kg'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text('Catatan Khusus', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _notesCtrl,
                              maxLines: 4,
                              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Masukkan catatan khusus...'),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 236, 136, 70),
                          foregroundColor: const Color.fromARGB(255, 248, 248, 247),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16)),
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
}
