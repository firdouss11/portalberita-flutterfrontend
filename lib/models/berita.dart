import 'user.dart';

class Berita {
  final int id;
  final int userId;
  final String judul;
  final String isi;
  final String? gambar;
  final User user;
  final List<Komentar> komentar;
  final DateTime createdAt;
  final DateTime updatedAt;

  Berita({
    required this.id,
    required this.userId,
    required this.judul,
    required this.isi,
    this.gambar,
    required this.user,
    required this.komentar,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Berita.fromJson(Map<String, dynamic> json) {
    var komentarList = <Komentar>[];
    if (json['komentar'] != null) {
      komentarList = List<Komentar>.from(
        (json['komentar'] as List).map((x) => Komentar.fromJson(x)),
      );
    }

    return Berita(
      id: (json['id'] is int) ? json['id'] : int.parse(json['id'].toString()),
      userId: (json['user_id'] is int)
          ? json['user_id']
          : int.parse(json['user_id'].toString()),
      judul: json['judul'],
      isi: json['isi'],
      gambar: json['gambar'],
      user: User.fromJson(json['user']),
      komentar: komentarList,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'judul': judul,
      'isi': isi,
      'gambar': gambar,
      'user': user.toJson(),
      'komentar': komentar.map((x) => x.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class Komentar {
  final int id;
  final int beritaId;
  final int userId;
  final String isi;
  final User user;
  final DateTime createdAt;
  final DateTime updatedAt;

  Komentar({
    required this.id,
    required this.beritaId,
    required this.userId,
    required this.isi,
    required this.user,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Komentar.fromJson(Map<String, dynamic> json) {
    return Komentar(
      id: (json['id'] is int) ? json['id'] : int.parse(json['id'].toString()),
      beritaId: (json['berita_id'] is int)
          ? json['berita_id']
          : int.parse(json['berita_id'].toString()),
      userId: (json['user_id'] is int)
          ? json['user_id']
          : int.parse(json['user_id'].toString()),
      isi: json['isi'],
      user: User.fromJson(json['user']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'berita_id': beritaId,
      'user_id': userId,
      'isi': isi,
      'user': user.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
