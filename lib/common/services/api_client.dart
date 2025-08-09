import 'package:dio/dio.dart';
import 'token_store.dart';

class ApiClient {
  final Dio _dio;
  final TokenStore _tokens;
  bool _refreshing = false;

  ApiClient(this._tokens)
      : _dio = Dio(
          BaseOptions(
            baseUrl: const String.fromEnvironment('API_BASE_URL',
                defaultValue: 'https://api.example.com'),
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final t = await _tokens.access();
          if (t != null) options.headers['Authorization'] = 'Bearer $t';
          handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response?.statusCode == 401 && !_refreshing) {
            _refreshing = true;
            try {
              final rt = await _tokens.refresh();
              if (rt != null) {
                final r = await _dio.post(
                  '/auth/token/refresh',
                  data: {'refreshToken': rt},
                  options: Options(headers: {'Authorization': null}),
                );
                final na = r.data['accessToken'] as String?;
                final nr = r.data['refreshToken'] as String?;
                if (na != null && nr != null) {
                  await _tokens.save(na, nr);
                  final req = e.requestOptions;
                  req.headers['Authorization'] = 'Bearer $na';
                  final clone = await _dio.fetch(req);
                  _refreshing = false;
                  return handler.resolve(clone);
                }
              }
            } catch (_) {}
            _refreshing = false;
          }
          handler.next(e);
        },
      ),
    );
  }

  Dio get client => _dio;
}
