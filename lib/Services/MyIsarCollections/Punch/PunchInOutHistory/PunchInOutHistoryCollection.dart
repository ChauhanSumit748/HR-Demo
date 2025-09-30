import 'package:isar/isar.dart';

part 'PunchInOutHistoryCollection.g.dart';

@Collection()
class PunchInOutHistoryCollection {
  Id id = Isar.autoIncrement; // You can also use id = null to auto-increment

  @Index(unique: true, replace: true)
  String punchInOutID;

  String clientIP;
  String punchTypeInOrOut;
  DateTime punchInOutTime;

  // Add these properties
  double latitude;
  double longitude;

  PunchInOutHistoryCollection({
    required this.punchInOutID,
    required this.clientIP,
    required this.punchTypeInOrOut,
    required this.punchInOutTime,
    required this.latitude,
    required this.longitude,
  });
}
