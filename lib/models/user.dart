class User {
  final int id;
  final String username;
  final String namaLengkap;

  User({
    required this.id,
    required this.username,
    required this.namaLengkap,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      namaLengkap: json['nama_lengkap'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nama_lengkap': namaLengkap,
    };
  }
}
