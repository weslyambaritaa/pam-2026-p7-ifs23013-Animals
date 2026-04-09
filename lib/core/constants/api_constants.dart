// lib/core/constants/api_constants.dart

/// Konstanta untuk konfigurasi API
class ApiConstants {
  ApiConstants._();

  /// Base URL API Delcom Plants
  /// Modifikasi username `ifs23013` sesuai dengan username kamu.
  static const String baseUrl =
      'https://pam-2026-p4-ifs23013-be.weslyambaritaa.fun:8080';

  static const String baseUrlPlant =
      'https://pam-2026-p4-ifs18005-be.delcom.org:8080/';

  /// Endpoint plants
  static const String plants = '/plants';
  static const String animals = '/animals';

  /// Endpoint detail / edit / delete plant by UUID
  static String plantById(String id) => '/plants/$id';
  static String animalById(String id) => '/animals/$id';
}