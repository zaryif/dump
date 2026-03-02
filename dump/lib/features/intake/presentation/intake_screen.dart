import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../features/dump/domain/dump_notifier.dart';
import '../../../features/lab/data/repositories/model_preset_repository.dart';

class IntakeScreen extends ConsumerStatefulWidget {
  const IntakeScreen({super.key});
  @override
  ConsumerState<IntakeScreen> createState() => _IntakeScreenState();
}

class _IntakeScreenState extends ConsumerState<IntakeScreen> {
  final _promptCtrl = TextEditingController();
  final _seedCtrl = TextEditingController();
  final _aspectCtrl = TextEditingController(text: '1:1');
  final _guidanceCtrl = TextEditingController(text: '7.5');
  String? _inputImagePath;
  String? _resultImagePath;
  String? _selectedModelId;
  bool _saving = false;

  Future<void> _pickImage(bool isInput) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery);
    if (xfile == null) return;
    setState(() {
      if (isInput) _inputImagePath = xfile.path;
      else _resultImagePath = xfile.path;
    });
  }

  Future<void> _save() async {
    if (_promptCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt is required')));
      return;
    }
    setState(() => _saving = true);
    final meta = {
      'seed': _seedCtrl.text,
      'aspect_ratio': _aspectCtrl.text,
      'guidance_scale': double.tryParse(_guidanceCtrl.text) ?? 7.5,
      'timestamp': DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(DateTime.now().toUtc()),
    };
    await ref.read(dumpNotifierProvider.notifier).createEntry(
      prompt: _promptCtrl.text.trim(),
      modelId: _selectedModelId ?? 'unknown',
      modelMetadataJson: meta.toString(),
      inputImagePath: _inputImagePath,
      resultImagePath: _resultImagePath,
    );
    setState(() { _saving = false; });
    _promptCtrl.clear();
    _seedCtrl.clear();
    setState(() { _inputImagePath = null; _resultImagePath = null; });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entry dumped ✓')));
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    _seedCtrl.dispose();
    _aspectCtrl.dispose();
    _guidanceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final presetsAsync = ref.watch(modelPresetListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Intake'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New Dump Entry', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            // Prompt
            TextField(
              controller: _promptCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Prompt *',
                hintText: 'Paste exact prompt used for generation...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            // Model selector
            presetsAsync.when(
              data: (presets) => DropdownButtonFormField<String>(
                value: _selectedModelId,
                decoration: const InputDecoration(labelText: 'Model', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Select model...')),
                  const DropdownMenuItem(value: 'midjourney_v6_1', child: Text('Midjourney v6.1')),
                  const DropdownMenuItem(value: 'dall_e_3', child: Text('DALL-E 3')),
                  const DropdownMenuItem(value: 'stable_diffusion_xl', child: Text('Stable Diffusion XL')),
                  ...presets.map((p) => DropdownMenuItem(value: p.modelId, child: Text(p.name))),
                ],
                onChanged: (v) => setState(() => _selectedModelId = v),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => const Text('Error loading models'),
            ),
            const SizedBox(height: 16),
            // Hyper-params row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _seedCtrl,
                    decoration: const InputDecoration(labelText: 'Seed', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _aspectCtrl,
                    decoration: const InputDecoration(labelText: 'Aspect Ratio', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _guidanceCtrl,
                    decoration: const InputDecoration(labelText: 'Guidance Scale', border: OutlineInputBorder()),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Image pickers
            Row(
              children: [
                Expanded(child: _ImagePickerCard(
                  label: 'Input / Reference',
                  path: _inputImagePath,
                  onTap: () => _pickImage(true),
                )),
                const SizedBox(width: 12),
                Expanded(child: _ImagePickerCard(
                  label: 'Result / Output',
                  path: _resultImagePath,
                  onTap: () => _pickImage(false),
                )),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.archive_rounded),
              label: const Text('Dump Entry'),
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePickerCard extends StatelessWidget {
  final String label;
  final String? path;
  final VoidCallback onTap;
  const _ImagePickerCard({required this.label, this.path, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outline),
          color: cs.surfaceVariant,
          image: path != null
              ? DecorationImage(image: FileImage(File(path!)), fit: BoxFit.cover)
              : null,
        ),
        child: path == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_rounded, color: cs.onSurfaceVariant, size: 32),
                  const SizedBox(height: 8),
                  Text(label, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                ],
              )
            : null,
      ),
    );
  }
}
