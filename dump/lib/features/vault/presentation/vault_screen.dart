import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import '../../../features/dump/domain/dump_notifier.dart';
import '../../../features/dump/data/models/dump_entry.dart';

class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({super.key});
  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = _query.isEmpty
        ? ref.watch(dumpListProvider)
        : ref.watch(dumpSearchProvider(_query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vault'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              controller: _searchCtrl,
              hintText: 'Search prompts...',
              onChanged: (v) => setState(() => _query = v),
              leading: const Icon(Icons.search),
              trailing: [
                if (_query.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); },
                  ),
              ],
            ),
          ),
        ),
      ),
      body: entriesAsync.when(
        data: (entries) => entries.isEmpty
            ? const Center(child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 64),
                  SizedBox(height: 16),
                  Text('No entries yet.\nGo to Intake to add one.', textAlign: TextAlign.center),
                ],
              ))
            : MasonryGridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                itemCount: entries.length,
                itemBuilder: (context, i) => _VaultCard(entry: entries[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _VaultCard extends ConsumerWidget {
  final DumpEntry entry;
  const _VaultCard({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final hasImage = entry.resultImagePath != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onLongPress: () => _confirmDelete(context, ref),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasImage)
              Image.file(File(entry.resultImagePath!), fit: BoxFit.cover, width: double.infinity, height: 150)
            else
              Container(
                height: 100,
                color: cs.surfaceVariant,
                child: Center(child: Icon(Icons.image_not_supported_outlined, color: cs.onSurfaceVariant)),
              ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.prompt, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.smart_toy_rounded, size: 12, color: cs.primary),
                      const SizedBox(width: 4),
                      Expanded(child: Text(entry.modelId, style: TextStyle(fontSize: 11, color: cs.primary), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('MMM dd, yyyy').format(entry.createdAt),
                    style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _StatusChip(synced: entry.syncedToCloud, label: 'Cloud'),
                      const SizedBox(width: 4),
                      _StatusChip(synced: entry.emailedToLedger, label: 'Email'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: const Text('This will remove the entry from local storage.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ref.read(dumpNotifierProvider.notifier).deleteEntry(entry.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool synced;
  final String label;
  const _StatusChip({required this.synced, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: synced ? cs.primaryContainer : cs.errorContainer,
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 9, color: synced ? cs.onPrimaryContainer : cs.onErrorContainer),
      ),
    );
  }
}
