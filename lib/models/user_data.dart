import 'person.dart';
import 'company.dart';

/// Modelo: Datos completos del usuario
class UserData {
  final String id;
  final String username;
  final Person person;
  final String employeeId;
  final String areaId;
  final List<Company> companies;

  UserData({
    required this.id,
    required this.username,
    required this.person,
    required this.employeeId,
    required this.areaId,
    required this.companies,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      person: Person.fromJson(json['person'] ?? {}),
      employeeId: json['employeeId'] ?? '',
      areaId: json['areaId'] ?? '',
      companies: (json['company'] as List<dynamic>?)
          ?.map((c) => Company.fromJson(c))
          .toList() ?? [],
    );
  }

  String get fullName => person.fullName;
}