import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/dump_entry.dart';
import '../data/repositories/dump_repository.dart';

final dumpListProvider = StreamProvider<List<DumpEntry>>((ref) {
  return ref.watch(dumpRepositoryProvider).watchAll();
});

final dumpSearchProvider = FutureProvider.family<List<DumpEntry>, String>((ref, query) {
  return ref.watch(dumpRepositoryProvider).search(query);
});

class DumpNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> createEntry({
    required String prompt,
    required String modelId,
    required String modelMetadataJson,
    String? inputImagePath,
    String? resultImagePath,
  }) async {
    final entry = DumpEntry()
      ..uuid = const Uuid().v4()
      ..prompt = prompt
      ..modelId = modelId
      ..modelMetadataJson = modelMetadataJson
      ..inputImagePath = inputImagePath
      ..resultImagePath = resultImagePath
      ..createdAt = DateTime.now()
      ..syncedToCloud = false
      ..emailedToLedger = false;

    await ref.read(dumpRepositoryProvider).save(entry);
  }

  Future<void> deleteEntry(int id) async {
    await ref.read(dumpRepositoryProvider).delete(id);
  }
}

final dumpNotifierProvider = NotifierProvider<DumpNotifier, void>(DumpNotifier.new);
