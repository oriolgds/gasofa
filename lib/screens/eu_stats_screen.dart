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
  final ScrollController _scrollController = ScrollController();
  bool _isAscending = false;

  @override
  void initState() {
    super.initState();
    _taxTabController = TabController(length: 2, vsync: this);
    _fuelTabController = TabController(length: 2, vsync: this);

    _taxTabController.addListener(() => setState(() {}));
    _fuelTabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _taxTabController.dispose();
    _fuelTabController.dispose();
    _scrollController.dispose();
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
        actions: [
          IconButton(
            onPressed: () => setState(() => _isAscending = !_isAscending),
            icon: Icon(
              _isAscending ? Icons.south_rounded : Icons.north_rounded,
              color: theme.colorScheme.primary,
            ),
            tooltip: _isAscending ? 'Orden ascendente' : 'Orden descendente',
          ),
          const SizedBox(width: 8),
        ],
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
                      child: _buildCurrentStatsList(provider, theme),
                    ),
                  ],
                ),
    );
  }

  Widget _buildCurrentStatsList(EuStatsProvider provider, ThemeData theme) {
    final stats = _taxTabController.index == 0 
        ? provider.statsWithTaxes 
        : provider.statsWithoutTaxes;
    final isGasoline = _fuelTabController.index == 0;
    
    return _buildStatsList(stats, isGasoline, theme);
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
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      padding: const EdgeInsets.all(5),
      height: 52,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(120),
        borderRadius: BorderRadius.circular(20),
      ),
      child: TabBar(
        controller: _taxTabController,
        onTap: (index) {
          setState(() {});
        },
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        dividerColor: Colors.transparent,
        labelColor: theme.colorScheme.primary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 13,
          letterSpacing: 0.2,
        ),
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant.withAlpha(180),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        tabs: const [
          Tab(text: 'CON IMPUESTOS'),
          Tab(text: 'SIN IMPUESTOS'),
        ],
      ),
    );
  }

  Widget _buildFuelTabs(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      child: TabBar(
        controller: _fuelTabController,
        onTap: (_) => setState(() {}),
        isScrollable: false,
        dividerColor: Colors.transparent,
        indicatorColor: theme.colorScheme.primary,
        indicatorWeight: 3.5,
        indicatorSize: TabBarIndicatorSize.label,
        labelPadding: const EdgeInsets.only(bottom: 8),
        labelColor: theme.colorScheme.primary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 16,
          letterSpacing: 0.8,
        ),
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant.withAlpha(140),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
        tabs: const [
          Tab(text: 'GASOLINA 95'),
          Tab(text: 'DIÉSEL'),
        ],
      ),
    );
  }



  Widget _buildInfoBanner(String date, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withAlpha(100),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Precios medios al consumidor en la Unión Europea. Valores expresados en € / litro.',
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fecha del boletín oficial: $date',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
      return _isAscending ? valA.compareTo(valB) : valB.compareTo(valA);
    });

    final prices = sortedStats.map((e) => isGasoline ? e.gasoline95Price : e.dieselPrice).toList();
    final maxPrice = prices.isNotEmpty ? prices.reduce((a, b) => a > b ? a : b) : 1.0;
    final displayMaxPrice = maxPrice > 0 ? maxPrice : 1.0;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: sortedStats.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          final provider = context.read<EuStatsProvider>();
          final date = provider.reportDate;
          if (date == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildInfoBanner(date, theme),
          );
        }
        
        final realIndex = index - 1;
        final stat = sortedStats[realIndex];
        final price = isGasoline ? stat.gasoline95Price : stat.dieselPrice;
        final isSpain = stat.countryName == 'Spain';
        
        // Calculate the percentage relative to the max price
        final normalizedPercentage = (price / displayMaxPrice).clamp(0.0, 1.0);
        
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
                        '$index. ',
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
