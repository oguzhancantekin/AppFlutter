import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

@lazySingleton
class SecureStorageService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _isLoggedInKey = 'is_logged_in';

  final FlutterSecureStorage _storage;
  final Logger _logger = Logger();

  SecureStorageService(this._storage);

  // Token kaydetme
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
      await _storage.write(key: _isLoggedInKey, value: 'true');
      
      _logger.d('Tokens saved successfully');
    } catch (e) {
      _logger.e('Error saving tokens: $e');
      throw Exception('Token kaydetme hatası: $e');
    }
  }

  // Access token okuma
  Future<String?> readAccessToken() async {
    try {
      final token = await _storage.read(key: _accessTokenKey);
      _logger.d('Access token read: ${token != null ? 'Found' : 'Not found'}');
      return token;
    } catch (e) {
      _logger.e('Error reading access token: $e');
      return null;
    }
  }

  // Refresh token okuma
  Future<String?> readRefreshToken() async {
    try {
      final token = await _storage.read(key: _refreshTokenKey);
      _logger.d('Refresh token read: ${token != null ? 'Found' : 'Not found'}');
      return token;
    } catch (e) {
      _logger.e('Error reading refresh token: $e');
      return null;
    }
  }

  // User ID kaydetme
  Future<void> saveUserId(String userId) async {
    try {
      await _storage.write(key: _userIdKey, value: userId);
      _logger.d('User ID saved: $userId');
    } catch (e) {
      _logger.e('Error saving user ID: $e');
      throw Exception('User ID kaydetme hatası: $e');
    }
  }

  // User ID okuma
  Future<String?> readUserId() async {
    try {
      final userId = await _storage.read(key: _userIdKey);
      _logger.d('User ID read: ${userId ?? 'Not found'}');
      return userId;
    } catch (e) {
      _logger.e('Error reading user ID: $e');
      return null;
    }
  }

  // Login durumu kontrol etme
  Future<bool> isLoggedIn() async {
    try {
      final isLoggedIn = await _storage.read(key: _isLoggedInKey);
      final accessToken = await readAccessToken();
      
      final result = isLoggedIn == 'true' && accessToken != null && accessToken.isNotEmpty;
      _logger.d('Is logged in: $result');
      return result;
    } catch (e) {
      _logger.e('Error checking login status: $e');
      return false;
    }
  }

  // Tüm token'ları silme (logout)
  Future<void> deleteAllTokens() async {
    try {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _userIdKey);
      await _storage.delete(key: _isLoggedInKey);
      
      _logger.d('All tokens deleted successfully');
    } catch (e) {
      _logger.e('Error deleting tokens: $e');
      throw Exception('Token silme hatası: $e');
    }
  }

  // Tüm storage'ı temizleme
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
      _logger.d('All storage cleared');
    } catch (e) {
      _logger.e('Error clearing storage: $e');
      throw Exception('Storage temizleme hatası: $e');
    }
  }

  // Belirli bir key'i silme
  Future<void> deleteKey(String key) async {
    try {
      await _storage.delete(key: key);
      _logger.d('Key deleted: $key');
    } catch (e) {
      _logger.e('Error deleting key $key: $e');
      throw Exception('Key silme hatası: $e');
    }
  }

  // Belirli bir key'in değerini okuma
  Future<String?> readKey(String key) async {
    try {
      final value = await _storage.read(key: key);
      _logger.d('Key read $key: ${value != null ? 'Found' : 'Not found'}');
      return value;
    } catch (e) {
      _logger.e('Error reading key $key: $e');
      return null;
    }
  }

  // Belirli bir key'e değer yazma
  Future<void> writeKey(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
      _logger.d('Key written: $key');
    } catch (e) {
      _logger.e('Error writing key $key: $e');
      throw Exception('Key yazma hatası: $e');
    }
  }

  // Storage'da mevcut tüm key'leri listeleme
  Future<Map<String, String>> readAll() async {
    try {
      final allData = await _storage.readAll();
      _logger.d('All storage data read: ${allData.keys.length} items');
      return allData;
    } catch (e) {
      _logger.e('Error reading all storage: $e');
      return {};
    }
  }
}
