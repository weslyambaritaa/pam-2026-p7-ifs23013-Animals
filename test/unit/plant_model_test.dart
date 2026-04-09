// test/unit/animal_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p7_2026_ifs23013/data/models/animal_model.dart';

void main() {
  group('AnimalModel', () {
    const uuid = '550e8400-e29b-41d4-a716-446655440000';

    const animal = AnimalModel(
      id: uuid,
      nama: 'Wortel',
      gambar:
      'https://pam-2026-p4-ifs23013-be.delcom.org:8080/static/animals/uuid.png',
      pathGambar: 'uploads/animals/uuid.png',
      deskripsi: 'Sayuran berwarna oranye.',
      habitat: 'Baik untuk kesehatan mata.',
      makananFavorit: 'Karotenemia jika berlebihan.',
    );

    test('membuat objek dengan semua field yang benar', () {
      expect(animal.id, equals(uuid));
      expect(animal.nama, equals('Wortel'));
      expect(animal.gambar, contains('/static/animals/'));
    });

    test('fromJson memetakan field dengan benar', () {
      final json = {
        'id': uuid,
        'nama': 'Wortel',
        'gambar':
        'https://pam-2026-p4-ifs23013-be.delcom.org:8080/static/animals/uuid.png',
        'pathGambar': 'uploads/animals/uuid.png',
        'deskripsi': 'Sayuran berwarna oranye.',
        'habitat': 'Baik untuk kesehatan mata.',
        'makananFavorit': 'Karotenemia jika berlebihan.',
      };
      final result = AnimalModel.fromJson(json);
      expect(result.id, equals(uuid));
      expect(result.nama, equals('Wortel'));
      expect(result.makananFavorit, equals('Karotenemia jika berlebihan.'));
      // gambar sudah berisi URL lengkap dari server
      expect(result.gambar, contains('http'));
    });

    test('copyWith mengubah hanya field yang diberikan', () {
      final updated = animal.copyWith(nama: 'Tomat');
      expect(updated.nama, equals('Tomat'));
      expect(updated.id, equals(animal.id));
      expect(updated.deskripsi, equals(animal.deskripsi));
    });

    test('dua objek dengan UUID yang sama dianggap equal', () {
      const other = AnimalModel(
        id: uuid,
        nama: 'Wortel Berbeda',
        gambar: 'https://example.com/lain.jpg',
        deskripsi: '-',
        habitat: '-',
        makananFavorit: '-',
      );
      expect(animal, equals(other));
    });

    test('toString menampilkan id dan nama animal', () {
      expect(animal.toString(), contains('Wortel'));
      expect(animal.toString(), contains(uuid));
    });
  });
}