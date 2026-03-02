import 'package:isar/isar.dart';

part 'dump_entry.g.dart';

@collection
class DumpEntry {
  Id id = Isar.autoIncrement;

  @Index()
  late String uuid;

  String? inputImagePath;
  String? inputImageUri;

  @Index(type: IndexType.value)
  late String prompt;

  String? resultImagePath;
  String? resultImageUri;

  late String modelId;
  late String modelMetadataJson; // JSON string of hyper-params

  @Index()
  late DateTime createdAt;

  bool syncedToCloud = false;
  bool emailedToLedger = false;
}
