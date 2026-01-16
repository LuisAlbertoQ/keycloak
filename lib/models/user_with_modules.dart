import 'user_data.dart';
import 'module.dart';
import 'company.dart';

/// Modelo: Usuario con sus módulos asignados
class UserWithModules {
  final UserData user;
  final List<Module> modules;
  final Company selectedCompany;

  UserWithModules({
    required this.user,
    required this.modules,
    required this.selectedCompany,
  });
}