import 'dart:developer' as developer;

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:zemyora_doctor/config/app_config.dart';
import 'package:zemyora_doctor/l10n/app_localizations.dart';
import 'package:zemyora_doctor/services/firebase_notification_service.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';

import 'package:zemyora_doctor/utils/extensions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:provider/provider.dart';

import 'features/doctor/splashscreen/view/splashscreen.dart';
import 'providers/language_provider.dart';
import 'providers/theme_provider.dart';
import 'utils/interceptors.dart';
import 'utils/localization.dart';
import 'utils/routes.dart';
import 'utils/themes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    await FirebaseNotificationService.instance.initialize();
  } catch (e) {
    developer.log('Firebase initialization skipped/failed: $e', name: 'FCM');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => ThemeProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => LanguageProvider(),
        ),
      ],
      builder: (context, child) => ScreenUtilInit(
        designSize: Size(
          AppConfig.designWidth.toDouble(),
          AppConfig.designHeight.toDouble(),
        ),
        builder: (context, child) => AdaptiveTheme(
          initial: AdaptiveThemeMode.dark,
          light: appLightTheme,
          dark: appDarkTheme,
          builder: (theme, darkTheme) {
            return MaterialApp(
              navigatorKey: AppConfig.navKey,
              title: AppConfig.appName,
              themeMode: context.watch<ThemeProvider>().themeMode,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('en', ''),
                Locale('ja', ''),
              ],
              theme: themedForLocale(
                theme,
                context.watch<LanguageProvider>().locale,
              ),
              darkTheme: themedForLocale(
                darkTheme,
                context.watch<LanguageProvider>().locale,
              ),
              locale: context.watch<LanguageProvider>().locale,

              // initialRoute: LoginScreen.route,
              // initialRoute: BottomNavigationScreen.route,
              initialRoute: SplashScreen.routeName,
              onGenerateRoute: onAppGenerateRoute(),
              routes: appRoutes(),
              builder: (context, child) {
                LanguageProvider.initContext(context);
                Localization.init(context);

                if (kDebugMode) {
                  StackTrace.current.toString().log('', true);
                  child = AppStackInterceptorBuilder(child: child!);
                }
                return Stack(
                  children: [
                    child!,
                    ValueListenableBuilder<int>(
                      valueListenable: WebAPIService.activeRequestCount,
                      builder: (_, activeCount, __) {
                        if (activeCount <= 0) return const SizedBox.shrink();
                        return Positioned.fill(
                          child: AbsorbPointer(
                            absorbing: true,
                            child: ColoredBox(
                              color: Colors.black.withValues(alpha: 0.14),
                              child: Center(
                                child: Container(
                                  width: 64.w,
                                  height: 64.w,
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.12),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Color(0xFF395644),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
