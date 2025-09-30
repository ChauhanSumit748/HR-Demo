import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/Apis/Auth/AuthConnect.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:hr_demo/main.dart';
import 'package:isar/isar.dart';

class ProfileController extends GetxController {
  bool isLoading = false;
  late Stream<List<UserCollection>> currentUser;

  @override
  Future<void> onInit() async {
    currentUser = isar.userCollections
        .filter()
        .userEmailEqualTo(firebaseAuth.currentUser!.email.toString())
        .watch(fireImmediately: true);
    update();
    super.onInit();
  }

  changeToOrFromManagerRole(bool updatedRole) async {
    isLoading = true;
    update();
    await AuthConnect().updateUserApi(
        updatedUserData: {'userIsManager': updatedRole.toString()},
        shouldShowSnackBar: true);
    var user = await isar.userCollections
        .filter()
        .userFirstNameIsNotEmpty()
        .userEmailEqualTo(firebaseAuth.currentUser!.email.toString())
        .build()
        .findFirst();
    debugPrint('user | $user');
    debugPrint('user | ${user?.userUID}');
    debugPrint('currentUser user UID | ${firebaseAuth.currentUser?.uid}');
    if (user != null) {
      user.userIsManager = updatedRole;
      await isar.writeTxn(() async {
        await isar.userCollections.put(user);
      });
    }
    isLoading = false;
    update();
  }
}
