import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';

class SettingsPage extends StatelessWidget {
  final AuthRepository auth;
  const SettingsPage({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    bool notif = true;
    return Scaffold(
      appBar: AppBar(title: const Text('Atur')),
      body: ListView(
        children: [
          SwitchListTile(value: notif, onChanged: (_) {}, title: const Text('Pengingat')),
          ListTile(leading: const Icon(Icons.logout), title: const Text('Logout'), onTap: () async { await auth.logout(); if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false); }, textColor: c.primary),
        ],
      ),
    );
  }
}
