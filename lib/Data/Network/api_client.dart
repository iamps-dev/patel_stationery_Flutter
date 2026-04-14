import 'package:dio/dio.dart';
import '../Appurl/app_url.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppUrl.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  static Map<String, dynamic> _error(dynamic e) {
    if (e is DioException) {
      return {
        "success": false,
        "message": e.response?.data is Map
            ? (e.response?.data["message"] ?? e.message ?? "Dio Error")
            : (e.response?.data?.toString() ?? e.message ?? "Dio Error"),
        "data": e.response?.data,
        "statusCode": e.response?.statusCode,
      };
    } else {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> get(String url) async {
    try {
      final res = await dio.get(url);

      if (res.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(res.data);
      } else {
        return {"success": true, "data": res.data};
      }
    } catch (e) {
      return _error(e);
    }
  }

  static Future<Map<String, dynamic>> post(
    String url, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final res = await dio.post(url, data: body);

      if (res.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(res.data);
      } else {
        return {"success": true, "data": res.data};
      }
    } catch (e) {
      return _error(e);
    }
  }

  static Future<Map<String, dynamic>> put(
    String url, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final res = await dio.put(url, data: body);

      if (res.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(res.data);
      } else {
        return {"success": true, "data": res.data};
      }
    } catch (e) {
      return _error(e);
    }
  }

  static Future<Map<String, dynamic>> delete(String url) async {
    try {
      final res = await dio.delete(url);

      if (res.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(res.data);
      } else {
        return {"success": true, "data": res.data};
      }
    } catch (e) {
      return _error(e);
    }
  }
}
