/// Main shell with bottom navigation bar
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/fuel_type.dart';
import '../providers/gas_stations_provider.dart';
import '../widgets/fuel_picker_sheet.dart';
import 'list_screen.dart';
import 'map_screen.dart';
import 'favorites_screen.dart';
import 'about_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _navIndex = 0;
  bool _hideBottomNav = false;

  int get _pageIndex {
    if (_navIndex == 0) return 0;
    if (_navIndex == 1) return 1;
    if (_navIndex == 3) return 2;
    if (_navIndex == 4) return 3;
    return 0;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final provider = context.read<GasStationsProvider>();
    await provider.fetchUserLocation();
    await provider.fetchStations();
  }

  void _onNavTap(int index) {
    if (index == 2) {
      final provider = context.read<GasStationsProvider>();
      showFuelPickerSheet(context, provider);
      return;
    }
    setState(() => _navIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          IndexedStack(
            index: _pageIndex,
            children: [
              const ListScreenRedesigned(),
              FavoritesScreen(isActive: _pageIndex == 1),
              MapScreenRedesigned(
                onStationSelected: (isSelected) {
                  if (mounted && _hideBottomNav != isSelected) {
                    setState(() => _hideBottomNav = isSelected);
                  }
                },
              ),
              const AboutScreen(),
            ],
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            left: 0,
            right: 0,
            bottom: _hideBottomNav ? -120 : 0,
            child: _buildFloatingBottomNav(context),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBottomNav(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        return SafeArea(
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withAlpha(240),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(
                      theme.brightness == Brightness.dark ? 60 : 20,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withAlpha(50),
                  width: 1,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _NavItem(
                        icon: Icons.format_list_bulleted_rounded,
                        label: 'Lista',
                        selected: _navIndex == 0,
                        onTap: () => _onNavTap(0),
                      ),
                      _NavItem(
                        icon: Icons.favorite_rounded,
                        label: 'Favoritos',
                        selected: _navIndex == 1,
                        onTap: () => _onNavTap(1),
                      ),
                      // Spacer for the center button
                      const Expanded(child: SizedBox()),
                      _NavItem(
                        icon: Icons.map_outlined,
                        label: 'Mapa',
                        selected: _navIndex == 3,
                        onTap: () => _onNavTap(3),
                      ),
                      _NavItem(
                        icon: Icons.info_outline_rounded,
                        label: 'Info',
                        selected: _navIndex == 4,
                        onTap: () => _onNavTap(4),
                      ),
                    ],
                  ),
                  // The highlighted floating Fuel Selector exactly in the middle
                  Positioned(
                    top: -12, // Protrudes upwards
                    child: _FuelNavItem(
                      iconColor: _fuelCategoryColor(provider.selectedFuelType),
                      onTap: () => _onNavTap(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Map fuel type to its category color (for the floating icon)
  Color _fuelCategoryColor(FuelType fuel) {
    switch (fuel) {
      case FuelType.gasolina95:
      case FuelType.gasolina98:
        return const Color(0xFF5B8FC9);
      case FuelType.dieselA:
      case FuelType.dieselB:
      case FuelType.dieselPremium:
        return const Color(0xFFC49A3C);
      case FuelType.glp:
      case FuelType.gnc:
        return const Color(0xFF5EAD7D);
    }
  }
}

// ── Standard nav item ──────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.all(selected ? 10 : 6),
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primary.withAlpha(40)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Fuel selector nav item (centre) ────────────────────────────────────────

class _FuelNavItem extends StatelessWidget {
  final Color iconColor;
  final VoidCallback onTap;

  const _FuelNavItem({required this.iconColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: iconColor.withAlpha(60),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: iconColor.withAlpha(50),
            width: 2,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.local_gas_station_rounded,
            size: 28,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

