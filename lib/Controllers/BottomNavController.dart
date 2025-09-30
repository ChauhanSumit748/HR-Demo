import 'package:get/get.dart';
import 'package:hr_demo/Utils/Utils.dart';

class BottomNavController extends GetxController {
  int selectedIndex = 0;
  late List<Map<String, dynamic>> widgetOptions = [];
  bool isLoading = true;

  @override
  Future<void> onInit() async {
    await Utils().changeNavItemsAsPerRole();
    super.onInit();
  }

  changeSelectedIndex(int index) {
    Future.delayed(
      const Duration(seconds: 0),
      () {
        selectedIndex = index;
        update();
      },
    );
  }
}
