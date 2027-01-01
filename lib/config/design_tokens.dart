import 'package:material_ui/material_ui.dart';

/// Shared visual tokens for the Material 3 interface.
class AppDesign {
  static const double screenPadding = 20;
  static const double sectionSpacing = 24;
  static const double cardRadius = 24;
  static const double controlRadius = 16;
  static const double chipRadius = 20;

  static const EdgeInsets screenPaddingInsets = EdgeInsets.all(screenPadding);
  static const EdgeInsets cardPadding = EdgeInsets.all(20);
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(
    horizontal: screenPadding,
  );

  static const Duration shortAnimation = Duration(milliseconds: 180);
  static const Duration mediumAnimation = Duration(milliseconds: 300);

  static Radius radius(double value) => Radius.circular(value);

  static BorderRadius rounded(double value) =>
      BorderRadius.all(Radius.circular(value));

  static BoxBorder outline(Color color) => Border.all(color: color);
}
