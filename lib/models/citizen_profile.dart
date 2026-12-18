// Профиль гражданина: имя, телефон (номер входа), город. Хранится у каждого аккаунта свой.
class CitizenProfile {
  final String name;
  // Имя для приветствия («Здравствуйте, Даниял»). Не зависит от порядка слов
  // в ФИО. Пусто — берём первое слово имени.
  final String firstName;
  final String phone; // номер входа в формате +7XXXXXXXXXX
  final String city;
  final String email;

  const CitizenProfile({
    required this.name,
    this.firstName = '',
    this.phone = '',
    this.city = '',
    this.email = '',
  });

  factory CitizenProfile.fromJson(Map<String, dynamic> json) {
    return CitizenProfile(
      name: json['name'] as String,
      firstName: json['first_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      city: json['city'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'first_name': firstName,
    'phone': phone,
    'city': city,
    'email': email,
  };

  CitizenProfile copyWith({
    String? name,
    String? firstName,
    String? phone,
    String? city,
    String? email,
  }) {
    return CitizenProfile(
      name: name ?? this.name,
      firstName: firstName ?? this.firstName,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      email: email ?? this.email,
    );
  }

  // Отправить обращение можно только с заполненным именем.
  bool get canReport => name.trim().isNotEmpty;

  // Как обращаться в приветствии: заданное имя или первое слово ФИО.
  String get greetingName {
    if (firstName.trim().isNotEmpty) return firstName.trim();
    final n = name.trim();
    return n.isEmpty ? '' : n.split(RegExp(r'\s+')).first;
  }
}
