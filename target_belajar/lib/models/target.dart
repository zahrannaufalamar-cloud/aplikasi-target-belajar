import 'dart:convert';

/// Model satu target belajar.
class Target {
  final String id;
  final String judul;
  final bool selesai;
  final DateTime tenggat;

  const Target({
    required this.id,
    required this.judul,
    required this.selesai,
    required this.tenggat,
  });

  Target copyWith({String? judul, bool? selesai, DateTime? tenggat}) {
    return Target(
      id: id,
      judul: judul ?? this.judul,
      selesai: selesai ?? this.selesai,
      tenggat: tenggat ?? this.tenggat,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'judul': judul,
        'selesai': selesai,
        'tenggat': tenggat.toIso8601String(),
      };

  factory Target.fromMap(Map<String, dynamic> map) => Target(
        id: map['id'] as String,
        judul: map['judul'] as String,
        selesai: map['selesai'] as bool? ?? false,
        tenggat: DateTime.parse(map['tenggat'] as String),
      );

  static String encodeList(List<Target> targets) =>
      jsonEncode(targets.map((e) => e.toMap()).toList());

  static List<Target> decodeList(String source) {
    final data = jsonDecode(source) as List<dynamic>;
    return data
        .map((e) => Target.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}
