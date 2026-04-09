// test/unit/animal_provider_test.dart

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p7_2026_ifs23013/data/models/api_response_model.dart';
import 'package:pam_p7_2026_ifs23013/data/models/animal_model.dart';
import 'package:pam_p7_2026_ifs23013/data/services/animal_repository.dart';
import 'package:pam_p7_2026_ifs23013/providers/animal_provider.dart';
import 'dart:typed_data';

/// Repository palsu (mock) untuk keperluan pengujian
/// Tidak melakukan HTTP request sungguhan
class MockAnimalRepository extends AnimalRepository {
  MockAnimalRepository({
    required this.mockAnimals,
    this.shouldFail = false,
  });

  final List<AnimalModel> mockAnimals;
  final bool shouldFail;

  @override
  Future<ApiResponse<List<AnimalModel>>> getAnimals({String search = ''}) async {
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal terhubung ke server.',
      );
    }
    return ApiResponse(success: true, message: 'OK', data: mockAnimals);
  }

  @override
  Future<ApiResponse<String>> createAnimal({
    required String nama,
    required String deskripsi,
    required String habitat,
    required String makananFavorit,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal menambahkan data.',
      );
    }
    return const ApiResponse(
      success: true,
      message: 'OK',
      data: 'new-uuid-1234',
    );
  }

  @override
  Future<ApiResponse<void>> deleteAnimal(String id) async {
    if (shouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Gagal menghapus data.',
      );
    }
    return const ApiResponse(success: true, message: 'OK');
  }
}

void main() {
  const testAnimals = [
    AnimalModel(
        id: 'uuid-wortel',
        nama: 'Wortel',
        gambar: 'https://host/static/animals/wortel.png',
        deskripsi: 'desc',
        habitat: 'habitat',
        makananFavorit: 'efek'),
    AnimalModel(
        id: 'uuid-tomat',
        nama: 'Tomat',
        gambar: 'https://host/static/animals/tomat.png',
        deskripsi: 'desc',
        habitat: 'habitat',
        makananFavorit: 'efek'),
  ];

  group('AnimalProvider', () {
    late AnimalProvider provider;

    setUp(() {
      provider = AnimalProvider(
        repository: MockAnimalRepository(mockAnimals: testAnimals),
      );
    });

    tearDown(() {
      provider.dispose();
    });

    test('status awal adalah initial', () {
      expect(provider.status, equals(AnimalStatus.initial));
    });

    test('loadAnimals berhasil mengubah status ke success', () async {
      await provider.loadAnimals();
      expect(provider.status, equals(AnimalStatus.success));
      expect(provider.animals.length, equals(2));
    });

    test('loadAnimals gagal mengubah status ke error', () async {
      provider = AnimalProvider(
        repository: MockAnimalRepository(
          mockAnimals: [],
          shouldFail: true,
        ),
      );
      await provider.loadAnimals();
      expect(provider.status, equals(AnimalStatus.error));
      expect(provider.errorMessage, isNotEmpty);
    });

    test('updateSearchQuery memfilter daftar tanaman', () async {
      await provider.loadAnimals();
      provider.updateSearchQuery('wortel');
      expect(provider.animals.length, equals(1));
      expect(provider.animals.first.nama, equals('Wortel'));
    });

    test('updateSearchQuery kosong menampilkan semua tanaman', () async {
      await provider.loadAnimals();
      provider.updateSearchQuery('wortel');
      provider.updateSearchQuery('');
      expect(provider.animals.length, equals(2));
    });

    test('removeAnimal berhasil menghapus tanaman dari list', () async {
      await provider.loadAnimals();
      final success = await provider.removeAnimal('uuid-wortel');
      expect(success, isTrue);
      expect(provider.animals.any((p) => p.id == 'uuid-wortel'), isFalse);
    });
  });
}