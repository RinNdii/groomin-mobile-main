class User {
  final int id;
  final String username;
  final String email;
  final String? phone;
  final String? alamat;
  final String? jenisKelamin;
  final String? avatarUrl;

  User(
      {required this.id,
      required this.username,
      required this.email,
      this.phone,
      this.alamat, 
      this.jenisKelamin,
      this.avatarUrl});

  factory User.fromJson(Map<String, dynamic> json) {
    // Prioritize 'username' from the DB
    // If null, empty string.

    // Debug print to see what's coming from API
    // print('User JSON: $json');

    final parsedName = json['username'] ?? json['name'] ?? json['nama'] ?? '';

    return User(
      id: (json['id'] ?? 0) is String ? int.parse(json['id']) : json['id'] ?? 0,
      username: parsedName,
      email: json['email'] ?? '',
      phone: json['phone'] ?? json['no_hp'],
      alamat: json['alamat'] as String?,
      jenisKelamin: json['jenis_kelamin'] as String?,
      avatarUrl: json['avatar_url'] ?? json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'alamat': alamat, 
      'jenis_kelamin': jenisKelamin,
      'avatar_url': avatarUrl,
    };
  }
}
