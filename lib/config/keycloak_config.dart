/// Configuración centralizada de Keycloak ADRA
class KeycloakConfig {
  // URLs de Keycloak
  static const String keycloakUrl = 'https://test-oauth.adra.org.pe';
  static const String realm = 'ANT';
  static const String clientId = 'ant_client';

  // URL completa del issuer
  static String get issuer => '$keycloakUrl/realms/$realm';


  static const String redirectScheme = 'com.adra.ant';
  static String get redirectUri => '$redirectScheme://callback';

  // Scopes (permisos) que solicitas
  static const List<String> scopes = [
    'openid',
    'profile',
    'email',
    'offline_access', // Para refresh token
  ];

  // Endpoints (generados automáticamente)
  static String get authorizationEndpoint => '$issuer/protocol/openid-connect/auth';
  static String get tokenEndpoint => '$issuer/protocol/openid-connect/token';
  static String get endSessionEndpoint => '$issuer/protocol/openid-connect/logout';
}