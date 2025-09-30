import 'package:get/get.dart';

import '../../Services/Apis/Leave/LeaveConnect.dart';
import '../../Services/Apis/Work/MyWorklistConnect.dart';

class ManagerController extends GetxController {
  bool isLoading = true;

  @override
  Future<void> onInit() async {
    isLoading = true;
    update();
    MyWorklistConnect().getMyWorklistApi();
    LeaveConnect().getAllLeavesByUserApi();
    isLoading = false;
    update();
    super.onInit();
  }
}