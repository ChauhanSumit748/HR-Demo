import 'package:isar/isar.dart';

part 'LeaveCollection.g.dart';

// flutter pub run build_runner build

@embedded
class LeaveStatus {
  String applied = 'applied';
  String approved = 'approved';
  String rejected = 'rejected';
}

@collection
class LeaveCollection {
  Id id = Isar.autoIncrement; // you can also use id = null to auto increment

  @Index(unique: true, replace: true)
  String leaveID;

  String myLeaveWorkLocation,
      myLeaveManagerUID,
      myLeaveType,
      myLeaveFromDate,
      myLeaveToDate,
      myLeaveNoOfDays,
      myLeaveReason,
      myLeaveStatus;



  LeaveCollection(
      {required this.leaveID,
        required this.myLeaveWorkLocation,
        required this.myLeaveManagerUID,
        required this.myLeaveType,
        required this.myLeaveFromDate,
        required this.myLeaveToDate,
        required this.myLeaveNoOfDays,
        required this.myLeaveReason,
        required this.myLeaveStatus,}); // Update the constructor
}
