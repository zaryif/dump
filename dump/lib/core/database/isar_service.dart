import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/dump/data/models/dump_entry.dart';
import '../../features/lab/data/models/model_preset.dart';

class IsarService {
  IsarService._();
  static final instance = IsarService._();

  late Isar _isar;
  Isar get isar => _isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [DumpEntrySchema, ModelPresetSchema],
      directory: dir.path,
    );
  }
}
