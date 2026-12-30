import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:clarity_flutter/clarity_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:mommilk_user/Models/AppConfigModel.dart';
import 'package:mommilk_user/Models/UserModel.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/AuthenticationScreen.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Screens/Dashboard/MainDashBoard.dart';
import 'package:mommilk_user/Screens/SplashScreen/LogSplash.dart';
import 'package:mommilk_user/Screens/SplashScreen/SplashScreen.dart';
import 'package:mommilk_user/Screens/UpdateScreen/UpdateScreen.dart';
import 'package:mommilk_user/Services/FCMService.dart';
import 'package:mommilk_user/Utils/ApiService.dart';
import 'package:mommilk_user/Utils/DeepLinkService.dart';
import 'package:mommilk_user/Utils/KeyboardDismiss.dart';
import 'package:mommilk_user/Utils/NoInternetGate.dart';
import 'package:mommilk_user/Utils/UpdateChecker.dart';
import 'package:mommilk_user/Utils/translation.dart';
import 'package:mommilk_user/firebase_options.dart';
import 'package:mommilk_user/theme/app_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize FCM Service
  await FCMService.initialize();

  // Listen for shared product / seller links
  DeepLinkService.init();

  SharedPreferences pref = await SharedPreferences.getInstance();
  String? userKey = pref.getString("USERKEY");
  int lastBuildCheckVersion = pref.getInt("LAST-CHECK") ?? 0;

  final clarityConfig = ClarityConfig(
    projectId: "uznguw2qxf",
    logLevel: LogLevel
        .None, // Note: Use "LogLevel.Verbose" value while testing to debug initialization issues.
  );
  final info = await PackageInfo.fromPlatform();
  if (userKey != null) {
    print(userKey);
    user = UserModel.fromJson(jsonDecode(userKey));
  }

  // The app must start even if the config request fails (no internet, server
  // down, bad response). Otherwise it stays on the launch screen for ever.
  var app = MomsMilkApp(isLogIn: userKey != null);

  try {
    await ApiService.request(
      endpoint: "/getAppConfig",
      method: Api.GET,
      requiresAuth: false,
      onSuccess: (body) {
        AppConfig config = AppConfig.fromJson(body.data);
        int currentBuildNumber = int.parse(info.buildNumber);
        String status = getAppUpdateStatus(
          currentVersion: currentBuildNumber,
          config: config,
          lastCheckVersion: lastBuildCheckVersion,
        );

        if (status != "skip" && status != "updated") {
          app = MomsMilkApp(
            isLogIn: userKey != null,
            showUpdate: true,
            isForce: status == "force",
            latestBuildVerison: (Platform.isAndroid)
                ? config.currentBuildNoAndroid ?? 0
                : config.currentBuildNoIos ?? 0,
          );
        }
      },
      // Failures only skip the update check; nothing to show the user.
      onUnauthenticated: () {},
      onServerError: (_, __) {},
      onError: (_) {},
    );
  } catch (e) {
    debugPrint("App config check failed: $e");
  }

  runApp(ClarityWidget(app: app, clarityConfig: clarityConfig));
}

class MomsMilkApp extends StatelessWidget {
  final bool isLogIn;
  bool showUpdate;
  bool isForce;
  int latestBuildVerison;
  MomsMilkApp({
    super.key,
    required this.isLogIn,
    this.showUpdate = false,
    this.isForce = false,
    this.latestBuildVerison = 0,
  });

  @override
  Widget build(BuildContext context) {
    // Figma / iPhone X size, turned on its side in landscape.
    final screen = MediaQuery.sizeOf(context);
    final base = screen.width > screen.height
        ? const Size(812, 375)
        : const Size(375, 812);
    // On tablets, stop .w / .h / .sp from growing past this.
    const maxScale = 1.3;

    return ScreenUtilInit(
      designSize: Size(
        max(base.width, screen.width / maxScale),
        max(base.height, screen.height / maxScale),
      ),
      minTextAdapt: true,
      splitScreenMode: true,
      child: Builder(
        builder: (context) {
          return GetMaterialApp(
            theme: AppTheme.darkTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark, // Force dark them,
            debugShowCheckedModeBanner: false,
            navigatorObservers: [KeyboardDismissObserver()],
            // Large system fonts are honoured up to 1.3x so rows don't overflow.
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              // Global internet listener + "no connection" screen.
              child: NoInternetGate(
                child: KeyboardDismissOnTap(
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
            translations: AppTranslations(),

            locale: Locale('en'), // default language
            fallbackLocale: Locale('en'),
            home: (showUpdate)
                ? UpdateScreen(
                    isLogin: isLogIn,
                    isForce: isForce,
                    versionNumber: latestBuildVerison,
                  )
                : (isLogIn)
                ? MainDashboard()
                : SplashScreen(),
          );
        },
      ),
    );
  }
}
