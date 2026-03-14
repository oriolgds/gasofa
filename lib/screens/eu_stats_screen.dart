import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/eu_stats_provider.dart';
import '../models/eu_stat.dart';

class EuStatsScreen extends StatefulWidget {
  const EuStatsScreen({super.key});

  @override
  State<EuStatsScreen> createState() => _EuStatsScreenState();
}

class _EuStatsScreenState extends State<EuStatsScreen> with TickerProviderStateMixin {
  late TabController _taxTabController;
  late TabController _fuelTabController;

  @override
  void initState() {
    super.initState();
    _taxTabController = TabController(length: 2, vsync: this);
    _fuelTabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _taxTabController.dispose();
    _fuelTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<EuStatsProvider>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Estadísticas UE'),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: theme.colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? _buildErrorView(provider, theme)
              : Column(
                  children: [
                    _buildTaxTabs(theme),
                    _buildFuelTabs(theme),
                    Expanded(
                      child: TabBarView(
                        controller: _taxTabController,
                        physics: const NeverScrollableScrollPhysics(), // Handle navigation through tabs only
                        children: [
                          _buildFuelTabBarView(provider.statsWithTaxes, theme),
                          _buildFuelTabBarView(provider.statsWithoutTaxes, theme),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildErrorView(EuStatsProvider provider, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 60, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'No se pudieron cargar los datos.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              provider.error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.fetchData(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaxTabs(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _taxTabController,
        onTap: (_) => setState(() {}),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        dividerColor: Colors.transparent,
        labelColor: theme.colorScheme.onSurface,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
        tabs: const [
          Tab(text: 'Con Impuestos'),
          Tab(text: 'Sin Impuestos'),
        ],
      ),
    );
  }

  Widget _buildFuelTabs(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TabBar(
        controller: _fuelTabController,
        onTap: (_) => setState(() {}),
        isScrollable: false,
        dividerColor: theme.colorScheme.outlineVariant,
        indicatorColor: theme.colorScheme.primary,
        indicatorWeight: 3,
        labelColor: theme.colorScheme.primary,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
        tabs: const [
          Tab(text: 'Gasolina 95'),
          Tab(text: 'Diésel'),
        ],
      ),
    );
  }

  Widget _buildFuelTabBarView(List<EuStat> stats, ThemeData theme) {
    return TabBarView(
      controller: _fuelTabController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatsList(stats, true, theme),
        _buildStatsList(stats, false, theme),
      ],
    );
  }

  Widget _buildStatsList(List<EuStat> stats, bool isGasoline, ThemeData theme) {
    if (stats.isEmpty) {
      return const Center(child: Text('No hay datos disponibles'));
    }

    final sortedStats = List<EuStat>.from(stats);
    sortedStats.sort((a, b) {
      final valA = isGasoline ? a.gasoline95Price : a.dieselPrice;
      final valB = isGasoline ? b.gasoline95Price : b.dieselPrice;
      return valB.compareTo(valA); // Highest price first
    });

    final maxPrice = sortedStats.map((e) => isGasoline ? e.gasoline95Price : e.dieselPrice).reduce((a, b) => a > b ? a : b);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: sortedStats.length,
      itemBuilder: (context, index) {
        final stat = sortedStats[index];
        final price = isGasoline ? stat.gasoline95Price : stat.dieselPrice;
        final isSpain = stat.countryName == 'Spain';
        
        // Calculate the percentage relative to the max price
        final normalizedPercentage = maxPrice > 0 ? (price / maxPrice) : 0.0;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSpain 
                ? theme.colorScheme.primaryContainer.withAlpha(200)
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSpain 
                  ? theme.colorScheme.primary 
                  : theme.colorScheme.outlineVariant.withAlpha(100),
              width: isSpain ? 2 : 1,
            ),
            boxShadow: [
              if (isSpain)
                BoxShadow(
                  color: theme.colorScheme.primary.withAlpha(40),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '${index + 1}. ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isSpain ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        stat.flagEmoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        stat.localizedName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSpain ? FontWeight.w800 : FontWeight.w600,
                          color: isSpain ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    price > 0.0 ? '${price.toStringAsFixed(3)} €' : 'N/A',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isSpain ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Container(
                        height: 6,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        height: 6,
                        width: constraints.maxWidth * normalizedPercentage,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isSpain
                              ? [theme.colorScheme.primary, theme.colorScheme.secondary]
                              : [theme.colorScheme.primary.withAlpha(150), theme.colorScheme.primary.withAlpha(200)],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
