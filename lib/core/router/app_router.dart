// lib/core/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/home_screen.dart';
import '../../features/plants/plants_add_screen.dart';
import '../../features/plants/plants_detail_screen.dart';
import '../../features/plants/plants_edit_screen.dart';
import '../../features/plants/plants_screen.dart';
import '../../features/animals/animals_add_screen.dart';
import '../../features/animals/animals_detail_screen.dart';
import '../../features/animals/animals_edit_screen.dart';
import '../../features/animals/animals_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../constants/route_constants.dart';
import '../../shared/widgets/bottom_nav_widget.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RouteConstants.home,
  routes: [
    // ShellRoute menampilkan BottomNav untuk halaman utama
    ShellRoute(
      builder: (context, state, child) {
        return MainShell(child: child);
      },
      routes: [
        GoRoute(
          path: RouteConstants.home,
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: RouteConstants.plants,
          builder: (context, state) => const PlantsScreen(),
        ),
        GoRoute(
          path: RouteConstants.animals,
          builder: (context, state) => const AnimalsScreen(),
        ),
        GoRoute(
          path: RouteConstants.profile,
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),

    // Route di luar ShellRoute agar tidak menampilkan BottomNav
    GoRoute(
      path: '/plants/add',
      builder: (context, state) => const PlantsAddScreen(),
    ),
    GoRoute(
      path: '/plants/:id',
      builder: (context, state) {
        // ID bertipe String (UUID)
        final id = state.pathParameters['id'] ?? '';
        return PlantsDetailScreen(plantId: id);
      },
    ),
    GoRoute(
      path: '/plants/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return PlantsEditScreen(plantId: id);
      },
    ),
    GoRoute(
      path: '/animals/add',
      builder: (context, state) => const AnimalsAddScreen(),
    ),
    GoRoute(
      path: '/animals/:id',
      builder: (context, state) {
        // ID bertipe String (UUID)
        final id = state.pathParameters['id'] ?? '';
        return AnimalsDetailScreen(animalId: id);
      },
    ),
    GoRoute(
      path: '/animals/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return AnimalsEditScreen(animalId: id);
      },
    ),
  ],
);

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavWidget(child: child),
    );
  }
}