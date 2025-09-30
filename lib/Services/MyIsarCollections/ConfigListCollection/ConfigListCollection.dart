import 'package:isar/isar.dart';

part 'ConfigListCollection.g.dart';

@Collection()
class ConfigCollection {
  late Id id; // Use 'Id' for the 'id' property

  late bool isPunched;

  ConfigCollection({required this.isPunched});
}
