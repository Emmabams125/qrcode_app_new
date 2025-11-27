import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'controllers/auth_controllers.dart';
import 'services/app_pages.dart';
import 'services/route_names.dart';
import 'style/colours.dart';

void main() async {
  //  Ensure Flutter is initialized before async calls
  WidgetsFlutterBinding.ensureInitialized();

  //  Initialize Hive for local storage
  await Hive.initFlutter();
  await Hive.openBox('authBox');

  runApp(const MyApp());
}

/// Initial bindings to register all controllers at app startup
class InitBinding extends Bindings {
  @override
  void dependencies() {
    // Keep controllers alive for the entire session
    Get.put(AuthController(), permanent: true);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colours.primaryGreen),
      scaffoldBackgroundColor: Colours.backgroundWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colours.backgroundLightGrey,
        foregroundColor: Colours.textPrimaryLight,
      ),
      useMaterial3: true,
    );

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'QR-ATTENDANCE',
          initialBinding: InitBinding(), //  Binding added
          initialRoute: Routes.splashScreen, //  Entry route
          getPages: AppPages.routes, //  Route list
          themeMode: ThemeMode.system,
          theme: theme,
          darkTheme: theme.copyWith(
            scaffoldBackgroundColor: Colours.backgroundDark,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colours.backgroundDark,
              foregroundColor: Colours.backgroundLightGrey,
            ),
          ),
        );
      },
    );
  }
}
