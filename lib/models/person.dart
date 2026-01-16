/// Modelo: Información personal del usuario
class Person {
  final String id;
  final String name;
  final String firstSurname;
  final String secondSurname;

  Person({
    required this.id,
    required this.name,
    required this.firstSurname,
    required this.secondSurname,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      firstSurname: json['firstSurname'] ?? '',
      secondSurname: json['secondSurname'] ?? '',
    );
  }

  String get fullName => '$name $firstSurname $secondSurname'.trim();
}