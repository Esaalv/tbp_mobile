class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.nim,
    required this.organisasi,
  });

  final int id;
  final String name;
  final String nim;
  final String organisasi;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '-',
      nim: json['nim']?.toString() ?? '-',
      organisasi: json['organisasi']?.toString() ?? '-',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'nim': nim, 'organisasi': organisasi};
  }
}
