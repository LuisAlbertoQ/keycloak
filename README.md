# ADRA Keycloak (Flutter)

Aplicación Flutter de ejemplo que integra autenticación con Keycloak mediante OpenID Connect (OIDC) usando `flutter_appauth`. Gestiona inicio de sesión, almacenamiento seguro de tokens, refresco automático y cierre de sesión, mostrando información básica del usuario.

---

## Tabla de contenido
- [Requisitos](#requisitos)
- [Dependencias](#dependencias)
- [Instalación](#instalación)
- [Configuración de Keycloak](#configuración-de-keycloak)
- [Configuración del proyecto](#configuración-del-proyecto)
  - [Dart/Flutter (KeycloakConfig)](#dartflutter-keycloakconfig)
  - [Android](#android)
  - [iOS](#ios)
- [Ejecución](#ejecución)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Seguridad y buenas prácticas](#seguridad-y-buenas-prácticas)
- [Solución de problemas (FAQ)](#solución-de-problemas-faq)

---

## Requisitos
- Flutter estable (3.x recomendado) y Dart. Verifica tu entorno con:
  - `flutter --version`
  - `dart --version`
- Android Studio con SDK/Emulador Android.
- Xcode (para compilar iOS, solo en macOS).
- Acceso a un servidor Keycloak.

---

## Dependencias
Declaradas en `pubspec.yaml`:
- `flutter_appauth: ^7.0.0` (flujo OIDC con PKCE para apps públicas)
- `flutter_secure_storage: ^9.0.0` (almacenamiento seguro de tokens)
- `go_router: ^14.0.0` (declarada, no utilizada actualmente)
- `http: ^1.2.0` (declarada, no utilizada actualmente)
- `provider: ^6.1.0` (declarada, no utilizada actualmente)

---

## Instalación
1) Clonar el proyecto o descargarlo.
2) Instalar dependencias:
   - `flutter clean`
   - `flutter pub get`
3) Abrir en Android Studio / VSCode y configurar un dispositivo/emulador.
4) (iOS/macOS) Asegurarse de tener CocoaPods configurado (generalmente `flutter` se encarga de las integraciones).

---

## Configuración de Keycloak
En tu servidor Keycloak, dentro del realm correspondiente:

1) Crear o usar un cliente OIDC público (sin client secret):
   - Client ID: `ant_client` (o el que elijas, actualiza el código si cambia)
   - Access Type/Tipo: Public
   - Standard Flow: Habilitado (Authorization Code)
   - Direct Access Grants: Deshabilitado (no se usa password flow)
   - Implicit Flow: Deshabilitado
   - PKCE: Habilitado por defecto para public clients

2) Redirect URI permitida:
   - `com.adra.ant://callback`

3) Scopes solicitados (por defecto de OIDC + offline):
   - `openid`, `profile`, `email`, `offline_access`

4) Endpoints relevantes (Keycloak OIDC):
   - Issuer: `https://TU-DOMINIO/realms/TU-REALM`
   - Authorization Endpoint: `{issuer}/protocol/openid-connect/auth`
   - Token Endpoint: `{issuer}/protocol/openid-connect/token`
   - End Session Endpoint: `{issuer}/protocol/openid-connect/logout`

Asegúrate de que el dominio sea accesible por dispositivos (HTTPS recomendado).

---

## Configuración del proyecto

### Dart/Flutter (KeycloakConfig)
Archivo: `lib/config/keycloak_config.dart`
- Ajusta estos valores según tu entorno:
  - `keycloakUrl`: URL base de tu servidor Keycloak (HTTPS)
  - `realm`: Realm a utilizar
  - `clientId`: ID del cliente configurado en Keycloak (público)
  - `redirectScheme`: debe coincidir con el esquema configurado en Android/iOS
  - `redirectUri`: generado como `com.adra.ant://callback`
  - `scopes`: `openid`, `profile`, `email`, `offline_access`

Valores actuales en el proyecto:
- `keycloakUrl = https://test-oauth.adra.org.pe`
- `realm = ANT`
- `clientId = ant_client`
- `redirectScheme = com.adra.ant` → `redirectUri = com.adra.ant://callback`

Si cambias alguno, refleja el cambio también en Android e iOS.

### Android
Archivo principal: `android/app/src/main/AndroidManifest.xml`

1) Permisos:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```

2) Actividad receptor de redirect (AppAuth):
```xml
<activity
    android:name="net.openid.appauth.RedirectUriReceiverActivity"
    android:theme="@style/Theme.AppCompat.NoActionBar"
    android:exported="true">
    <intent-filter android:autoVerify="true">
        <action android:name="android.intent.action.VIEW"/>
        <category android:name="android.intent.category.DEFAULT"/>
        <category android:name="android.intent.category.BROWSABLE"/>
        <data android:scheme="com.adra.ant" android:host="callback"/>
    </intent-filter>
</activity>
```
- Debe coincidir con `redirectUri` definido en el código (`com.adra.ant://callback`).

3) Actividad principal:
- `android:exported="true"` y filtro MAIN/LAUNCHER: correcto por defecto.

4) Tráfico en claro (solo pruebas):
- `android:usesCleartextTraffic="true"` está activo. En producción, desactívalo o configura Network Security Config si requieres excepciones.

5) minSdk/targetSdk
- Asegúrate que `minSdkVersion >= 21` en `android/app/build.gradle` (valor por defecto de Flutter suele ser 21).

6) Package name
- Actualmente: `com.example.keycloak`. No necesita coincidir con el `redirectScheme`. Si cambias el package/ApplicationId, no afecta el esquema de OAuth, pero revisa firmas y publicación.

### iOS
Archivo: `ios/Runner/Info.plist`

1) URL Scheme para el redirect:
```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLName</key>
    <string>com.adra.ant</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.adra.ant</string>
    </array>
  </dict>
</array>
```
- Debe coincidir con `redirectUri` (`com.adra.ant://callback`).

2) App Transport Security (ATS):
```xml
<key>NSAppTransportSecurity</key>
<dict>
  <key>NSAllowsArbitraryLoads</key>
  <true/>
</dict>
```
- Útil en desarrollo. En producción se recomienda permitir solo HTTPS o reglas más estrictas.

3) AppDelegate
- Implementación por defecto de Flutter. No requiere cambios adicionales para `flutter_appauth`.

4) Bundle Identifier
- Debe ser válido y coincidir con tu provisioning/perfil de firma. No está ligado al `redirectScheme` de OAuth.

---

## Ejecución
- Android:
  - `flutter run -d android`
- iOS (solo macOS):
  - `flutter run -d ios`
- Web/Desktop: no soportado por `flutter_appauth` en este proyecto.

Flujo esperado:
1) Splash verifica sesión y refresh de tokens si expiraron.
2) Si no hay sesión, muestra Login; botón inicia flujo OIDC en navegador seguro.
3) Tras autenticación, se guardan tokens y se navega a Home.
4) Home muestra claims básicas del usuario (desde `id_token`).
5) Logout: termina sesión en Keycloak y borra tokens locales.

---

## Estructura del proyecto

Vista general de carpetas y responsabilidades. Las rutas son relativas a `lib/` a menos que se indique lo contrario.

- `lib/main.dart`
  - Punto de entrada de Flutter. Configura MaterialApp, tema y rutas iniciales.

- `lib/config/`
  - `keycloak_config.dart`: variables y utilidades de configuración relacionadas con Keycloak (issuer, realm, clientId, redirectScheme/redirectUri, scopes). Es la única fuente de verdad para datos de configuración usados por AuthService y por la configuración nativa (Android/iOS deben reflejar el mismo scheme/host del redirect).

- `lib/services/`
  - `auth_service.dart`: capa de autenticación con Keycloak usando Authorization Code + PKCE vía flutter_appauth.
    - Funciones principales: login(), refreshToken(), logout().
    - Almacenamiento de tokens en `flutter_secure_storage`.
    - Parsing de ID Token para información básica de usuario.
  - `adra_api_service.dart`: cliente HTTP para consumir la API de negocio de ADRA.
    - Inserta el token Bearer en las solicitudes.
    - Punto central para manejar timeouts/errores y (opcionalmente) refresco de token cuando sea necesario.

- `lib/models/`
  - Modelos de dominio y DTOs para serialización/deserialización de datos de la API y del perfil del usuario:
    - `menu.dart`, `module.dart`: descripción de módulos/menú disponibles para el usuario.
    - `person.dart`, `profile.dart`, `company.dart`: entidades de perfil y organización.
    - `user_data.dart`, `user_with_modules.dart`: agregados/response que combinan datos de usuario y sus módulos.
  - Todos implementan fromJson/toJson y usan null-safety.

- `lib/screens/`
  - Pantallas de la app divididas por contexto:
    - `splash_screen.dart`: decide navegación según si hay sesión válida (intenta refresh al inicio).
    - `login_screen.dart`: inicia el flujo de autenticación y maneja estados/errores de login.
    - `home/`: módulo de UI para el Home.
      - `home_screen.dart`: orquesta la carga de datos del usuario y renderiza módulos.
      - `widgets/`: componentes reutilizables del Home.
        - `module_card.dart`: tarjeta de un módulo con icono y acciones.
        - `modules_grid.dart`: grilla responsive de módulos.
        - `modules_header.dart`: cabecera con título/acciones.
        - `user_info_card.dart`: datos básicos del usuario autenticado.
        - `module_details_dialog.dart`: diálogo con detalles/acciones del módulo.

- `lib/utils/`
  - Utilidades y helpers transversales a la UI/servicios.
    - `module_icons.dart`: mapea identificadores de módulos a iconos/representaciones visuales.

- `android/` (nativo)
  - `app/src/main/AndroidManifest.xml`: permisos de red y actividad `RedirectUriReceiverActivity` para manejar el retorno del login (scheme/host deben coincidir con `redirectUri` del proyecto).
  - Recursos (ic_launcher, styles.xml) y configuración de Gradle.

- `ios/` (nativo)
  - `Runner/Info.plist`: URL Types para el scheme del redirect OIDC y configuración ATS (transporte seguro).
  - Storyboards de lanzamiento y AppDelegate por defecto.

- `test/`
  - `widget_test.dart`: pruebas de ejemplo. Se recomienda añadir tests de modelos y de servicios (AuthService/ADRA API) con mocks.

---

## Seguridad y buenas prácticas
- Usa solo HTTPS para Keycloak (recomendado). Deshabilita `usesCleartextTraffic` en Android y ajusta ATS en iOS para producción.
- No almacenes `client_secret` en apps móviles (cliente público + PKCE, como está configurado).
- `flutter_secure_storage` guarda tokens de forma segura; aun así, aplica bloqueo biométrico/sistema si fuera necesario.
- Limita la superficie de permisos. Actualmente solo se usan permisos de red.
- Revisa expiraciones y manejo de `refresh_token`. Ya implementado el refresh automático.

---

## Solución de problemas (FAQ)

1) Error: "Invalid redirect URI"
- Causa: El redirect en Keycloak no coincide.
- Solución: Asegura que `com.adra.ant://callback` está agregado exactamente en el cliente Keycloak.

2) Android no regresa a la app tras login
- Causa: `scheme/host` del intent-filter no coincide con `redirectUri`.
- Solución: Verificar `AndroidManifest.xml` (actividad `RedirectUriReceiverActivity`) y `KeycloakConfig.redirectUri`.

3) iOS no abre/cierra el navegador de autenticación
- Causa: Problemas con `ASWebAuthenticationSession` o ATS.
- Solución: Revisa `CFBundleURLTypes` y ATS. Asegúrate de usar HTTPS y que el scheme sea `com.adra.ant`.

4) Refresh de token falla
- Causa: `refresh_token` expirado o revocado.
- Solución: Maneja re-login; verificar configuración de `offline_access` en Keycloak y políticas de token.

5) usesCleartextTraffic en Android
- Causa: Habilitado para pruebas.
- Solución: Deshabilitar en producción o configurar excepciones específicas.

6) Código: returns inalcanzables en `AuthService`
- Observación: Hay returns después de `return true` en `login()` y `refreshToken()`.
- Impacto: No afecta ejecución, pero conviene limpiar por claridad.

---

Si necesitas adaptar el cliente (IDs, realm, dominios), recuerda actualizar:
- `lib/config/keycloak_config.dart`
- `android/app/src/main/AndroidManifest.xml` (scheme/host en `RedirectUriReceiverActivity`)
- `ios/Runner/Info.plist` (CFBundleURLSchemes)

Con esta configuración la app queda lista para autenticar contra Keycloak, almacenar tokens de manera segura y operar en Android e iOS.
