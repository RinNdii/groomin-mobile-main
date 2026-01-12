import 'package:flutter/material.dart';
import '../repositories/services_repository.dart';
import '../models/review.dart';

class ServiceReviewsPage extends StatefulWidget {
  final int serviceId;
  final ServicesRepository services;
  const ServiceReviewsPage({super.key, required this.serviceId, required this.services});

  @override
  State<ServiceReviewsPage> createState() => _ServiceReviewsPageState();
}

class _ServiceReviewsPageState extends State<ServiceReviewsPage> {
  late Future<List<Review>> _future;
  @override
  void initState() {
    super.initState();
    _future = widget.services.reviews(widget.serviceId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ulasan Groomin')),
      body: FutureBuilder<List<Review>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) return const Center(child: Text('Belum ada ulasan'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (_, i) {
              final r = items[i];
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(r.userName),
                subtitle: Text(r.comment),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star, color: Colors.amber), const SizedBox(width: 4), Text(r.rating.toStringAsFixed(1))]),
              );
            },
            separatorBuilder: (_, __) => const Divider(),
            itemCount: items.length,
          );
        },
      ),
    );
  }
}
