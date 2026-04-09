// test/widget/animals_screen_test.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pam_p7_2026_ifs23013/core/theme/app_theme.dart';
import 'package:pam_p7_2026_ifs23013/core/theme/theme_notifier.dart';
import 'package:pam_p7_2026_ifs23013/data/models/api_response_model.dart';
import 'package:pam_p7_2026_ifs23013/data/models/animal_model.dart';
import 'package:pam_p7_2026_ifs23013/data/services/animal_repository.dart';
import 'package:pam_p7_2026_ifs23013/features/animals/animals_screen.dart';
import 'package:pam_p7_2026_ifs23013/providers/animal_provider.dart';

class MockAnimalRepository extends AnimalRepository {
  final List<AnimalModel> animals;
  MockAnimalRepository(this.animals);

  @override
  Future<ApiResponse<List<AnimalModel>>> getAnimals({String search = ''}) async =>
      ApiResponse(success: true, message: 'OK', data: animals);
}

Widget buildAnimalsScreenTest(List<AnimalModel> animals) {
  final notifier = ThemeNotifier(initial: ThemeMode.light);
  final provider = AnimalProvider(
    repository: MockAnimalRepository(animals),
  );
  final router = GoRouter(
    initialLocation: '/animals',
    routes: [
      GoRoute(
        path: '/animals',
        builder: (_, __) => const AnimalsScreen(),
      ),
      GoRoute(
        path: '/animals/:id',
        builder: (_, __) => const SizedBox(),
      ),
      GoRoute(
        path: '/animals/add',
        builder: (_, __) => const SizedBox(),
      ),
    ],
  );

  return ThemeProvider(
    notifier: notifier,
    child: ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );
}

void main() {
  const testAnimals = [
    AnimalModel(
        id: 'uuid-wortel',
        nama: 'Wortel',
        gambar: 'https://host/static/animals/wortel.png',
        deskripsi: 'Sayuran berwarna oranye.',
        habitat: 'Baik untuk mata.',
        makananFavorit: 'Karotenemia.'),
    AnimalModel(
        id: 'uuid-tomat',
        nama: 'Tomat',
        gambar: 'https://host/static/animals/tomat.png',
        deskripsi: 'Buah merah segar.',
        habitat: 'Kaya antioksidan.',
        makananFavorit: 'Asam lambung.'),
  ];

  group('AnimalsScreen', () {
    testWidgets('menampilkan daftar tanaman dari API', (tester) async {
      await tester.pumpWidget(buildAnimalsScreenTest(testAnimals));
      await tester.pumpAndSettle();

      expect(find.text('Wortel'), findsOneWidget);
      expect(find.text('Tomat'), findsOneWidget);
    });

    testWidgets('menampilkan pesan kosong ketika tidak ada tanaman',
            (tester) async {
          await tester.pumpWidget(buildAnimalsScreenTest([]));
          await tester.pumpAndSettle();

          expect(find.text('Tidak ada data tanaman!'), findsOneWidget);
        });

    testWidgets('menampilkan tombol FAB untuk tambah tanaman',
            (tester) async {
          await tester.pumpWidget(buildAnimalsScreenTest(testAnimals));
          await tester.pumpAndSettle();

          expect(find.byType(FloatingActionButton), findsOneWidget);
          expect(find.byIcon(Icons.add), findsOneWidget);
        });

    testWidgets('menampilkan search icon di AppBar', (tester) async {
      await tester.pumpWidget(buildAnimalsScreenTest(testAnimals));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });
}