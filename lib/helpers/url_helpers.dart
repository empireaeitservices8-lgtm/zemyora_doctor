import 'package:zemyora_doctor/config/app_config.dart';
import 'package:zemyora_doctor/utils/enums.dart';

class UrlHelpers {
  static EnumBuildEnvironment get server => AppConfig.server;

  static String get baseURL {
    switch (server) {
      case EnumBuildEnvironment.live:
        return 'https://zemyoradoctor.pythonanywhere.com/api';
      case EnumBuildEnvironment.uat:
        return 'https://zemyoradoctor.pythonanywhere.com/api';
      case EnumBuildEnvironment.dg:
        return 'https://zemyoradoctor.pythonanywhere.com/api';
    }
  }

  static String get key {
    switch (server) {
      case EnumBuildEnvironment.live:
        return '';
      case EnumBuildEnvironment.uat:
        return '';
      case EnumBuildEnvironment.dg:
        return '';
    }
  }

  static String get baseUrlApi {
    switch (server) {
      case EnumBuildEnvironment.live:
        return 'https://zemyoradoctor.pythonanywhere.com/api';
      case EnumBuildEnvironment.uat:
        return 'https://zemyoradoctor.pythonanywhere.com/api';
      case EnumBuildEnvironment.dg:
        return 'https://zemyoradoctor.pythonanywhere.com/api';
    }
  }
}
