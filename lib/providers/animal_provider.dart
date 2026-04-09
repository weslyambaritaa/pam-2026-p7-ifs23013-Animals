// lib/providers/animal_provider.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../data/models/animal_model.dart';
import '../data/services/animal_repository.dart';

enum AnimalStatus { initial, loading, success, error }

class AnimalProvider extends ChangeNotifier {
  AnimalProvider({AnimalRepository? repository})
      : _repository = repository ?? AnimalRepository();

  final AnimalRepository _repository;

  AnimalStatus _status = AnimalStatus.initial;
  List<AnimalModel> _animals = [];
  AnimalModel? _selectedAnimal;
  String _errorMessage = '';
  String _searchQuery = '';

  AnimalStatus get status => _status;
  AnimalModel? get selectedAnimal => _selectedAnimal;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<AnimalModel> get animals {
    if (_searchQuery.isEmpty) return List.unmodifiable(_animals);
    return _animals
        .where((p) => p.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> loadAnimals() async {
    _setStatus(AnimalStatus.loading);
    final result = await _repository.getAnimals();
    if (result.success && result.data != null) {
      _animals = result.data!;
      _setStatus(AnimalStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(AnimalStatus.error);
    }
  }

  Future<void> loadAnimalById(String id) async {
    _setStatus(AnimalStatus.loading);
    final result = await _repository.getAnimalById(id);
    if (result.success && result.data != null) {
      _selectedAnimal = result.data;
      _setStatus(AnimalStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(AnimalStatus.error);
    }
  }

  // imageFile  → mobile (Android/iOS)
  // imageBytes → web
  Future<bool> addAnimal({
    required String nama,
    required String deskripsi,
    required String habitat,
    required String makananFavorit,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    _setStatus(AnimalStatus.loading);
    final result = await _repository.createAnimal(
      nama: nama,
      deskripsi: deskripsi,
      habitat: habitat,
      makananFavorit: makananFavorit,
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );
    if (result.success) {
      await loadAnimals();
      return true;
    }
    _errorMessage = result.message;
    _setStatus(AnimalStatus.error);
    return false;
  }

  // imageFile  → mobile (Android/iOS)
  // imageBytes → web
  // null di keduanya = server pertahankan gambar lama
  Future<bool> editAnimal({
    required String id,
    required String nama,
    required String deskripsi,
    required String habitat,
    required String makananFavorit,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    _setStatus(AnimalStatus.loading);
    final result = await _repository.updateAnimal(
      id: id,
      nama: nama,
      deskripsi: deskripsi,
      habitat: habitat,
      makananFavorit: makananFavorit,
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );
    if (result.success) {
      await loadAnimalById(id);
      return true;
    }
    _errorMessage = result.message;
    _setStatus(AnimalStatus.error);
    return false;
  }

  Future<bool> removeAnimal(String id) async {
    _setStatus(AnimalStatus.loading);
    final result = await _repository.deleteAnimal(id);
    if (result.success) {
      _animals.removeWhere((p) => p.id == id);
      _setStatus(AnimalStatus.success);
      return true;
    }
    _errorMessage = result.message;
    _setStatus(AnimalStatus.error);
    return false;
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSelectedAnimal() {
    _selectedAnimal = null;
    notifyListeners();
  }

  void _setStatus(AnimalStatus status) {
    _status = status;
    notifyListeners();
  }
}