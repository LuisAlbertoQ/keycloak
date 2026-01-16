import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../models/user_data.dart';
import '../models/module.dart';
import '../models/user_with_modules.dart';

/// Servicio para consumir las APIs del backend de ADRA
class AdraApiService {
  final AuthService _authService = AuthService();

  static const String _baseUrl = 'https://api-configuration-dev.adra.org.pe/api/configuration';

  /// Obtener datos iniciales del usuario
  Future<UserData?> getUserData() async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        print('❌ No hay access token disponible');
        return null;
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/users/data-initial'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 GET /users/data-initial - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success') {
          print('✅ Datos de usuario obtenidos exitosamente');
          return UserData.fromJson(jsonResponse['data']);
        } else {
          print('⚠️ Respuesta del servidor: ${jsonResponse['message']}');
          return null;
        }
      } else if (response.statusCode == 401) {
        print('🔐 Token expirado, intentando refrescar...');
        final refreshed = await _authService.refreshToken();
        if (refreshed) {
          return await getUserData();
        }
        return null;
      } else {
        print('❌ Error HTTP ${response.statusCode}: ${response.body}');
        return null;
      }

    } catch (e, stackTrace) {
      print('❌ Error al obtener datos de usuario: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Obtener módulos del usuario
  Future<List<Module>> getModules(String userId, String companyId) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        print('❌ No hay access token disponible');
        return [];
      }

      final url = '$_baseUrl/users/$userId/access-module/company/$companyId';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 GET /access-module - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success') {
          final List<dynamic> modulesJson = jsonResponse['data'];
          print('✅ ${modulesJson.length} módulos obtenidos');

          return modulesJson.map((json) => Module.fromJson(json)).toList();
        } else {
          print('⚠️ Respuesta del servidor: ${jsonResponse['message']}');
          return [];
        }
      } else if (response.statusCode == 401) {
        print('🔐 Token expirado, intentando refrescar...');
        final refreshed = await _authService.refreshToken();
        if (refreshed) {
          return await getModules(userId, companyId);
        }
        return [];
      } else {
        print('❌ Error HTTP ${response.statusCode}: ${response.body}');
        return [];
      }

    } catch (e, stackTrace) {
      print('❌ Error al obtener módulos: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }

  /// Obtener usuario con módulos (método combinado)
  Future<UserWithModules?> getUserWithModules() async {
    try {
      // 1. Obtener datos del usuario
      final userData = await getUserData();
      if (userData == null) {
        print('❌ No se pudo obtener datos de usuario');
        return null;
      }

      // 2. Obtener empresa por defecto
      final defaultCompany = userData.companies.firstWhere(
            (c) => c.isDefault,
        orElse: () => userData.companies.first,
      );

      // 3. Obtener módulos
      final modules = await getModules(userData.id, defaultCompany.id);

      // 4. Retornar todo junto
      return UserWithModules(
        user: userData,
        modules: modules,
        selectedCompany: defaultCompany,
      );

    } catch (e) {
      print('❌ Error al obtener usuario con módulos: $e');
      return null;
    }
  }
}