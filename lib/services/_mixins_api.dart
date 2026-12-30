import 'package:zemyora_doctor/config/app_config.dart';
import 'package:zemyora_doctor/utils/connection_failed_screen.dart';
import 'package:zemyora_doctor/utils/extensions.dart';
import 'package:flutter/widgets.dart';

import '/utils/exceptions.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/utils/sp_keys.dart' as sp_keys;

mixin WebAPIMixin {
  /// Returns the token from Shared Preference
  /// Token is saved as key pair of [keyToken]
  /// Throws exception in case of any error
  Future<String?> getTokenFromSharedPref() => SharedPreferences.getInstance()
      .then<String?>((sp) => sp.getString(sp_keys.keyToken));

  /// Returns opted language code from Shared Preference
  /// Token is saved as key pair of [keyLanguageCode]
  /// Throws exception in case of any error
  Future<String?> getLanguageSharedPref() {
    return SharedPreferences.getInstance().then<String?>(
      (sp) => sp.getString(sp_keys.keyLanguageCode),
    );
  }

  /// Returns opted Tenant code from Shared Preference
  /// Token is saved as key pair of [keyTenantCode]
  /// Throws exception in case of any error
  Future<String?> getTenantCodeSharedPref() {
    return SharedPreferences.getInstance().then<String?>(
      (sp) => sp.getString(sp_keys.keyTenantCode),
    );
  }

  /// Handle the dio error in call
  void onDioError(DioException error, String apiName,
      { Function? apiFunction}) {
    String? msg;
    switch (error.type) {
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.unknown:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
        msg = "Please check your internet connection and try again";
        if (!Navigator.of(AppConfig.navKey.currentState!.context)
            .isCurrentRoute(ConnectionFailedScreen.routeName)) {
          Navigator.pushNamed(
            AppConfig.navKey.currentState!.context,
            ConnectionFailedScreen.routeName,
            arguments: ConnectionFailedScreenParams(
              failedAPI: apiFunction,
              autoRetry: true,
            ),
          );
        }
        break;
      case DioExceptionType.badResponse:
        final responseData = error.response?.data;
        if (responseData == null) {
          throw APIException(
            enumProperty: EnumAPIExceptions.httpStatusError,
            message: 'Something went wrong. Please try again.',
            otherData: [error.error],
          );
        }

        if (responseData is Map) {
          final Map data = responseData;
          if (data.containsKey('Message')) {
            if (data['Message'] == 'Unauthenticated') {
              throw APIException(
                enumProperty: EnumAPIExceptions.dataSuccessFalse,
                message: 'Token expired',
              );
            }

            throw APIException(
              enumProperty: EnumAPIExceptions.dataSuccessFalse,
              message: _extractValueMessage(data['Message']),
              data: error.response,
            );
          }

          if (data.containsKey('StatusDesc')) {
            if ([
              "invalid session",
              "invalid session.",
              "not a valid session",
              "not a valid session.",
            ].contains(data["StatusDesc"]?.toString().toLowerCase())) {
              throw APIException(
                enumProperty: EnumAPIExceptions.invalidToken,
                message: data['StatusDesc'].toString(),
                data: error.response,
              );
            }
          }

          if (data.containsKey('detail')) {
            throw APIException(
              enumProperty: EnumAPIExceptions.dataSuccessFalse,
              message: _extractValueMessage(data['detail']),
              data: error.response,
            );
          }

          if (data.containsKey('error')) {
            throw APIException(
              enumProperty: EnumAPIExceptions.dataSuccessFalse,
              message: _extractValueMessage(data['error']),
              data: error.response,
            );
          }

          if (data.containsKey('message')) {
            final messageText = _extractValueMessage(data['message']);
            if (messageText == 'Unauthenticated') {
              throw APIException(
                enumProperty: EnumAPIExceptions.invalidToken,
                message: 'Token expired',
                data: error.response,
              );
            }

            throw APIException(
              enumProperty: EnumAPIExceptions.dataSuccessFalse,
              message: messageText,
              data: error.response,
            );
          }

          if (data.containsKey('non_field_errors')) {
            throw APIException(
              enumProperty: EnumAPIExceptions.dataSuccessFalse,
              message: _extractValueMessage(data['non_field_errors']),
              data: error.response,
            );
          }

          // Fallback: extract first validation error message from map values
          for (final value in data.values) {
            final extracted = _extractValueMessage(value);
            if (extracted.isNotEmpty) {
              throw APIException(
                enumProperty: EnumAPIExceptions.dataSuccessFalse,
                message: extracted,
                data: error.response,
              );
            }
          }
        } else if (responseData is List && responseData.isNotEmpty) {
          final extracted = _extractValueMessage(responseData);
          if (extracted.isNotEmpty) {
            throw APIException(
              enumProperty: EnumAPIExceptions.dataSuccessFalse,
              message: extracted,
              data: error.response,
            );
          }
        } else if (responseData is String && responseData.trim().isNotEmpty) {
          final trimmed = responseData.trim();
          final lower = trimmed.toLowerCase();
          String cleanMessage;
          if (lower.contains('unique constraint failed') &&
              lower.contains('email')) {
            cleanMessage = 'This email is already registered.';
          } else if (lower.contains('unique constraint failed') &&
              lower.contains('phone')) {
            cleanMessage = 'This phone number is already registered.';
          } else if (trimmed.startsWith('<!DOCTYPE') ||
              trimmed.startsWith('<html') ||
              trimmed.contains('Traceback (most recent call last)') ||
              trimmed.contains('File "/') ||
              trimmed.length > 200) {
            cleanMessage = 'Server error. Please try again.';
          } else {
            cleanMessage = trimmed;
          }
          throw APIException(
            enumProperty: EnumAPIExceptions.dataSuccessFalse,
            message: cleanMessage,
            data: error.response,
          );
        }

        break;
      case DioExceptionType.cancel:
        msg = "The request has been cancelled.";
        break;

      case DioExceptionType.badCertificate:
        break;
    }
    throw APIException(
      enumProperty: EnumAPIExceptions.httpStatusError,
      message: msg ?? 'Something went wrong. Please try again.',
      otherData: [error.response?.data],
    );
  }

  String _extractValueMessage(dynamic value) {
    if (value == null) return '';
    if (value is String) return value.trim();
    if (value is List) {
      for (final item in value) {
        final text = _extractValueMessage(item);
        if (text.isNotEmpty) return text;
      }
      return '';
    }
    if (value is Map) {
      for (final preferredKey in ['message', 'Message', 'detail', 'error']) {
        if (value.containsKey(preferredKey)) {
          final text = _extractValueMessage(value[preferredKey]);
          if (text.isNotEmpty) return text;
        }
      }
      for (final entry in value.entries) {
        if (entry.key == 'code' || entry.key == 'request_id') continue;
        final text = _extractValueMessage(entry.value);
        if (text.isNotEmpty) return text;
      }
      return '';
    }
    return value.toString().trim();
  }

  Future<Map> validateResStatusData(Response<dynamic> response) async {
    if (response.data == null) {
      throw APIException(
          enumProperty: EnumAPIExceptions.apiResultEmpty,
          message: "The response is empty from server");
    }

    if (response.data is! Map) {
      throw APIException(
          enumProperty: EnumAPIExceptions.invalidResultType,
          message: "Invalid result type from API response");
    }

    final Map data = response.data;

    if (data.containsKey("status")) {
      if (data["status"]?.toString() == "500") {
        String? msg = "API response error from server";
        if (data.containsKey("message") &&
            (data["message"]?.toString().isNotEmpty ?? false)) {
          msg = data["message"];
        }
        throw APIException(
            enumProperty: EnumAPIExceptions.dataSuccessFalse,
            message: msg ?? '');
      }

      if (data["status"]?.toString() == "422") {
        String? msg = "Validation Error";
        if (data.containsKey("message") &&
            (data["message"]?.toString().isNotEmpty ?? false)) {
          msg = data["message"];
        }
        throw APIException(
            enumProperty: EnumAPIExceptions.dataSuccessFalse,
            message: msg ?? '');
      }
    }

    //Navigating back from Connection failed screen if showing on 
    if (Navigator.of(AppConfig.navKey.currentState!.context)
        .isCurrentRoute(ConnectionFailedScreen.routeName)) {
      Navigator.pop(AppConfig.navKey.currentState!.context);
    }

    return data;
  }
}
