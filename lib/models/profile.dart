/// Modelo: Perfil/Rol del usuario en un módulo
class Profile {
  final String id;
  final String name;
  final dynamic state;

  Profile({
    required this.id,
    required this.name,
    this.state,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      state: json['state'],
    );
  }
}