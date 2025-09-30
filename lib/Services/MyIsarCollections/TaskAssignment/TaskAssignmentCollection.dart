import 'package:isar/isar.dart';

part 'TaskAssignmentCollection.g.dart';

@Collection()
class TaskAssignment {
  Id id = Isar.autoIncrement;

  String project;
  String taskDescription;
  DateTime? startDate;
  DateTime? endDate;
  DateTime? taskStartTime;
  DateTime? taskEndTime;
  int? timeSpentInMinutes;
  String assignedEmployee;
  String taskStatus;
  String employeeUpdate;

  TaskAssignment({
    required this.project,
    required this.taskDescription,
    required this.startDate,
    required this.endDate,
    required this.taskStartTime,
    required this.taskEndTime,
    required this.timeSpentInMinutes,
    required this.assignedEmployee,
    required this.taskStatus,
    required this.employeeUpdate,
  });
}
