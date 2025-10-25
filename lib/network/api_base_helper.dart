import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_pretty_dio_logger/flutter_pretty_dio_logger.dart';
// import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../utils/common_util.dart';
import 'api_data.dart';
import 'api_exceptions.dart';

class ApiBaseHelper {
  String tag = "ApiBaseHelper>>>";
  final Dio _dio = Dio();

  ApiBaseHelper({String? baseUrl}) {
    _dio.options.baseUrl = baseUrl ?? "${EndPoint.baseUrl}api/store/";
    _dio.options.connectTimeout = const Duration(minutes: 3).inMilliseconds;
    _dio.options.receiveTimeout = const Duration(minutes: 3).inMilliseconds;
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      options.headers[ApiParam.paramSelectLanguageHeader] =
          prefGetStringWithDefaultValue(
              prefSelectedLanguageCode, defaultLanguage);
      return handler.next(options);
    }, onResponse: (response, handler) {
      return handler.next(response);
    }, onError: (DioError e, handler) {
      return handler.next(e);
    }));
    if (!kReleaseMode) {
      _dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        canShowLog: true,
        queryParameters: true,
        showProcessingTime: false,
        showCUrl: false,
        logPrint: debugPrint,
      ));
    }
  }

  Future<dynamic> get(String url) async {
    dynamic responseJson;
    try {
      final response = await _dio.get(url);
      responseJson = _returnResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
    return responseJson;
  }

  Future<dynamic> post(String url, {dynamic body}) async {
    dynamic responseJson;
    try {
      Response response = await _dio.post(url, data: jsonEncode(body));
      responseJson = _returnResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
    return responseJson;
  }

  Future<dynamic> postFormData(String url, {dynamic body, onProgress}) async {
    dynamic responseJson;
    try {
      Response response = await _dio.post(url,
          data: FormData.fromMap(body),
          onSendProgress: (sent, total) =>
              onProgress != null ? onProgress(sent / total) : null);
      responseJson = _returnResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
    return responseJson;
  }

  Future<dynamic> put(String url, dynamic body) async {
    logd(tag, 'Api Put, url $url');
    dynamic responseJson;
    try {
      final response = await _dio.put(url, data: body);
      responseJson = _returnResponse(response);
    } catch (e) {
      logd(tag, 'No net');
      throw _handleError(e);
    }
    logd(tag, responseJson.toString());
    return responseJson;
  }

  Future<dynamic> delete(String url) async {
    logd(tag, 'Api delete, url $url');
    dynamic apiResponse;
    try {
      final response = await _dio.delete(url);
      apiResponse = _returnResponse(response);
    } catch (e) {
      logd(tag, 'No net');
      throw _handleError(e);
    }
    return apiResponse;
  }
}

class ApiFirebaseHelper {
  final Dio _dio = Dio();

  ApiFirebaseHelper(String auth2Token) {
    _dio.options.baseUrl = EndPoint.firebaseBaseUrl;
    _dio.options.connectTimeout = const Duration(minutes: 3).inMilliseconds;
    _dio.options.receiveTimeout = const Duration(minutes: 3).inMilliseconds;
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $auth2Token'
    };

    _dio.options.headers.addAll(requestHeaders);
    if (!kReleaseMode) {
      _dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        canShowLog: true,
        queryParameters: true,
        showProcessingTime: false,
        showCUrl: false,
      ));
    }
  }

  Future<dynamic> postFormData(String url, {dynamic body}) async {
    dynamic responseJson;
    try {
      Response response = await _dio.post(url, data: jsonEncode(body));
      responseJson = _returnResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
    return responseJson;
  }
}

dynamic _returnResponse(Response response) {
  switch (response.statusCode) {
    case 200:
      return response.data;
    case 400:
      throw BadRequestException(response.data.toString());
    case 401:
    case 403:
      throw UnauthorisedException(response.data.toString());
    case 500:
    default:
      throw FetchDataException(
          'Error occured while Communication with Server with StatusCode : ${response.statusCode}');
  }
}

String _handleError(dynamic error) {
  String errorDescription = "";
  if (error is DioError) {
    DioError dioError = error;
    switch (dioError.type) {
      case DioErrorType.cancel:
        errorDescription = languages.apiErrorCancelMsg;
        break;
      case DioErrorType.connectTimeout:
        errorDescription = languages.apiErrorConnectTimeoutMsg;
        break;
      case DioErrorType.other:
        errorDescription = languages.apiErrorOtherMsg;
        break;
      case DioErrorType.receiveTimeout:
        errorDescription = languages.apiErrorReceiveTimeoutMsg;
        break;
      case DioErrorType.response:
        errorDescription =
            "${languages.apiErrorResponseMsg}: ${dioError.response!.statusCode}";
        break;
      case DioErrorType.sendTimeout:
        errorDescription = languages.apiErrorSendTimeoutMsg;
        break;
    }
  } else {
    errorDescription = languages.apiErrorUnexpectedErrorMsg;
  }
  return errorDescription;
}
