// Профиль гражданина: имя, телефон (номер входа), город. Хранится у каждого аккаунта свой.
class CitizenProfile {
  final String name;
  final String phone; // номер входа в формате +7XXXXXXXXXX
  final String city;
  final String email;

  const CitizenProfile({
    required this.name,
    this.phone = '',
    this.city = 'Алматы',
    this.email = '',
  });

  factory CitizenProfile.fromJson(Map<String, dynamic> json) {
    return CitizenProfile(
      name: json['name'] as String,
      phone: json['phone'] as String? ?? '',
      city: json['city'] as String? ?? 'Алматы',
      email: json['email'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'city': city,
    'email': email,
  };

  CitizenProfile copyWith({
    String? name,
    String? phone,
    String? city,
    String? email,
  }) {
    return CitizenProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      email: email ?? this.email,
    );
  }

  // Отправить обращение можно только с заполненным именем.
  bool get canReport => name.trim().isNotEmpty;
}
