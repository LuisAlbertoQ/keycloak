/// Modelo: Menú dentro de un módulo (jerárquico)
class Menu {
  final String id;
  final String name;
  final int orderNumber;
  final String level;
  final String code;
  final String icon;
  final String url;
  final Menu? parent;
  final List<Menu> children;

  Menu({
    required this.id,
    required this.name,
    required this.orderNumber,
    required this.level,
    required this.code,
    required this.icon,
    required this.url,
    this.parent,
    required this.children,
  });

  factory Menu.fromJson(Map<String, dynamic> json) {
    return Menu(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      orderNumber: json['orderNumber'] ?? 0,
      level: json['level']?.toString() ?? '',
      code: json['code'] ?? '',
      icon: json['icon'] ?? '',
      url: json['url'] ?? '',
      parent: json['parent'] != null ? Menu.fromJson(json['parent']) : null,
      children: (json['children'] as List<dynamic>?)
          ?.map((c) => Menu.fromJson(c))
          .toList() ?? [],
    );
  }

  bool get isMainMenu => level == '1';
  bool get hasChildren => children.isNotEmpty;
}