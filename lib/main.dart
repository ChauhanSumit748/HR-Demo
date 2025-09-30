import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:hr_demo/Screens/BottomNavScreen.dart';
import 'package:hr_demo/Utils/Utils.dart';
import 'package:hr_demo/otherscreen/splashscreen.dart';
import 'package:isar/isar.dart';
import 'package:month_year_picker/month_year_picker.dart';
import 'package:sizer/sizer.dart';

import 'Controllers/BottomNavController.dart';
import 'Services/MyIsarCollections/User/UserCollection.dart';

final FirebaseAppCheck firebaseAppCheck = FirebaseAppCheck.instance; 
final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
final FirebaseAnalytics firebaseAnalytics = FirebaseAnalytics.instance;
final FirebaseStorage storage = FirebaseStorage.instance;
final navigatorKey = GlobalKey<NavigatorState>(debugLabel: 'navigatorKey');
late Isar isar;
late UserCollection currentUser;
final BottomNavController bottomNavController = BottomNavController();

/// Create a [AndroidNotificationChannel] for heads up notifications
late final AndroidNotificationChannel channel;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
bool isFlutterLocalNotificationsInitialized = false;

Future<void> main() async {
  await Utils().initRun();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) => GetMaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          MonthYearPickerLocalizations.delegate,
        ],
        title: 'Preeshe',
        theme: ThemeData(
                primaryColor: Colors.blue,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
                useMaterial3: true,
                scaffoldBackgroundColor: Color.fromARGB(255, 244, 245, 246),
                appBarTheme: const AppBarTheme(
                    color: Colors.blue, foregroundColor: Colors.white))
            .copyWith(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: <TargetPlatform, PageTransitionsBuilder>{
              TargetPlatform.android: ZoomPageTransitionsBuilder(),
            },
          ),
        ),
        home: firebaseAuth.currentUser == null
            ? const SplashScreen() // Display the SplashScreen initially
            : const BottomNavScreen(),
        builder: (context, widget) {
          Widget error = const Text('...rendering error...');
          if (widget is Scaffold || widget is Navigator) {
            error = Scaffold(body: Center(child: error));
          }
          ErrorWidget.builder = (errorDetails) => error;
          if (widget != null) return widget;
          throw ('widget is null');
        },
      ),
    );
  }
}
