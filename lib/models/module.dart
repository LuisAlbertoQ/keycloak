import 'profile.dart';
import 'menu.dart';

/// Modelo: Módulo del sistema
class Module {
  final String id;
  final String name;
  final String url;
  final String icon;
  final String acronym;
  final List<Profile> profiles;
  final List<Menu> menus;

  Module({
    required this.id,
    required this.name,
    required this.url,
    required this.icon,
    required this.acronym,
    required this.profiles,
    required this.menus,
  });

  factory Module.fromJson(Map<String, dynamic> json) {
    return Module(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      url: json['url'] ?? '',
      icon: json['icon'] ?? '',
      acronym: json['acronym'] ?? '',
      profiles: (json['profiles'] as List<dynamic>?)
          ?.map((p) => Profile.fromJson(p))
          .toList() ?? [],
      menus: (json['menus'] as List<dynamic>?)
          ?.map((m) => Menu.fromJson(m))
          .toList() ?? [],
    );
  }
}