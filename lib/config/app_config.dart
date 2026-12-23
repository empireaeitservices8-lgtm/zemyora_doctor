import 'package:flutter/material.dart';
import 'package:zemyora_doctor/utils/enums.dart';

class AppConfig {
  static const appName = "Zemyora Doctor";
  static const bundleId = "com.zemyora.doctor";
  static const designWidth = 390;
  static const designHeight = 844;

  static final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
  GlobalKey bottomNavigationKey = GlobalKey();
  static bool isDebugMode = true;

  static EnumBuildEnvironment server = EnumBuildEnvironment.dg;
}
