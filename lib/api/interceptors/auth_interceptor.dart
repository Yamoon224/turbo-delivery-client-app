import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

import '../ endpoints.dart';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Dio _dio;

  AuthInterceptor(this._dio);

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: 'accessToken');

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // print(err.response?.data);
    if (err.response?.statusCode == 401) {
      // Token expiré, essayons de le rafraîchir
      if (await _refreshToken()) {
        // Renouveler la requête originale avec le nouveau token
        return handler.resolve(await _retry(err.requestOptions));
      }
      return handler.next(err);
    }
    return handler.next(err);
  }

  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.read(key: 'refreshToken');
    if (refreshToken == null) return false;

    try {
      final response = await _dio
          .post(Endpoints.refreshToken, data: {'refreshToken': refreshToken});
      if (response.statusCode == 200) {
        await _storage.write(
            key: 'accessToken', value: response.data['accessToken']);
        await _storage.write(
            key: 'refreshToken', value: response.data['refreshToken']);
        return true;
      }
    } catch (e) {
      // Échec du rafraîchissement, l'utilisateur devra se reconnecter
      await _storage.deleteAll();
      return false;
    }
    return false;
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return _dio.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }
}
