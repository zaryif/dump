import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/providers/auth_provider.dart';

class IdentityScreen extends ConsumerWidget {
  const IdentityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Identity'), centerTitle: true),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                    child: user.photoURL == null ? const Icon(Icons.person, size: 48) : null,
                  ),
                ),
                const SizedBox(height: 16),
                Center(child: Text(user.displayName ?? 'Anonymous', style: Theme.of(context).textTheme.titleLarge)),
                Center(child: Text(user.email ?? '', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
                const SizedBox(height: 32),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.verified_user_rounded),
                        title: const Text('Account Provider'),
                        subtitle: Text(user.providerData.isNotEmpty ? user.providerData.first.providerId : 'Unknown'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.calendar_today_rounded),
                        title: const Text('Account Created'),
                        subtitle: Text(user.metadata.creationTime?.toIso8601String() ?? '-'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.tonal(
                  onPressed: () => FirebaseAuth.instance.signOut(),
                  style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                  child: const Text('Sign Out'),
                ),
              ],
            ),
    );
  }
}
