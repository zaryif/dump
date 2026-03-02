import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/isar_service.dart';
import '../models/dump_entry.dart';

class DumpRepository {
  final Isar _isar;
  DumpRepository(this._isar);

  Stream<List<DumpEntry>> watchAll() {
    return _isar.dumpEntrys.where().sortByCreatedAtDesc().watch(fireImmediately: true);
  }

  Future<List<DumpEntry>> search(String query) async {
    return _isar.dumpEntrys
        .filter()
        .promptContains(query, caseSensitive: false)
        .findAll();
  }

  Future<void> save(DumpEntry entry) async {
    await _isar.writeTxn(() => _isar.dumpEntrys.put(entry));
  }

  Future<void> delete(Id id) async {
    await _isar.writeTxn(() => _isar.dumpEntrys.delete(id));
  }

  Future<List<DumpEntry>> getUnsynced() async {
    return _isar.dumpEntrys.filter().syncedToCloudEqualTo(false).findAll();
  }

  Future<List<DumpEntry>> getUnmailed() async {
    return _isar.dumpEntrys.filter().emailedToLedgerEqualTo(false).findAll();
  }

  Future<void> markSynced(Id id) async {
    final entry = await _isar.dumpEntrys.get(id);
    if (entry != null) {
      entry.syncedToCloud = true;
      await _isar.writeTxn(() => _isar.dumpEntrys.put(entry));
    }
  }

  Future<void> markEmailed(Id id) async {
    final entry = await _isar.dumpEntrys.get(id);
    if (entry != null) {
      entry.emailedToLedger = true;
      await _isar.writeTxn(() => _isar.dumpEntrys.put(entry));
    }
  }
}

final dumpRepositoryProvider = Provider<DumpRepository>((ref) {
  return DumpRepository(IsarService.instance.isar);
});
