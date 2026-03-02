import 'package:isar/isar.dart';

part 'model_preset.g.dart';

@collection
class ModelPreset {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String name;

  late String modelId;
  String? apiEndpoint;
  String? defaultParamsJson;
  late DateTime createdAt;
}
