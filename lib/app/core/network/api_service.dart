import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:alice/alice.dart';
import 'package:alice/model/alice_configuration.dart';
import 'package:alice_dio/alice_dio_adapter.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response, FormData;
import 'package:thefatmoney/app/utils/tracing/user_tracing_screens_name.dart';

import '../../../di/di.dart';
import '../../../main.dart';
import '../../modules/auth/view/auth_view.dart';
import '../../modules/flightMode/view/no_internet_view.dart';
import '../../utils/common_widgets/loader.dart';
import '../../utils/storage/prefs_key.dart';
import '../../utils/tracing/user_tracing.dart';
import 'app_url.dart';

class ApiService {
  static void _logCurl({
    required String url,
    required String method,
    Map<String, dynamic>? headers,
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) {
    try {
      String curl = "curl --location --request $method '$url'";

      headers?.forEach((key, value) {
        curl += " \\\n--header '$key: $value'";
      });

      if (queryParameters != null && queryParameters.isNotEmpty) {
        String queryString =
            queryParameters.entries.map((e) => "${e.key}=${e.value}").join("&");
        if (url.contains("?")) {
          curl = curl.replaceFirst("'$url'", "'$url&$queryString'");
        } else {
          curl = curl.replaceFirst("'$url'", "'$url?$queryString'");
        }
      }

      if (data != null) {
        if (data is FormData) {
          for (var field in data.fields) {
            curl += " \\\n--form '${field.key}=${field.value}'";
          }
          for (var file in data.files) {
            String fileName = file.value.filename ?? "file";
            curl += " \\\n--form '${file.key}=@\"$fileName\"'";
          }
        } else if (data is Map || data is List) {
          curl += " \\\n--data-raw '${jsonEncode(data)}'";
        } else {
          curl += " \\\n--data-raw '$data'";
        }
      }

      debugPrint(
          "------------------------- CURL REQUEST -------------------------");
      debugPrint(curl);
      debugPrint(
          "----------------------------------------------------------------");
    } catch (e) {
      debugPrint("Error generating curl: $e");
    }
  }

  static final _options = BaseOptions(
    baseUrl: AppUrl.baseUrl,
    connectTimeout: AppUrl.connectionTimeout,
    receiveTimeout: AppUrl.receiveTimeout,
    responseType: ResponseType.json,
    //headers: 'Content-type': 'application/json',
  );

  /// Create Alice instance
  static Alice alice = Alice(
      configuration: AliceConfiguration(
    navigatorKey: navigatorKey,
    showNotification: false,
    showInspectorOnShake: false,
  ));

  /// Create Alice Dio Adapter
  static AliceDioAdapter aliceDioAdapter = AliceDioAdapter();

  // dio instance
  static final Dio _dio = Dio(_options)..interceptors.add(LogInterceptor());

  static void initAlice() {
    alice.addAdapter(aliceDioAdapter);
    _dio.interceptors.add(aliceDioAdapter);
  }

  static Map<String, dynamic> buildHeader() {
    var token = box.read(PrefsKey.userToken);
    var tenantId = box.read(PrefsKey.tenantId);
    print("jhsavdhgadva   $tenantId");
    //    'TenantId': tenantId.toString()

    Map<String, String> headers = {};

    if (token != null || token.toString().isNotEmpty) {
      headers = {
        'Content-Type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
    } else {
      headers = {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      };
    }
    log("This is my Authorization Token ========> $token");
    return headers;
  }

  // GET request
  static Future<Response> get(String url,
      {Map<String, dynamic>? queryParameters,
      Options? options,
      CancelToken? cancelToken,
      ProgressCallback? onReceiveProgress,
      bool quiet = false,
      bool isAuthRequest = false,
      bool isLoanRequest = false,
      bool isDigioRequest = false,
      bool withoutHeader = false,
      bool isUtilityRequest = false,
      bool isTradingRequest = false,
      bool isSyncEmailRequest = false,
      bool isWalletRequest = false,
      Map<String, dynamic>? customheaders}) async {
    // if (!quiet) {
    //   customLoader.showLoader();
    // }
    final headerData = customheaders ?? buildHeader();
    print("dsfdsfsfhjs $headerData");
    try {
      final Response response = await _dio.get(
        "${isAuthRequest ? AppUrl.authBaseUrl : isLoanRequest ? AppUrl.baseUrlLoan : isDigioRequest ? AppUrl.baseUrlDigio : isUtilityRequest ? AppUrl.utilityBaseUrl : isTradingRequest ? AppUrl.tradingBaseUrl : isSyncEmailRequest ? AppUrl.syncEmailBaseUrl : isWalletRequest ? AppUrl.walletBaseUrl : AppUrl.baseUrl}$url",
        queryParameters: queryParameters,
        options: Options(
          headers: withoutHeader ? null : headerData,
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      if (box.read(PrefsKey.userToken) == null || response.statusCode == 401) {
        await clearBoxData();
        locator<UserTracing>()
            .trace("", ScreensTracing.loginScreen, "User Token Expired");
        Get.offAll(
          () => AuthView(isLogin: true),
        );
      }
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      // if (!quiet) customLoader.stopLoader();
      print("Response Status Code: ${response.realUri}");
      return response;
    } on DioException catch (dioError) {
      if (dioError.error is SocketException) {
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", ScreensTracing.noInternetScreen, "Network Problem");

        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              Get.back(); // Pop NoInternetView
              try {
                await get(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  quiet: quiet,
                  isAuthRequest: isAuthRequest,
                  isLoanRequest: isLoanRequest,
                  isDigioRequest: isDigioRequest,
                  withoutHeader: withoutHeader,
                  isUtilityRequest: isUtilityRequest,
                  isTradingRequest: isTradingRequest,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      }

      // handle other DioExceptions (e.g. 500s)
      debugPrint("Something went wrong: ${dioError.message}");
      rethrow;
    } catch (e) {
      // if (!quiet) customLoader.stopLoader();
      rethrow;
    }
  }

  // PATCH request
  static Future<Response> patch(
    String url, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    bool quiet = false,
    bool isAuthRequest = false,
    bool isLoanRequest = false,
    bool isDigioRequest = false,
    bool isUtilityRequest = false,
    bool isTradingRequest = false,
    bool withoutHeader = false,
    bool isPaymentRequest = false,
  }) async {
    if (!quiet) {
      customLoader.showLoader();
    }
    final headerData = buildHeader();
    print("dsfdsfsfhjs $headerData");
    try {
      final Response response = await _dio.patch(
        "${isAuthRequest ? AppUrl.authBaseUrl : isLoanRequest ? AppUrl.baseUrlLoan : isDigioRequest ? AppUrl.baseUrlDigio : isUtilityRequest ? AppUrl.utilityBaseUrl : isTradingRequest ? AppUrl.tradingBaseUrl : isPaymentRequest ? AppUrl.paymentBaseUrl : AppUrl.baseUrl}$url",
        data: jsonEncode(data ?? {}),
        queryParameters: queryParameters,
        options: Options(
          headers: withoutHeader ? null : headerData,
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      if (box.read(PrefsKey.userToken) == null || response.statusCode == 401) {
        await clearBoxData();
        locator<UserTracing>()
            .trace("", ScreensTracing.loginScreen, "User Token Expired");
        Get.offAll(
          () => AuthView(isLogin: true),
        );
      }
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      if (!quiet) customLoader.stopLoader();
      return response;
    } on DioException catch (dioError) {
      if (dioError.error is SocketException) {
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", ScreensTracing.noInternetScreen, "Network Problem");

        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              Get.back(); // Pop NoInternetView
              try {
                await patch(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  quiet: quiet,
                  isAuthRequest: isAuthRequest,
                  isLoanRequest: isLoanRequest,
                  isDigioRequest: isDigioRequest,
                  withoutHeader: withoutHeader,
                  isUtilityRequest: isUtilityRequest,
                  isTradingRequest: isTradingRequest,
                  isPaymentRequest: isPaymentRequest,
                  data: data,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      } // handle other DioExceptions (e.g. 500s)
      debugPrint("Something went wrong: ${dioError.message}");
      rethrow;
    } catch (e) {
      if (!quiet) customLoader.stopLoader();
      rethrow;
    }
  }

  // BASELESS GET request
  static Future<Response> baseLessGet(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    bool isLoading = true,
    bool withoutHeader = true,
  }) async {
    if (isLoading) {
      customLoader.showLoader();
    }
    final headerData = buildHeader();
    print("headerData>> $headerData");
    try {
      final Response response = await _dio.get(
        url,
        queryParameters: queryParameters,
        options: Options(
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      if ((box.read(PrefsKey.userToken) == null && !withoutHeader) ||
          response.statusCode == 401) {
        await clearBoxData();
        locator<UserTracing>()
            .trace("", ScreensTracing.loginScreen, "User Token Expired");
        Get.offAll(
          () => AuthView(isLogin: true),
        );
      }
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      customLoader.stopLoader();
      return response;
    } on DioException catch (dioError) {
      if (dioError.error is SocketException) {
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", ScreensTracing.noInternetScreen, "Network Problem");

        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              Get.back(); // Pop NoInternetView
              try {
                await baseLessGet(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  withoutHeader: withoutHeader,
                  isLoading: isLoading,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      }
      debugPrint("Something went wrong: ${dioError.message}");
      rethrow;
    } catch (e) {
      customLoader.stopLoader();
      rethrow;
    }
  }

  // POST request
  static Future<Response> post(String url,
      {dynamic data,
      Map<String, dynamic>? queryParameters,
      Options? options,
      CancelToken? cancelToken,
      ProgressCallback? onSendProgress,
      ProgressCallback? onReceiveProgress,
      bool isLoading = true,
      bool isAuthRequest = false,
      bool isLoanRequest = false,
      bool isDigioRequest = false,
      bool isUtilityRequest = false,
      bool isTradingRequest = false,
      bool withoutHeader = false,
      bool isPaymentRequest = false,
      bool isWalletRequest = false,
      bool isAiRequest = false,
      bool isFormData = false,
      Map<String, dynamic>? header}) async {
    final h = header ?? await buildHeader();
    if (isLoading) {
      customLoader.showLoader();
    }
    try {
      debugPrint("ApiService.post called with url: $url");
      String requestUrl =
          "${isAuthRequest ? AppUrl.authBaseUrl : isLoanRequest ? AppUrl.baseUrlLoan : isDigioRequest ? AppUrl.baseUrlDigio : isUtilityRequest ? AppUrl.utilityBaseUrl : isTradingRequest ? AppUrl.tradingBaseUrl : isPaymentRequest ? AppUrl.paymentBaseUrl : isWalletRequest ? AppUrl.walletBaseUrl : isAiRequest ? AppUrl.aiBaseUrl : AppUrl.baseUrl}$url";

      _logCurl(
        url: requestUrl,
        method: 'POST',
        headers: h,
        data: isFormData ? data : jsonEncode(data ?? {}),
        queryParameters: queryParameters,
      );

      final Response response = await _dio.post(
        requestUrl,
        data: isFormData ? data : jsonEncode(data ?? {}),
        queryParameters: queryParameters,
        options: Options(
          headers: withoutHeader ? null : h,
          validateStatus: (_) => true,
          contentType: isFormData ? null : Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      // if (response.statusCode == 401) {
      //   if (box.read(PrefsKey.userToken) == null) {
      //     Get.offAll(
      //       () => const AuthView(isLogin: true),
      //     );
      //   }
      // }x
      if ((box.read(PrefsKey.userToken) == null && !isAuthRequest) ||
          response.statusCode == 401) {
        await clearBoxData();
        locator<UserTracing>()
            .trace("", ScreensTracing.loginScreen, "User Token Expired");
        Get.offAll(
          () => AuthView(isLogin: true),
        );
      }
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      if (isLoading) {
        customLoader.stopLoader();
      }
      print(response.statusCode);
      return response;
    } on DioException catch (dioError) {
      if (dioError.error is SocketException) {
        if (isLoading) {
          customLoader.stopLoader();
        }
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", "No Internet Screen", "Network Problem");
        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              Get.back(); // Pop NoInternetView
              try {
                await post(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  isAuthRequest: isAuthRequest,
                  isLoanRequest: isLoanRequest,
                  isDigioRequest: isDigioRequest,
                  withoutHeader: withoutHeader,
                  isUtilityRequest: isUtilityRequest,
                  isTradingRequest: isTradingRequest,
                  data: data,
                  header: header,
                  isPaymentRequest: isPaymentRequest,
                  isLoading: isLoading,
                  onSendProgress: onSendProgress,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      }
      // handle other DioExceptions (e.g. 500s)
      debugPrint("Something went wrong: ${dioError.message}");
      rethrow;
    } catch (e) {
      debugPrint("Exception is $e");
      if (e is DioException) {
        debugPrint("DioException Response Data: ${e.response?.data}");
      }
      if (isLoading) {
        customLoader.stopLoader();
      }
      rethrow;
    }
  }

  static Future<Response> postWithHeaders(String url,
      {dynamic data,
      Map<String, dynamic>? queryParameters,
      Options? options,
      CancelToken? cancelToken,
      ProgressCallback? onSendProgress,
      ProgressCallback? onReceiveProgress,
      bool isLoading = true,
      bool isAuthRequest = false,
      bool isLoanRequest = false,
      bool isTradingRequest = false,
      bool isUtilityRequest = false,
      bool isDigioRequest = false,
      required Map<String, dynamic> header}) async {
    if (isLoading) {
      customLoader.showLoader();
    }
    try {
      final Response response = await _dio.post(
        "${isAuthRequest ? AppUrl.authBaseUrl : isLoanRequest ? AppUrl.baseUrlLoan : isDigioRequest ? AppUrl.baseUrlDigio : isUtilityRequest ? AppUrl.utilityBaseUrl : isTradingRequest ? AppUrl.tradingBaseUrl : AppUrl.baseUrl}$url",
        data: jsonEncode(data ?? {}),
        queryParameters: queryParameters,
        options: Options(
          headers: header,
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      if (isLoading) {
        customLoader.stopLoader();
      }
      print(response.statusCode);
      return response;
    } on DioException catch (dioError) {
      if (dioError.error is SocketException) {
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", "No Internet Screen", "Network Problem");

        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              if (isLoading) {
                customLoader.stopLoader();
              }
              Get.back(); // Pop NoInternetView
              try {
                await postWithHeaders(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  data: data,
                  isAuthRequest: isAuthRequest,
                  isLoanRequest: isLoanRequest,
                  isDigioRequest: isDigioRequest,
                  header: header,
                  isUtilityRequest: isUtilityRequest,
                  isTradingRequest: isTradingRequest,
                  isLoading: isLoading,
                  onSendProgress: onSendProgress,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      }
      // handle other DioExceptions (e.g. 500s)
      debugPrint("Something went wrong: ${dioError.message}");
      rethrow;
    } catch (e) {
      debugPrint("Exception is $e");

      if (isLoading) {
        customLoader.stopLoader();
      }
      rethrow;
    }
  }

  // BASELESS POST request
  static Future<Response> headerLessPost(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    bool quiet = false,
  }) async {
    if (!quiet) {
      customLoader.showLoader();
    }
    try {
      final Response response = await _dio.post(
        url,
        data: data,
        options: Options(
          // headers: headerData,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      // if (response.statusCode == 401) {
      //   if (box.read(PrefsKey.userToken) == null) {
      //     Get.offAll(
      //       () => const AuthView(isLogin: true),
      //     );
      //   }
      // }x
      if (box.read(PrefsKey.userToken) == null && response.statusCode == 401) {
        await clearBoxData();
        locator<UserTracing>()
            .trace("", ScreensTracing.loginScreen, "User Token Expired");
        Get.offAll(
          () => AuthView(isLogin: true),
        );
      }
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      if (!quiet) {
        customLoader.stopLoader();
      }
      return response;
    } on DioException catch (dioError) {
      if (dioError.error is SocketException) {
        customLoader.stopLoader();
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", "No Internet Screen", "Network Problem");
        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              Get.back(); // Pop NoInternetView
              try {
                await headerLessPost(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  quiet: quiet,
                  data: data,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      }

      print("Exception is ${dioError.message}\n ${dioError.error}");
      if (!quiet) {
        customLoader.stopLoader();
      }
      throw dioError.response.toString().toLowerCase().contains("email")
          ? dioError.response
              .toString()
              .toLowerCase()
              .replaceAll("email", "Mobile Number")
          : dioError.response.toString();
    }
  }

  // PUT request
  static Future<Response> put(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    bool quiet = false,
    bool isAuthRequest = false,
    bool isLoanRequest = false,
    bool isDigioRequest = false,
    bool isTradingRequest = false,
    bool isUtilityRequest = false,
    bool withoutHeader = false,
  }) async {
    final header = buildHeader();
    if (!quiet) {
      customLoader.showLoader();
    }

    try {
      final Response response = await _dio.put(
        "${isAuthRequest ? AppUrl.authBaseUrl : isLoanRequest ? AppUrl.baseUrlLoan : isDigioRequest ? AppUrl.baseUrlDigio : isUtilityRequest ? AppUrl.utilityBaseUrl : isTradingRequest ? AppUrl.tradingBaseUrl : AppUrl.baseUrl}$url",
        data: jsonEncode(data ?? {}),
        queryParameters: queryParameters,
        options: Options(
          headers: withoutHeader ? null : header,
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      print("sdfdkjhgjdg ${response.data}");
      print("sdfdkjhgjdg ${response.statusMessage}");
      if (!quiet) {
        customLoader.stopLoader();
      }
      if (box.read(PrefsKey.userToken) == null || response.statusCode == 401) {
        await clearBoxData();
        locator<UserTracing>()
            .trace("", ScreensTracing.loginScreen, "User Token Expired");
        Get.offAll(
          () => AuthView(isLogin: true),
        );
      }
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      return response;
    } on DioException catch (dioError) {
      if (dioError.error is SocketException) {
        customLoader.stopLoader();
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", ScreensTracing.noInternetScreen, "Network Problem");

        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              Get.back(); // Pop NoInternetView
              try {
                await put(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  quiet: quiet,
                  isAuthRequest: isAuthRequest,
                  isLoanRequest: isLoanRequest,
                  isDigioRequest: isDigioRequest,
                  withoutHeader: withoutHeader,
                  isUtilityRequest: isUtilityRequest,
                  isTradingRequest: isTradingRequest,
                  data: data,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      }
      // handle other DioExceptions (e.g. 500s)
      debugPrint("Something went wrong: ${dioError.message}");
      rethrow;
    } catch (e) {
      if (!quiet) {
        customLoader.stopLoader();
      }
      rethrow;
    }
  }

  // DELETE request
  static Future<Response> delete(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    bool isAuthRequest = false,
    bool isLoanRequest = false,
    bool isDigioRequest = false,
    bool isTradingRequest = false,
    bool isUtilityRequest = false,
    bool withoutHeader = false,
  }) async {
    try {
      final header = buildHeader();
      customLoader.showLoader();
      final Response response = await _dio.delete(
        "${isAuthRequest ? AppUrl.authBaseUrl : isLoanRequest ? AppUrl.baseUrlLoan : isDigioRequest ? AppUrl.baseUrlDigio : isUtilityRequest ? AppUrl.utilityBaseUrl : isTradingRequest ? AppUrl.tradingBaseUrl : AppUrl.baseUrl}$url",
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: withoutHeader ? null : header,
          validateStatus: (_) => true,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        cancelToken: cancelToken,
      );
      if (box.read(PrefsKey.userToken) == null || response.statusCode == 401) {
        await clearBoxData();
        locator<UserTracing>()
            .trace("", ScreensTracing.loginScreen, "User Token Expired");
        Get.offAll(
          () => AuthView(isLogin: true),
        );
      }
      if (response.statusCode == 500) {
        debugPrint("Something went wrong");
      }
      customLoader.stopLoader();
      return response;
    } on DioException catch (dioError) {
      customLoader.stopLoader();
      if (dioError.error is SocketException) {
        // ✅ This will now catch and route user to the no internet screen
        debugPrint("SocketException: ${dioError.message}");
        locator<UserTracing>()
            .trace("", ScreensTracing.noInternetScreen, "Network Problem");

        // Navigate to NoInternetView
        Get.to(() => NoInternetView(onRetry: () async {
              Get.back(); // Pop NoInternetView
              try {
                await delete(
                  url,
                  queryParameters: queryParameters,
                  options: options,
                  cancelToken: cancelToken,
                  onReceiveProgress: onReceiveProgress,
                  isAuthRequest: isAuthRequest,
                  isLoanRequest: isLoanRequest,
                  isDigioRequest: isDigioRequest,
                  withoutHeader: withoutHeader,
                  isUtilityRequest: isUtilityRequest,
                  isTradingRequest: isTradingRequest,
                  data: data,
                  onSendProgress: onSendProgress,
                );
              } catch (_) {
                // Optionally handle retry failure here
              }
            }));

        return Response(
          requestOptions: dioError.requestOptions,
          statusCode: 0,
        );
      }
      // handle other DioExceptions (e.g. 500s)
      debugPrint("Something went wrong: ${dioError.message}");
      rethrow;
    } catch (e) {
      customLoader.stopLoader();
      rethrow;
    }
  }
}
