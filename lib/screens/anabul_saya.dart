import 'package:flutter/material.dart';
import 'detail_anabul_page.dart';

class AnabulSayaPage extends StatefulWidget {
  final List<Map<String, String>>? pets;
  const AnabulSayaPage({super.key, this.pets});

  @override
  State<AnabulSayaPage> createState() => _AnabulSayaPageState();
}

class _AnabulSayaPageState extends State<AnabulSayaPage> {
  late List<Map<String, String>> _pets;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final defaultPets = [
      {
        'id': '1',
        'name': 'Sumbul',
        'species': 'Domestik',
        'age': '1 tahun',
        'avatar': ''
      }
    ];

    if (widget.pets != null && widget.pets!.isNotEmpty) {
      // Merge provided pets (e.g., from Add flow) with defaults
      _pets = [...defaultPets, ...widget.pets!];
    } else {
      _pets = defaultPets;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _pets.where((p) {
      final q = _searchController.text.toLowerCase();
      return p['name']!.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anabul Saya'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Cari nama anabul',
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('Belum ada Anabul'))
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final pet = results[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: pet['avatar']?.isNotEmpty == true
                                  ? NetworkImage(pet['avatar']!) as ImageProvider
                                  : null,
                              child: pet['avatar']?.isEmpty == true
                                  ? const Icon(Icons.pets, color: Colors.grey)
                                  : null,
                            ),
                            title: Text(pet['name'] ?? 'Anabul'),
                            subtitle: Text('${pet['species'] ?? ''} · ${pet['age'] ?? ''}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailAnabulPage(pet: pet),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      // Floating action button removed; add flow handled from ServicesListPage
    );
  }
}
