/// Circular badge with the fuel's official short name inside (e.g. "95",
/// "GLP"), used instead of generic fuel icons.
library;

import 'package:material_ui/material_ui.dart';

import '../models/fuel_type.dart';

class FuelBadge extends StatelessWidget {
  final FuelType fuel;
  final double size;

  const FuelBadge({super.key, required this.fuel, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fuel.color,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(size * 0.16),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              fuel.badge,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.42,
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
