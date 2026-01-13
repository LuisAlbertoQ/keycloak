import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../config/keycloak_config.dart';

class AuthService {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Keys para almacenamiento
  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyIdToken = 'id_token';
  static const String _keyTokenExpiry = 'token_expiry';

  /// LOGIN - Abre WebView de Keycloak
  Future<bool> login() async {
    try {
      print('🔐 Iniciando login con Keycloak...');
      print('📍 Issuer: ${KeycloakConfig.issuer}');
      print('📍 Redirect URI: ${KeycloakConfig.redirectUri}');

      final AuthorizationTokenResponse result =
      await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          KeycloakConfig.clientId,
          KeycloakConfig.redirectUri,
          issuer: KeycloakConfig.issuer,
          scopes: KeycloakConfig.scopes,
          promptValues: ['login'], // Siempre muestra login
        ),
      );

      await _saveTokens(result);
      print('✅ Login exitoso');
      return true;
    
      print('❌ Login cancelado o falló');
      return false;

    } catch (e, stackTrace) {
      print('❌ Error en login: $e');
      print('Stack trace: $stackTrace');
      return false;
    }
  }

  /// Verificar si está autenticado
  Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: _keyAccessToken);
    if (token == null) return false;

    // Verificar expiración
    final expiryStr = await _storage.read(key: _keyTokenExpiry);
    if (expiryStr != null) {
      final expiry = DateTime.parse(expiryStr);
      if (DateTime.now().isAfter(expiry)) {
        print('⏰ Token expirado, intentando refrescar...');
        return await refreshToken();
      }
    }

    return true;
  }

  /// Refrescar token
  Future<bool> refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: _keyRefreshToken);
      if (refreshToken == null) {
        print('❌ No hay refresh token');
        return false;
      }

      final TokenResponse result = await _appAuth.token(
        TokenRequest(
          KeycloakConfig.clientId,
          KeycloakConfig.redirectUri,
          issuer: KeycloakConfig.issuer,
          refreshToken: refreshToken,
        ),
      );

      await _saveTokens(result);
      print('✅ Token refrescado exitosamente');
      return true;
    
      return false;
    } catch (e) {
      print('❌ Error al refrescar token: $e');
      await logout();
      return false;
    }
  }

  /// LOGOUT
  Future<void> logout() async {
    try {
      final idToken = await _storage.read(key: _keyIdToken);

      if (idToken != null) {
        await _appAuth.endSession(
          EndSessionRequest(
            idTokenHint: idToken,
            postLogoutRedirectUrl: KeycloakConfig.redirectUri,
            issuer: KeycloakConfig.issuer,
          ),
        );
      }
    } catch (e) {
      print('⚠️ Error al cerrar sesión en Keycloak: $e');
    } finally {
      await _storage.deleteAll();
      print('🚪 Sesión cerrada localmente');
    }
  }

  /// Obtener access token
  Future<String?> getAccessToken() async {
    if (await isAuthenticated()) {
      return await _storage.read(key: _keyAccessToken);
    }
    return null;
  }

  /// Obtener información del usuario
  Future<Map<String, dynamic>?> getUserInfo() async {
    final idToken = await _storage.read(key: _keyIdToken);
    if (idToken == null) return null;

    try {
      final parts = idToken.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));

      return json.decode(decoded) as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error al decodificar ID token: $e');
      return null;
    }
  }

  /// Guardar tokens
  Future<void> _saveTokens(dynamic response) async {
    await _storage.write(key: _keyAccessToken, value: response.accessToken);

    if (response.refreshToken != null) {
      await _storage.write(key: _keyRefreshToken, value: response.refreshToken);
    }

    if (response.idToken != null) {
      await _storage.write(key: _keyIdToken, value: response.idToken);
    }

    if (response.accessTokenExpirationDateTime != null) {
      await _storage.write(
        key: _keyTokenExpiry,
        value: response.accessTokenExpirationDateTime.toIso8601String(),
      );
    }
  }
}