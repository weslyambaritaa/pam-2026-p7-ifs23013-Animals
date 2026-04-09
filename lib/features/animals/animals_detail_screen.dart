// lib/features/animals/animals_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../providers/animal_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';
import '../../data/models/animal_model.dart';

class AnimalsDetailScreen extends StatefulWidget {
  const AnimalsDetailScreen({super.key, required this.animalId});

  /// UUID tanaman, contoh: "550e8400-e29b-41d4-a716-446655440000"
  final String animalId;

  @override
  State<AnimalsDetailScreen> createState() => _AnimalsDetailScreenState();
}

class _AnimalsDetailScreenState extends State<AnimalsDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimalProvider>().loadAnimalById(widget.animalId);
    });
  }

  Future<void> _confirmDelete(
      BuildContext context, AnimalProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tanaman'),
        content:
        const Text('Apakah kamu yakin ingin menghapus tanaman ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await provider.removeAnimal(widget.animalId);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanaman berhasil dihapus.')),
        );
        context.go(RouteConstants.animals);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AnimalProvider>(
      builder: (context, provider, _) {
        if (provider.status == AnimalStatus.loading ||
            provider.status == AnimalStatus.initial) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Tanaman',
              showBackButton: true,
            ),
            body: const LoadingWidget(),
          );
        }

        if (provider.status == AnimalStatus.error) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Tanaman',
              showBackButton: true,
            ),
            body: AppErrorWidget(
              message: provider.errorMessage,
              onRetry: () => provider.loadAnimalById(widget.animalId),
            ),
          );
        }

        final animal = provider.selectedAnimal;
        if (animal == null) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Tanaman',
              showBackButton: true,
            ),
            body: const Center(child: Text('Data tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: TopAppBarWidget(
            title: animal.nama,
            showBackButton: true,
            menuItems: [
              TopAppBarMenuItem(
                text: 'Edit',
                icon: Icons.edit_outlined,
                onTap: () async {
                  final edited = await context.push<bool>(
                    RouteConstants.animalsEdit(animal.id!),
                  );
                  if (edited == true && context.mounted) {
                    provider.loadAnimalById(widget.animalId);
                  }
                },
              ),
              TopAppBarMenuItem(
                text: 'Hapus',
                icon: Icons.delete_outline,
                isDestructive: true,
                onTap: () => _confirmDelete(context, provider),
              ),
            ],
          ),
          body: _AnimalsDetailBody(animal: animal),
        );
      },
    );
  }
}

class _AnimalsDetailBody extends StatelessWidget {
  const _AnimalsDetailBody({required this.animal});

  final AnimalModel animal;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    animal.gambar,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 250,
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.eco,
                        size: 80,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  animal.nama,
                  style:
                  Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          _InfoCard(title: 'Deskripsi', content: animal.deskripsi),
          const SizedBox(height: 16),
          _InfoCard(title: 'Manfaat', content: animal.habitat),
          const SizedBox(height: 16),
          _InfoCard(title: 'Efek Samping', content: animal.makananFavorit),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 4,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Divider(height: 16),
            Text(
              content,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}