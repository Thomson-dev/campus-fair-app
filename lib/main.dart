import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'bindings/app_binding.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Must be registered before runApp so the background isolate can find it
  FirebaseMessaging.onBackgroundMessage(fcmBackgroundHandler);
  FlutterNativeSplash.preserve(widgetsBinding: WidgetsBinding.instance);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const CampusFairApp()); 
}

class CampusFairApp extends StatelessWidget {
  const CampusFairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Campus Fair',
      debugShowCheckedModeBanner: false,
      initialBinding: AppBinding(),
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
