import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/isar_service.dart';
import '../models/model_preset.dart';

class ModelPresetRepository {
  final Isar _isar;
  ModelPresetRepository(this._isar);

  Stream<List<ModelPreset>> watchAll() {
    return _isar.modelPresets.where().watch(fireImmediately: true);
  }

  Future<void> save(ModelPreset preset) async {
    await _isar.writeTxn(() => _isar.modelPresets.put(preset));
  }

  Future<void> delete(Id id) async {
    await _isar.writeTxn(() => _isar.modelPresets.delete(id));
  }
}

final modelPresetRepositoryProvider = Provider<ModelPresetRepository>((ref) {
  return ModelPresetRepository(IsarService.instance.isar);
});

final modelPresetListProvider = StreamProvider<List<ModelPreset>>((ref) {
  return ref.watch(modelPresetRepositoryProvider).watchAll();
});
