// lib/data/services/animal_repository.dart

import 'dart:io';
import 'dart:typed_data';
import '../models/animal_model.dart';
import '../models/api_response_model.dart';
import 'animal_service.dart';

class AnimalRepository {
  AnimalRepository({AnimalService? service})
      : _service = service ?? AnimalService();

  final AnimalService _service;

  Future<ApiResponse<List<AnimalModel>>> getAnimals({String search = ''}) async {
    try {
      return await _service.getAnimals(search: search);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<AnimalModel>> getAnimalById(String id) async {
    try {
      return await _service.getAnimalById(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<String>> createAnimal({
    required String nama,
    required String deskripsi,
    required String habitat,
    required String makananFavorit,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    try {
      return await _service.createAnimal(
        nama: nama,
        deskripsi: deskripsi,
        habitat: habitat,
        makananFavorit: makananFavorit,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<void>> updateAnimal({
    required String id,
    required String nama,
    required String deskripsi,
    required String habitat,
    required String makananFavorit,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    try {
      return await _service.updateAnimal(
        id: id,
        nama: nama,
        deskripsi: deskripsi,
        habitat: habitat,
        makananFavorit: makananFavorit,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<void>> deleteAnimal(String id) async {
    try {
      return await _service.deleteAnimal(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }
}