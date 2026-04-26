Plan:
1. Move `_walletGradients` from `lib/screens/discounts_screen.dart` to `lib/config/constants.dart` as `AppColors.walletGradients`.
2. Update `lib/screens/discounts_screen.dart` to use `AppColors.walletGradients`.
3. In `lib/screens/add_discount_screen.dart`:
   - Initialize `_colorIndex` in `initState` to `widget.existing?.colorIndex` or pick a random one.
   - Maintain a list of `_unusedColors` to ensure random picking without repetition until all colors have been picked.
   - Add a button in the top right, inline with the header (`Configurar Tarjeta` / `Añadir Tarjeta`). We will wrap the `Text` in a `Row` and put an `IconButton` (or `BouncingWidget` with a colored container) on the right side.
   - When tapped, pick a random index from `_unusedColors` and update `_colorIndex`.
   - On `_save()`, assign `discount.colorIndex = _colorIndex`.
