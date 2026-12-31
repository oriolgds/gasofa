import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:gasofa/config/theme.dart';
import 'package:gasofa/models/country.dart';
import 'package:gasofa/providers/gas_stations_provider.dart';
import 'package:gasofa/screens/main_shell.dart';

class _TestGasStationsProvider extends GasStationsProvider {
  LoadingState _testLoadingState = LoadingState.loading;

  @override
  LoadingState get loadingState => _testLoadingState;

  @override
  Country get selectedCountry => Country.uk;

  void completeLoading() {
    _testLoadingState = LoadingState.loaded;
    notifyListeners();
  }
}

void main() {
  testWidgets(
    'fuel selector expands after loading and collapses after 8 seconds',
    (tester) async {
      final provider = _TestGasStationsProvider();
      addTearDown(provider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<GasStationsProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: GasofaTheme.light(),
            home: Scaffold(
              appBar: AppBar(
                title: const FuelAppBarButton(screenTitle: 'List'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('List'), findsOneWidget);
      expect(find.text('Petrol (E10)'), findsNothing);

      provider.completeLoading();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(find.text('Petrol (E10)'), findsOneWidget);
      expect(find.text('List'), findsNothing);

      await tester.pump(const Duration(seconds: 7));
      expect(find.text('Petrol (E10)'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(find.text('List'), findsOneWidget);
      expect(find.text('Petrol (E10)'), findsNothing);
    },
  );
}
