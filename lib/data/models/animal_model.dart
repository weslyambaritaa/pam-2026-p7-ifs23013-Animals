// lib/data/models/animal_model.dart

/// Model data untuk tanaman
/// Menggunakan immutable class (best practice Flutter/Dart)
class AnimalModel {
  const AnimalModel({
    this.id,
    required this.nama,
    this.gambar = '',
    this.pathGambar = '',
    required this.deskripsi,
    required this.habitat,
    required this.makananFavorit,
  });

  /// UUID dari database, contoh: "550e8400-e29b-41d4-a716-446655440000"
  final String? id;
  final String nama;

  /// URL publik gambar dari server, contoh: "https://host/static/animals/uuid.png"
  /// Dapat langsung digunakan oleh Image.network()
  final String gambar;

  /// Path relatif file di server, contoh: "uploads/animals/uuid.png"
  final String pathGambar;

  final String deskripsi;
  final String habitat;
  final String makananFavorit;

  /// Membuat AnimalModel dari JSON (response API)
  /// Key JSON menggunakan camelCase sesuai response Ktor
  factory AnimalModel.fromJson(Map<String, dynamic> json) {
    return AnimalModel(
      id: json['id'] as String?,
      nama: json['nama'] as String? ?? '',
      gambar: json['gambar'] as String? ?? '',
      pathGambar: json['pathGambar'] as String? ?? '',
      deskripsi: json['deskripsi'] as String? ?? '',
      habitat: json['habitat'] as String? ?? '',
      makananFavorit: json['makananFavorit'] as String? ?? '',
    );
  }

  /// Metode copyWith memudahkan pembuatan objek baru dengan data yang diubah sebagian
  AnimalModel copyWith({
    String? id,
    String? nama,
    String? gambar,
    String? pathGambar,
    String? deskripsi,
    String? habitat,
    String? makananFavorit,
  }) {
    return AnimalModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      gambar: gambar ?? this.gambar,
      pathGambar: pathGambar ?? this.pathGambar,
      deskripsi: deskripsi ?? this.deskripsi,
      habitat: habitat ?? this.habitat,
      makananFavorit: makananFavorit ?? this.makananFavorit,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AnimalModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'AnimalModel(id: $id, nama: $nama)';
}