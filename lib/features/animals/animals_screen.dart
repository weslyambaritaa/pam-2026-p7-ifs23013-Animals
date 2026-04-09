// lib/features/animals/animals_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../data/models/animal_model.dart';
import '../../providers/animal_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';
import '../../core/constants/api_constants.dart';

class AnimalsScreen extends StatefulWidget {
  const AnimalsScreen({super.key});

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  @override
  void initState() {
    super.initState();
    // Muat data saat pertama kali layar dibuka
    // Menggunakan addPostFrameCallback agar tidak rebuild saat build berjalan
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimalProvider>().loadAnimals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AnimalProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: TopAppBarWidget(
            title: 'Animals',
            withSearch: true,
            searchQuery: provider.searchQuery,
            onSearchQueryChange: provider.updateSearchQuery,
          ),
          body: _buildBody(provider),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final added =
              await context.push<bool>(RouteConstants.animalsAdd);
              if (added == true && context.mounted) {
                provider.loadAnimals();
              }
            },
            tooltip: 'Tambah Tanaman',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildBody(AnimalProvider provider) {
    return switch (provider.status) {
      AnimalStatus.loading || AnimalStatus.initial => const LoadingWidget(),
      AnimalStatus.error => AppErrorWidget(
        message: provider.errorMessage,
        onRetry: () => provider.loadAnimals(),
      ),
      AnimalStatus.success => _AnimalsBody(
        animals: provider.animals,
        onOpen: (id) => context.go(RouteConstants.animalsDetail(id)),
      ),
    };
  }
}

class _AnimalsBody extends StatelessWidget {
  const _AnimalsBody({required this.animals, required this.onOpen});

  final List<AnimalModel> animals;
  final ValueChanged<String> onOpen; // ID bertipe String (UUID)

  @override
  Widget build(BuildContext context) {
    if (animals.isEmpty) {
      return Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Tidak ada data tanaman!',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<AnimalProvider>().loadAnimals(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: animals.length,
        itemBuilder: (context, index) {
          return _AnimalItemCard(
            animal: animals[index],
            onOpen: onOpen,
          );
        },
      ),
    );
  }
}

class _AnimalItemCard extends StatelessWidget {
  const _AnimalItemCard({required this.animal, required this.onOpen});

  final AnimalModel animal;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onOpen(animal.id!),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Gambar tanaman dari URL statis API (/static/animals/...)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  // Gunakan baseUrl dan arahkan ke endpoint yang tepat di backend
                  '${ApiConstants.baseUrl}/animals/${animal.id}/image',
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  headers: const {
                    // Jika endpoint image butuh bypass cache dari browser/network
                    "Connection": "Keep-Alive",
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 70,
                    height: 70,
                    color: colorScheme.primaryContainer,
                    child: Icon(Icons.eco, color: colorScheme.primary), // Catatan: kamu bisa ubah Icons.eco jadi Icons.pets
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SizedBox(
                      width: 70,
                      height: 70,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Nama dan deskripsi
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animal.nama,
                      style:
                      Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      animal.deskripsi,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}