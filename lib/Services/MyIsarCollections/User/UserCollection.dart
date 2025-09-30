import 'package:isar/isar.dart';

part 'UserCollection.g.dart';

@Collection()
class UserCollection {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String userUID, userEmail;

  String userFirstName,
      userMiddleName,
      userLastName,
      userMobileNumber,
      managerName,
      userBankName,
      userBankAccountNumber,
      userDepartment,
      userDesignation;

  final String tenantId, userCompanyCode, userEmployeeCode, userUAN;

  bool userIsManager;
  DateTime? userDateOfJoining;
  int leaveBalance;
  List<String> managerEmpCodeList;
  List<String> managingEmpsList;

  UserCollection(
      {required this.tenantId,
        required this.userEmail,
        required this.userCompanyCode,
        required this.userEmployeeCode,
        required this.userFirstName,
        required this.userUID,
        required this.userLastName,
        required this.userMobileNumber,
        required this.userMiddleName,
        required this.managerName,
        required this.userIsManager,
        required this.userBankName,
        required this.userBankAccountNumber,
        required this.userDateOfJoining,
        required this.userDepartment,
        required this.userDesignation,
        required this.userUAN,
        required this.leaveBalance,
        required this.managerEmpCodeList,
        required this.managingEmpsList});
}
