import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mcqanalysis/core/network/dio_client.dart';
import 'package:mcqanalysis/routing/route_name.dart';
import 'package:mcqanalysis/routing/routes.dart';

import 'core/icons/material_icons_guard.dart';
import 'core/icons/svg_assets.dart';
import 'core/local_storage/hive_init.dart';
import 'core/local_storage/user_status.dart';
import 'feature/exam/services/connectivity_sync_service.dart';
import 'feature/firebase_messaging_background.dart';
import 'feature/firebase_notification_services.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MaterialIconsGuard.register();
  await SvgAssets.preload();
  await GetStorage.init();
  await HiveInit.init();
  DioClient.instance;
  Get.put(ConnectivitySyncService());
  await Get.find<ConnectivitySyncService>().init();

  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await FirebaseNotificationServices().initFCM();
  }

  final token = UserStatus.getAccessToken();

  final initialRoute =
  (token != null && token.trim().isNotEmpty)
      ? RouteNames.home
      : RouteNames.login;

  runApp(MyApp(initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp(this.initialRoute, {super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilPlusInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
      builder: (context,child){
        return GetMaterialApp(
          title: 'MCQ Analysis',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            iconTheme: const IconThemeData(),
            textTheme: GoogleFonts.poppinsTextTheme(
              Theme.of(context).textTheme,
            ),
          ),
          initialRoute: initialRoute,
          getPages: Routes.pages,
        );
      }
    );
  }
}
