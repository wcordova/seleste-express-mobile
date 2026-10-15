import 'package:dio/dio.dart';

import '../json.dart';
import 'api_exception.dart';
import 'page_result.dart';

class ApiClient {
  ApiClient(this._dio, {required this.onUnauthorized});

  final Dio _dio;
  final void Function() onUnauthorized;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? query,
    bool notifyUnauthorized = true,
  }) {
    return _enviar(
      () => _dio.get<dynamic>(path, queryParameters: query),
      notifyUnauthorized: notifyUnauthorized,
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    bool sinToken = false,
    bool notifyUnauthorized = true,
  }) {
    return _enviar(
      () => _dio.post<dynamic>(
        path,
        data: body ?? <String, dynamic>{},
        options: Options(extra: {'sinToken': sinToken}),
      ),
      notifyUnauthorized: notifyUnauthorized,
    );
  }

  Future<Map<String, dynamic>> putJson(String path, {Object? body}) {
    return _enviar(
      () => _dio.put<dynamic>(path, data: body ?? <String, dynamic>{}),
    );
  }

  Future<Map<String, dynamic>> deleteJson(String path) {
    return _enviar(() => _dio.delete<dynamic>(path));
  }

  Future<List<int>> getBytes(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: query,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': 'application/pdf'},
        ),
      );
      return response.data ?? const <int>[];
    } on DioException catch (error) {
      final api = ApiException.fromDio(error);
      if (api.status == 401) {
        onUnauthorized();
      }
      throw api;
    }
  }

  Future<T> getData<T>(
    String path,
    T Function(Map<String, dynamic> json) parse, {
    Map<String, dynamic>? query,
    bool notifyUnauthorized = true,
  }) async {
    final json = await getJson(
      path,
      query: query,
      notifyUnauthorized: notifyUnauthorized,
    );
    final data = json['data'];
    if (data is! Map) {
      throw const ApiException(
        status: 0,
        error: 'La respuesta no trae datos.',
        mensajes: {},
      );
    }
    return parse(Map<String, dynamic>.from(data));
  }

  Future<PageResult<T>> getPage<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Map<String, dynamic> json) parse,
  }) async {
    final json = await getJson(path, query: query);
    final raw = json['data'];
    final items = <T>[];
    if (raw is List) {
      for (final row in raw) {
        if (row is Map) {
          items.add(parse(Map<String, dynamic>.from(row)));
        }
      }
    }
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};
    return PageResult(
      data: items,
      page: asInt(meta['page'], 1),
      perPage: asInt(meta['per_page'], items.length),
      total: asInt(meta['total'], items.length),
    );
  }

  Future<Map<String, dynamic>> _enviar(
    Future<Response<dynamic>> Function() call, {
    bool notifyUnauthorized = true,
  }) async {
    try {
      final response = await call();
      final data = response.data;
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return <String, dynamic>{};
    } on DioException catch (error) {
      final api = ApiException.fromDio(error);
      if (notifyUnauthorized && api.status == 401) {
        onUnauthorized();
      }
      throw api;
    }
  }
}
