import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/dump/data/repositories/dump_repository.dart';
import '../domain/sync_notifier.dart';

class NexusScreen extends ConsumerWidget {
  const NexusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nexus'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _SyncStatusCard(
            icon: Icons.cloud_upload_rounded,
            title: 'Cloud Mirror',
            subtitle: 'Google Drive App Data Folder',
            status: syncState.cloudStatus,
            onSync: () => ref.read(syncNotifierProvider.notifier).syncToCloud(),
          ),
          const SizedBox(height: 16),
          _SyncStatusCard(
            icon: Icons.email_rounded,
            title: 'Gmail Ledger',
            subtitle: 'Fail-safe email audit trail',
            status: syncState.emailStatus,
            onSync: () => ref.read(syncNotifierProvider.notifier).sendLedgerEmail(),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Triple-Lock Status', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _LockRow(tier: 'Tier 1', label: 'Local (Isar DB)', active: true),
                  _LockRow(tier: 'Tier 2', label: 'Cloud Mirror', active: syncState.cloudStatus == SyncStatus.success),
                  _LockRow(tier: 'Tier 3', label: 'Gmail Ledger', active: syncState.emailStatus == SyncStatus.success),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncStatusCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final SyncStatus status;
  final VoidCallback onSync;
  const _SyncStatusCard({
    required this.icon, required this.title, required this.subtitle,
    required this.status, required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (color, statusText) = switch (status) {
      SyncStatus.idle => (cs.onSurfaceVariant, 'Idle'),
      SyncStatus.syncing => (cs.primary, 'Syncing...'),
      SyncStatus.success => (Colors.green, 'Up to date'),
      SyncStatus.error => (cs.error, 'Error'),
    };
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 36, color: color),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(statusText, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 4),
            if (status != SyncStatus.syncing)
              OutlinedButton.icon(
                onPressed: onSync,
                icon: const Icon(Icons.sync, size: 14),
                label: const Text('Sync', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                ),
              ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _LockRow extends StatelessWidget {
  final String tier;
  final String label;
  final bool active;
  const _LockRow({required this.tier, required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(active ? Icons.lock_rounded : Icons.lock_open_rounded,
              size: 18, color: active ? Colors.green : cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Text('$tier: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(label),
        ],
      ),
    );
  }
}
