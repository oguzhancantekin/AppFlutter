import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

import '../error/failue.dart';

@lazySingleton
class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final Logger _logger = Logger();

  ApiClient(this._secureStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl:
            'https://api.scanmeapp.com', // Gerçek API URL'inizi buraya yazın
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Token interceptor'ı ekle
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Her istek öncesi token'ı header'a ekle
          final token = await _secureStorage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          _logger.d('REQUEST: ${options.method} ${options.uri}');
          _logger.d('HEADERS: ${options.headers}');
          _logger.d('DATA: ${options.data}');

          handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.d(
            'RESPONSE: ${response.statusCode} ${response.requestOptions.uri}',
          );
          _logger.d('DATA: ${response.data}');
          handler.next(response);
        },
        onError: (error, handler) {
          _logger.e('ERROR: ${error.message}');
          _logger.e('RESPONSE: ${error.response?.data}');
          handler.next(error);
        },
      ),
    );

    // Token yenileme interceptor'ı
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            // Token süresi dolmuş, yenile
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Orijinal isteği tekrar dene
              final options = error.requestOptions;
              final token = await _secureStorage.read(key: 'access_token');
              options.headers['Authorization'] = 'Bearer $token';

              try {
                final response = await _dio.fetch(options);
                return handler.resolve(response);
              } catch (e) {
                return handler.next(error);
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  // GET istekleri
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic json) fromJson,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final data = fromJson(response.data);
        return right(data);
      } else {
        return left(ServerFailure('Server error: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      return left(_handleDioError(e));
    } catch (e) {
      return left(UnexpectedFailure(e.toString()));
    }
  }

  // POST istekleri
  Future<Either<Failure, T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic json) fromJson,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final responseData = fromJson(response.data);
        return right(responseData);
      } else {
        return left(ServerFailure('Server error: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      return left(_handleDioError(e));
    } catch (e) {
      return left(UnexpectedFailure(e.toString()));
    }
  }

  // PUT istekleri
  Future<Either<Failure, T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic json) fromJson,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final responseData = fromJson(response.data);
        return right(responseData);
      } else {
        return left(ServerFailure('Server error: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      return left(_handleDioError(e));
    } catch (e) {
      return left(UnexpectedFailure(e.toString()));
    }
  }

  // DELETE istekleri
  Future<Either<Failure, void>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        queryParameters: queryParameters,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return right(null);
      } else {
        return left(ServerFailure('Server error: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      return left(_handleDioError(e));
    } catch (e) {
      return left(UnexpectedFailure(e.toString()));
    }
  }

  // Token yenileme fonksiyonu
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _secureStorage.read(key: 'refresh_token');
      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access_token'];
        final newRefreshToken = response.data['refresh_token'];

        await _secureStorage.write(key: 'access_token', value: newAccessToken);
        if (newRefreshToken != null) {
          await _secureStorage.write(
            key: 'refresh_token',
            value: newRefreshToken,
          );
        }

        return true;
      }
      return false;
    } catch (e) {
      _logger.e('Token refresh failed: $e');
      return false;
    }
  }

  // Dio hatalarını handle eden fonksiyon
  Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('Bağlantı zaman aşımına uğradı');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final errorMessage =
            error.response?.data?['message'] ?? 'Bilinmeyen sunucu hatası';

        switch (statusCode) {
          case 400:
            return ValidationFailure(errorMessage);
          case 401:
            return const ServerFailure('Yetkisiz erişim');
          case 403:
            return const ServerFailure('Erişim yasak');
          case 404:
            return const ServerFailure('Kaynak bulunamadı');
          case 409:
            return EmailAlreadyInUseFailure(errorMessage);
          case 422:
            return ValidationFailure(errorMessage);
          case 500:
            return const ServerFailure('Sunucu hatası');
          default:
            return ServerFailure('Sunucu hatası: $statusCode');
        }

      case DioExceptionType.cancel:
        return const UnexpectedFailure('İstek iptal edildi');

      case DioExceptionType.connectionError:
        return const NetworkFailure('İnternet bağlantısı bulunamadı');

      case DioExceptionType.badCertificate:
        return const NetworkFailure('Güvenlik sertifikası hatası');

      case DioExceptionType.unknown:
        return UnexpectedFailure(error.message ?? 'Bilinmeyen hata');
    }
  }
}
