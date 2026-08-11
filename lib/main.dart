import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mcqanalysis/core/network/api_client.dart';
import 'package:mcqanalysis/routing/route_name.dart';
import 'package:mcqanalysis/routing/routes.dart';

import 'core/local_storage/user_status.dart';
import 'feature/firebase_notification_services.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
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

