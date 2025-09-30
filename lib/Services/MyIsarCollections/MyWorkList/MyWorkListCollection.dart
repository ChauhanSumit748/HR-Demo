import 'package:isar/isar.dart';

part 'MyWorkListCollection.g.dart';

// flutter pub run build_runner build
@collection
class MyWorkListCollection {
  Id id = Isar.autoIncrement; // you can also use id = null to auto increment

  @Index(unique: true, replace: true)
  String myWorkListID, workID;

  String screenID, screenName, approvalEmpId, dateInserted, myWorkCreatedBy;
  bool? isRejected;

  MyWorkListCollection(
      {required this.myWorkListID,
      required this.approvalEmpId,
      required this.dateInserted,
      required this.workID,
      required this.screenName,
      required this.screenID,
      required this.myWorkCreatedBy});
}
