// lib/features/plants/plants_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../core/constants/api_constants.dart'; // Tambahkan import ini
import '../../data/models/plant_model.dart';
import '../../providers/plant_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> {
  @override
  void initState() {
    super.initState();
    // Muat data saat pertama kali layar dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlantProvider>().loadPlants();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlantProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: TopAppBarWidget(
            title: 'Plants',
            withSearch: true,
            searchQuery: provider.searchQuery,
            onSearchQueryChange: provider.updateSearchQuery,
          ),
          body: _buildBody(provider),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final added =
              await context.push<bool>(RouteConstants.plantsAdd);
              if (added == true && context.mounted) {
                provider.loadPlants();
              }
            },
            tooltip: 'Tambah Tanaman',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildBody(PlantProvider provider) {
    return switch (provider.status) {
      PlantStatus.loading || PlantStatus.initial => const LoadingWidget(),
      PlantStatus.error => AppErrorWidget(
        message: provider.errorMessage,
        onRetry: () => provider.loadPlants(),
      ),
      PlantStatus.success => _PlantsBody(
        plants: provider.plants,
        onOpen: (id) => context.go(RouteConstants.plantsDetail(id)),
      ),
    };
  }
}

class _PlantsBody extends StatelessWidget {
  const _PlantsBody({required this.plants, required this.onOpen});

  final List<PlantModel> plants;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    if (plants.isEmpty) {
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
      onRefresh: () => context.read<PlantProvider>().loadPlants(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: plants.length,
        itemBuilder: (context, index) {
          return _PlantItemCard(
            plant: plants[index],
            onOpen: onOpen,
          );
        },
      ),
    );
  }
}

class _PlantItemCard extends StatelessWidget {
  const _PlantItemCard({required this.plant, required this.onOpen});

  final PlantModel plant;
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
        onTap: () => onOpen(plant.id!),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Gambar tanaman menggunakan baseUrlPlant dan endpoint image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  '${ApiConstants.baseUrlPlant}/plants/${plant.id}/image', // PERBAIKAN: Gunakan baseUrlPlant
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  headers: const {
                    "Connection": "Keep-Alive",
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 70,
                    height: 70,
                    color: colorScheme.primaryContainer,
                    child: Icon(Icons.eco, color: colorScheme.primary),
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
                      plant.nama,
                      style:
                      Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plant.deskripsi,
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