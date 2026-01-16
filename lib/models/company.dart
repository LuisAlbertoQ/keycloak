/// Modelo: Empresa/Compañía
class Company {
  final String id;
  final int code;
  final String name;
  final bool isActive;
  final bool isDefault;

  Company({
    required this.id,
    required this.code,
    required this.name,
    required this.isActive,
    required this.isDefault,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] ?? '',
      code: json['code'] ?? 0,
      name: json['name'] ?? '',
      isActive: json['isActive'] ?? false,
      isDefault: json['isDefault'] ?? false,
    );
  }
}