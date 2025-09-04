import 'package:cat_show_prep/screens/onboarding/onboarding_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/database_provider.dart';
import 'providers/onboarding_provider.dart';
import 'router/app_router.dart';
import 'providers/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SharedPreferences
  try {
    await SharedPreferences.getInstance();
    debugPrint('SharedPreferences initialized successfully');
  } catch (e) {
    debugPrint('Error initializing SharedPreferences: $e');
  }

  // Initialize local notifications (iOS/macOS)
  try {
    await NotificationService().initialize();
    debugPrint('Notifications initialized successfully');
  } catch (e) {
    debugPrint('Error initializing notifications: $e');
  }
  
  // Set system UI overlay style for iOS
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
    ),
  );
  
  runApp(const CatShowPrepApp());
}

class CatShowPrepApp extends StatefulWidget {
  const CatShowPrepApp({super.key});

  @override
  State<CatShowPrepApp> createState() => _CatShowPrepAppState();
}

class _CatShowPrepAppState extends State<CatShowPrepApp> {
  final AppRouter _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => DatabaseProvider()..initialize(),
        ),
        ChangeNotifierProvider(
          create: (context) => OnboardingProvider(),
        ),
      ],
      child: Consumer2<DatabaseProvider, OnboardingProvider>(
        builder: (context, databaseProvider, onboardingProvider, child) {
          // Show loading while providers are initializing
          if (!databaseProvider.isInitialized || onboardingProvider.isLoading) {
            return const CupertinoApp(
              home: CupertinoPageScaffold(
                backgroundColor: CupertinoColors.black,
                child: Center(
                  child: CupertinoActivityIndicator(
                    color: CupertinoColors.activeBlue,
                  ),
                ),
              ),
            );
          }

          // Show onboarding only if it hasn't been completed
          if (!onboardingProvider.isOnboardingCompleted) {
            return CupertinoApp(
              title: 'Cat Show Prep',
              theme: const CupertinoThemeData(
                primaryColor: CupertinoColors.activeBlue,
                scaffoldBackgroundColor: CupertinoColors.black,
                barBackgroundColor: CupertinoColors.black,
                brightness: Brightness.dark,
                textTheme: CupertinoTextThemeData(
                  primaryColor: CupertinoColors.white,
                  textStyle: TextStyle(
                    color: CupertinoColors.white,
                  ),
                  navTitleTextStyle: TextStyle(
                    color: CupertinoColors.white,
                  ),
                  navLargeTitleTextStyle: TextStyle(
                    color: CupertinoColors.white,
                  ),
                  navActionTextStyle: TextStyle(
                    color: CupertinoColors.activeBlue,
                  ),
                ),
              ),
              home: OnboardingScreen(
                onComplete: () => onboardingProvider.completeOnboarding(),
              ),
              debugShowCheckedModeBanner: false,
            );
          }

          // Show main app with router
          return CupertinoApp.router(
            title: 'Cat Show Prep',
            theme: const CupertinoThemeData(
              primaryColor: CupertinoColors.activeBlue,
              scaffoldBackgroundColor: CupertinoColors.black,
              barBackgroundColor: CupertinoColors.black,
              brightness: Brightness.dark,
              textTheme: CupertinoTextThemeData(
                primaryColor: CupertinoColors.white,
                textStyle: TextStyle(
                  color: CupertinoColors.white,
                ),
                navTitleTextStyle: TextStyle(
                  color: CupertinoColors.white,
                ),
                navLargeTitleTextStyle: TextStyle(
                  color: CupertinoColors.white,
                ),
                navActionTextStyle: TextStyle(
                  color: CupertinoColors.activeBlue,
                ),
              ),
            ),
            routerConfig: _appRouter.config(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}


