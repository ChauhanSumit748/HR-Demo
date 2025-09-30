
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hr_demo/Screens/Attendance/AttendanceRegulariseScreen.dart';
import 'package:hr_demo/Screens/Auth/LoginScreen.dart';
import 'package:hr_demo/Screens/BottomNavScreen.dart';
import 'package:hr_demo/Services/Apis/Auth/AuthConnect.dart';
import 'package:hr_demo/Services/MyIsarCollections/Leave/LeaveCollection.dart';
import 'package:hr_demo/Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';
import 'package:hr_demo/Services/MyIsarCollections/Punch/PunchInOutHistory/PunchInOutHistoryCollection.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:hr_demo/main.dart';
import 'package:isar/isar.dart';
import 'package:num_to_words/num_to_words.dart';
import 'package:path_provider/path_provider.dart';

import '../Screens/HomeScreen.dart';
import '../Screens/Leave/ApplyLeaveScreen.dart';
import '../Screens/Manager/ManagerScreen.dart';
import '../Screens/Profile/ProfileScreen.dart';
import '../Screens/Salaryslip/MySalarySlipScreen.dart';
import '../Screens/TaskAssign/MyTask.dart';
import '../Screens/TaskAssign/TaskAssignScreen.dart';
import '../firebase_options.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  // await Firebase.initializeApp();

  debugPrint("Handling a background message: ${message.messageId}");
}

class Utils {
  static String apiUrl = 'https://app-n4ojc2uj3a-uc.a.run.app';
  static String apiUrl1 = 'https://getallusers-n4ojc2uj3a-uc.a.run.app/';
  static String apiUrl2 = 'https://applyleave-n4ojc2uj3a-uc.a.run.app/';
  static String apiUrl3 = 'https://getuserpunchinouthistory-n4ojc2uj3a-uc.a.run.app/';



  initRun() async {
    WidgetsFlutterBinding.ensureInitialized();
    print('Initializing Flutter Widgets');

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialization complete');
    await firebaseAnalytics.logAppOpen();
    print('Logged App Open with Firebase Analytics');

    await firebaseAppCheck.activate(
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.appAttest,
    );
    print('Firebase App Check activation complete');

    isar = await Isar.open(
      [
        UserCollectionSchema,
        LeaveCollectionSchema,
        MyWorkListCollectionSchema,
        PunchInOutHistoryCollectionSchema
      ],
      directory: !kIsWeb ? (await getApplicationSupportDirectory()).path : ' ',
    );
    print('Isar database initialized');
    try {
      await firebaseAuth.currentUser?.reload();
      print('Firebase user reloaded');

      await AuthConnect().getAllUsersApi(shouldShowSnackBar: false);
      print('All users API called successfully');

      print('INIT RUN');
    } catch (e) {
      await Utils().logOutUser();
      print('Error caught during initialization: $e');
    }

    firebaseMessaging.onTokenRefresh.listen((fcmToken) async {
      await AuthConnect().updateUserApi(
          updatedUserData: {'fcmToken': fcmToken}, shouldShowSnackBar: false);
      print('Firebase Token Refreshed: $fcmToken');
    }).onError((err) {
      print('Error during Firebase Token Refresh: $err');
    });

    NotificationSettings settings = await firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('User granted permission: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      if (!kIsWeb) {
        await setupFlutterNotifications();
      }
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        RemoteNotification? notification = message.notification;
        debugPrint('Got a message whilst in the foreground!');
        debugPrint('Message data: ${message.data}');
        debugPrint('notification : $notification');
        if (notification != null && message.notification?.android != null) {
          debugPrint('android : ${message.notification?.android}');
          showFlutterNotification(message);
          debugPrint('Message also contained a notification: $notification');
        }
      });
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);
    }
  }

  showSnackBar({required String message}) {
    // try {
    ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
      SnackBar(content: Text(message)),
    );
    // } catch (e) {
    //   debugPrint('showSnackBar catch | e | $e');
    // }
  }

  changeNavItemsAsPerRole() {
    isar.userCollections
        .filter()
        .userEmailEqualTo(firebaseAuth.currentUser!.email.toString())
        .watch(fireImmediately: true)
        .listen((users) {
      if (users.isNotEmpty) {
        bottomNavController.isLoading = true;
        bottomNavController.update();
        currentUser = users[0];
        debugPrint('users[0].userIsManager | ${users[0].userIsManager}');
        bottomNavController.widgetOptions = [
          {
            'bottomNavBarItem': {
              'icon': const Icon(Icons.home_outlined),
              'label': 'Home',
              'tooltip': 'Click to open home or dashboard screen'
            },
            'screenUI': const HomeScreen()
          },
          {
            'bottomNavBarItem': {
              'icon': const Icon(Icons.add_outlined),
              'label': 'Apply for leave',
              'tooltip': 'Click to apply for leave'
            },
            'screenUI': const ApplyLeaveScreen()
          },
          {
            'bottomNavBarItem': {
              'icon': const Icon(Icons.attach_money_outlined),
              'label': 'Salary Slip',
              'tooltip': 'Click to open salary slip screen'
            },
            'screenUI': const MySalarySlipScreen(),
          },
          {
            'bottomNavBarItem': {
              'icon': const Icon(Icons.file_present_outlined),
              'label': 'Attendance Regularise',
              'tooltip': 'Click to open Attendance Regularise'
            },
            'screenUI': const AttendanceRegulariseScreen(),
          },
          {
            'bottomNavBarItem': {
              'icon': const Icon(Icons.person_outline),
              'label': 'Profile',
              'tooltip': 'Click to open Profile'
            },
            'screenUI': const ProfileScreen(),
          },
        ];
        if (users[0].userIsManager) {
          bottomNavController.widgetOptions.insert(1, {
            'bottomNavBarItem': {
              'icon': const Icon(Icons.manage_accounts_outlined),
              'label': 'Manager',
              'tooltip': 'Click to open manager screen'
            },
            'screenUI':  ManagerScreen()
          });
        }

        if (bottomNavController.selectedIndex != 0 &&
            bottomNavController.selectedIndex < bottomNavController.widgetOptions.length) {
          bottomNavController.selectedIndex++;
        }

        bottomNavController.isLoading = false;
        bottomNavController.update();
      }
    });
  }


  runWhenLoginSignupDone() async {
    await AuthConnect().getAllUsersApi(shouldShowSnackBar: false);
    debugPrint('runWhenLoginSignupDone');
    await changeNavItemsAsPerRole();
    await Navigator.pushAndRemoveUntil(
      navigatorKey.currentContext!,
      MaterialPageRoute(
        builder: (context) => const BottomNavScreen(),
      ),
      (route) => false,
    );
  }

  getHeaders() async {
    // debugPrint('Headers being sent: ${await Utils().getHeaders()}');
    var user = await isar.userCollections
        .filter()
        .userFirstNameIsNotEmpty()
        .userEmailEqualTo(firebaseAuth.currentUser?.email ?? "")
        .build()
        .findFirst();

    return {
      'userUID': firebaseAuth.currentUser?.uid ?? "",
      'companyCode': 'P0001',
      'userEmployeeCode': user?.userEmployeeCode ?? "",
      'userCompanyCode': user?.userCompanyCode ?? "",
    };

  }

  Future<void> setupFlutterNotifications() async {
    if (isFlutterLocalNotificationsInitialized) {
      return;
    }
    channel = const AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      description:
          'This channel is used for important notifications.', // description
      importance: Importance.high,
    );

    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    /// Create an Android Notification Channel.
    ///
    /// We use this channel in the `AndroidManifest.xml` file to override the
    /// default FCM channel to enable heads up notifications.
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    /// Update the iOS foreground notification presentation options to allow
    /// heads up notifications.
    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    isFlutterLocalNotificationsInitialized = true;
  }

  Future<void> showFlutterNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    if (notification != null && android != null && !kIsWeb) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.high,
            icon: 'launch_background',
          ),
        ),
      );
    }
  }

  logOutUser() async {
    try {
      await firebaseAuth.signOut();
      await isar.writeTxn(() async {
        await isar.clear();
      });
      await Navigator.pushAndRemoveUntil(
        navigatorKey.currentContext!,
        MaterialPageRoute(
          builder: (context) =>  LoginScreen(),
        ),
        (route) => false,
      );
      Utils().showSnackBar(message: 'Logout is done!');
    } catch (e) {
      debugPrint('Logout catch | $e');
    }
  }

  String convertDoubleToWords(double amount) {
    final intPart = amount.truncate();
    final fracPart = ((amount - intPart) * 100).truncate();

    final intPartWords = intPart.toWords();
    final fracPartWords = fracPart.toWords();

    // Combine the integer and fractional parts with "and" in between
    return '$intPartWords rupees and $fracPartWords paisa';
  }
}

// {
//   'bottomNavBarItem': {
//     'icon': const Icon(Icons.task_sharp),
//     'label': 'My Task',
//     'tooltip': 'Click to view My Task'
//   },
//   'screenUI': MyTaskScreen(employeeName: currentUser.userFirstName,),
// },
// if (users[0].userIsManager) {
//   bottomNavController.widgetOptions.insert(1, {
//     'bottomNavBarItem': {
//       'icon': const Icon(Icons.assignment_outlined),
//       'label': 'Task Assign',
//       'tooltip': 'Click to open Task Assign screen',
//     },
//     'screenUI':  const TaskAssignScreen(),
//   });
// }