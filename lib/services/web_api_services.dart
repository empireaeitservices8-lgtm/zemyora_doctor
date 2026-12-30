import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:zemyora_doctor/helpers/url_helpers.dart';
import 'package:zemyora_doctor/models/app_error_model.dart';
import 'package:zemyora_doctor/providers/_mixins.dart';
import 'package:zemyora_doctor/utils/extensions.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '_mixins_api.dart';

class WebAPIService with WebAPIMixin, MixinAPIProvider {
  /// Tracks the number of currently in-flight API requests across the app so a
  /// global centered loader can be displayed automatically for every API call.
  static final ValueNotifier<int> activeRequestCount = ValueNotifier<int>(0);

  static void _incrementRequests() {
    activeRequestCount.value = activeRequestCount.value + 1;
  }

  static void _decrementRequests() {
    final next = activeRequestCount.value - 1;
    activeRequestCount.value = next < 0 ? 0 : next;
  }

  WebAPIService._initialise()
      : _dio = Dio(BaseOptions(
            baseUrl: UrlHelpers.baseURL,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              "accept": "application/json",
              "Content-Type": "application/json",
            })) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.extra['silentLoader'] != true) {
            _incrementRequests();
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (response.requestOptions.extra['silentLoader'] != true) {
            _decrementRequests();
          }
          handler.next(response);
        },
        onError: (error, handler) {
          if (error.requestOptions.extra['silentLoader'] != true) {
            _decrementRequests();
          }
          handler.next(error);
        },
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final body = _formatJson(options.data);
            developer.log(
              'REQUEST [${options.method}] => ${options.uri}\n'
              'Headers: ${options.headers}\n'
              'Body: $body',
              name: 'API',
            );
            handler.next(options);
          },
          onResponse: (response, handler) {
            final body = _formatJson(response.data);
            developer.log(
              'RESPONSE [${response.statusCode}] => ${response.requestOptions.uri}\n'
              'Body: $body',
              name: 'API',
            );
            handler.next(response);
          },
          onError: (error, handler) {
            final body = _formatJson(error.response?.data);
            developer.log(
              'ERROR [${error.response?.statusCode}] => ${error.requestOptions.uri}\n'
              'Message: ${error.message}\n'
              'Body: $body',
              name: 'API',
              error: error,
            );
            handler.next(error);
          },
        ),
      );
    }
  }

  static String _formatJson(dynamic data) {
    if (data == null) return 'null';
    if (data is FormData) {
      final map = <String, dynamic>{
        'fields': {for (final e in data.fields) e.key: e.value},
        'files': [
          for (final f in data.files)
            '${f.key}: ${f.value.filename} (${f.value.length} bytes)'
        ],
      };
      return const JsonEncoder.withIndent('  ').convert(map);
    }
    try {
      return const JsonEncoder.withIndent('  ').convert(data);
    } catch (_) {
      return data.toString();
    }
  }

  factory WebAPIService() => WebAPIService._initialise();

  final Dio _dio;

  Dio get dio => _dio;

  Future<bool> initTokenToHeader({bool initToken = true}) =>
      getTokenFromSharedPref().then((token) {
        if (token?.isEmpty ?? true) {
          return true;
        }
        if (_dio.options.headers.containsKey('Authorization')) {
          _dio.options.headers.remove('Authorization');
        }
        if (initToken) {
          _dio.options.headers
              .putIfAbsent('Authorization', () => 'Bearer $token');
          debugPrint('Authorization==>${token!}');
        }
        return true;
      });

  ///initialize language code in header
  Future<bool> initLangPrefToHeader() =>
      getLanguageSharedPref().then((languageCode) async {
        if (_dio.options.headers.containsKey('lang')) {
          _dio.options.headers.remove('lang');
        }
        _dio.options.headers.putIfAbsent('lang', () => languageCode ?? 'en');
        return true;
      });

  /// Initializes the tenant code in the header.
  ///
  /// This function retrieves the tenant code from shared preferences and sets it
  /// in the Dio headers. If the 'tenant' header already exists, it is removed
  /// before setting the new tenant code.
  ///
  /// Returns a [Future] that completes with `true` when the tenant code is successfully set.
  Future<bool> initTenantPrefToHeader() =>
      getTenantCodeSharedPref().then((tenantCode) async {
        if (_dio.options.headers.containsKey('tenant')) {
          _dio.options.headers.remove('tenant');
        }
        _dio.options.headers.putIfAbsent('tenant', () => tenantCode ?? '0');
        return true;
      });

  /// Executes an API call and handles its response.
  ///
  /// This function performs the following steps:
  /// 1. Calls the provided API method.
  /// 2. Validates the response status and data.
  /// 3. Converts the response data using the provided converter function.
  /// 4. Calls the [onSuccess] callback if the response is successful.
  /// 5. Handles any errors using the [onDioError] function and calls the [onError] callback if provided.
  ///
  /// The function also supports refreshing the API call using the [functionToRefresh] parameter.
  ///
  /// - [methodToCall]: The API method to call, which returns a [Future] of [Response].
  /// - [converter]: A function to convert the response data.
  /// - [onError]: An optional callback for handling errors.
  /// - [onSuccess]: An optional callback for handling successful responses.
  /// - [functionToRefresh]: An optional function to refresh the API call.
  ///
  /// Returns a [Future] that completes with the converted response data.
  Future<T> executeAPI<T>({
    required Future<Response<dynamic>> methodToCall,
    required FutureOr<T> Function(
      Map<dynamic, dynamic> value,
    ) converter,
    Function(AppError msg)? onError,
    Function(T value)? onSuccess,
    Function? functionToRefresh,
  }) {
    return methodToCall
        .then(validateResStatusData)
        .then(converter)
        .then((value) {
      onSuccess?.call(value);
      return value;
    }).catchError((ex) {
      onDioError(ex, 'setRegistrationVerifyOTP',
          apiFunction: functionToRefresh);
      throw ex;
    }, test: (ex) => ex is DioException).handleAPIException(
      handleAPIException: handleAPIException,
      onShowError: (msg) {
        onError?.call(msg);
      },
    );
  }
}
