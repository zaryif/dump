import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/model_preset.dart';
import '../data/repositories/model_preset_repository.dart';

class LabScreen extends ConsumerWidget {
  const LabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presetsAsync = ref.watch(modelPresetListProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddPresetDialog(context, ref),
          ),
        ],
      ),
      body: presetsAsync.when(
        data: (presets) => presets.isEmpty
            ? const Center(child: Text('No model presets yet.\nTap + to add one.', textAlign: TextAlign.center))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: presets.length,
                itemBuilder: (context, i) => _PresetCard(preset: presets[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showAddPresetDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final modelIdCtrl = TextEditingController();
    final endpointCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Model Preset'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Preset Name', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: modelIdCtrl, decoration: const InputDecoration(labelText: 'Model ID', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: endpointCtrl, decoration: const InputDecoration(labelText: 'API Endpoint (optional)', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.isEmpty || modelIdCtrl.text.isEmpty) return;
              final preset = ModelPreset()
                ..name = nameCtrl.text.trim()
                ..modelId = modelIdCtrl.text.trim()
                ..apiEndpoint = endpointCtrl.text.trim().isEmpty ? null : endpointCtrl.text.trim()
                ..createdAt = DateTime.now();
              ref.read(modelPresetRepositoryProvider).save(preset);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _PresetCard extends ConsumerWidget {
  final ModelPreset preset;
  const _PresetCard({required this.preset});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cs.primaryContainer,
          child: Icon(Icons.smart_toy_rounded, color: cs.onPrimaryContainer),
        ),
        title: Text(preset.name),
        subtitle: Text(preset.modelId),
        trailing: preset.apiEndpoint != null
            ? Chip(label: Text('Custom API', style: TextStyle(fontSize: 11, color: cs.primary)))
            : null,
        onLongPress: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Delete Preset?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                FilledButton(
                  onPressed: () {
                    ref.read(modelPresetRepositoryProvider).delete(preset.id);
                    Navigator.pop(context);
                  },
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
