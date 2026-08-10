import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/models/gas_station.dart';
import 'package:gasofa/models/fuel_type.dart';
import 'package:gasofa/services/ai_copilot_service.dart';
import 'package:gasofa/services/route_service.dart';
import 'package:gasofa/models/user_discount.dart';

void main() {
  group('AiCopilotService.calculateMultiStopStrategy', () {
    late AiCopilotService copilot;

    setUp(() {
      copilot = AiCopilotService();
    });

    test(
      'Case 1: Barcelona-Paris (Long trip) successfully plans multiple stops',
      () {
        final double routeDistance = 1035.0; // Barcelona - Paris approx.
        final double tankCapacity = 50.0;
        final double consumption = 6.5; // L/100km. Max range = 769 km.
        final double currentFuelFraction =
            0.5; // 25L, initial range = 384.6 km.

        // Mock candidate stations along the route
        final List<StationOnRoute> candidates = [
          StationOnRoute(
            station: GasStation(
              id: '1',
              name: 'Station A',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.65},
            ),
            extraDistanceKm: 0.5,
            distanceFromOriginKm: 250.0, // well within initial range
          ),
          StationOnRoute(
            station: GasStation(
              id: '2',
              name: 'Station B',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.55},
            ),
            extraDistanceKm: 1.0,
            distanceFromOriginKm: 600.0, // reachable after refuel at Station A
          ),
          StationOnRoute(
            station: GasStation(
              id: '3',
              name: 'Station C',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.62},
            ),
            extraDistanceKm: 0.8,
            distanceFromOriginKm: 850.0, // reachable after refuel at Station B
          ),
        ];

        final strategy = copilot.calculateMultiStopStrategy(
          routeDistanceKm: routeDistance,
          tankCapacityLiters: tankCapacity,
          consumptionPer100km: consumption,
          currentFuelFraction: currentFuelFraction,
          candidateStations: candidates,
          fuelType: FuelType.gasolina95,
        );

        expect(strategy.numberOfStops, greaterThan(0));
        expect(strategy.isProfitable, isTrue);

        // Print stops to see the DP's beautiful decision
        print('--- Barcelona - Paris Stops Plan ---');
        for (final stop in strategy.stops) {
          print(
            'Stop at ${stop.station.name} (${stop.distanceFromOriginKm} km): '
            'Fill ${stop.litersToFill.toStringAsFixed(1)}L at ${stop.pricePerLiter} €/L. '
            'Cost: ${stop.cost.toStringAsFixed(2)} €',
          );
        }
        print(
          'Total stops: ${strategy.numberOfStops}, Total cost: ${strategy.totalCost.toStringAsFixed(2)} €',
        );
      },
    );

    test(
      'Case 2: Custom two-stop strategy (filling exact amount at start to reach cheaper end station)',
      () {
        final double routeDistance = 900.0;
        final double tankCapacity = 50.0;
        final double consumption = 10.0; // 10L/100km. Max range = 500 km.
        final double currentFuelFraction = 0.5; // 25L, initial range = 250 km.

        final List<StationOnRoute> candidates = [
          StationOnRoute(
            station: GasStation(
              id: '1',
              name: 'Expensive Start Station',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.80},
            ),
            extraDistanceKm: 0.1,
            distanceFromOriginKm: 100.0,
          ),
          StationOnRoute(
            station: GasStation(
              id: '2',
              name: 'Cheap End Station',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.20},
            ),
            extraDistanceKm: 0.2,
            distanceFromOriginKm: 450.0,
          ),
        ];

        final strategy = copilot.calculateMultiStopStrategy(
          routeDistanceKm: routeDistance,
          tankCapacityLiters: tankCapacity,
          consumptionPer100km: consumption,
          currentFuelFraction: currentFuelFraction,
          candidateStations: candidates,
          fuelType: FuelType.gasolina95,
        );

        // It should plan exactly 2 stops:
        // Stop 1: Expensive Start Station, fill exact amount to reach Cheap End Station safely.
        // Stop 2: Cheap End Station, fill up to full (because it is very cheap).
        expect(strategy.numberOfStops, equals(2));
        expect(
          strategy.stops[0].station.name,
          equals('Expensive Start Station'),
        );
        expect(strategy.stops[1].station.name, equals('Cheap End Station'));

        // Let's verify that the fill volume at the expensive station is lower than full tank,
        // and the fill volume at the cheap station is high.
        expect(strategy.stops[0].litersToFill, lessThan(40.0));
        expect(strategy.stops[1].litersToFill, greaterThan(35.0));

        print('--- Two-Stop Optimization Plan ---');
        for (final stop in strategy.stops) {
          print(
            'Stop at ${stop.station.name} (${stop.distanceFromOriginKm} km): '
            'Fill ${stop.litersToFill.toStringAsFixed(1)}L at ${stop.pricePerLiter} €/L. '
            'Cost: ${stop.cost.toStringAsFixed(2)} €',
          );
        }
        print(
          'Total stops: ${strategy.numberOfStops}, Total cost: ${strategy.totalCost.toStringAsFixed(2)} €',
        );
      },
    );

    test(
      'Case 3: Round-trip strategy successfully plans stops for both outbound and return legs',
      () {
        final double routeDistance = 400.0; // Round trip total is 800.0 km
        final double tankCapacity = 50.0;
        final double consumption = 10.0; // 10L/100km. Max range = 500 km.
        final double currentFuelFraction = 0.5; // 25L, initial range = 250 km.

        final List<StationOnRoute> candidates = [
          StationOnRoute(
            station: GasStation(
              id: '1',
              name: 'Midway Station',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.50},
            ),
            extraDistanceKm: 0.0,
            distanceFromOriginKm: 200.0,
          ),
        ];

        final strategy = copilot.calculateMultiStopStrategy(
          routeDistanceKm: routeDistance,
          tankCapacityLiters: tankCapacity,
          consumptionPer100km: consumption,
          currentFuelFraction: currentFuelFraction,
          candidateStations: candidates,
          fuelType: FuelType.gasolina95,
          isRoundTrip: true,
        );

        // Total distance is 800km. Initial fuel is enough for 250km.
        // 1. Must stop at Midway Station at 200.0km (outbound leg) to refuel.
        // 2. Destination is at 400.0km. Return leg returns to origin.
        // 3. Midway Station is at 600.0km on the return leg.
        // The solver will plan stops to satisfy range limits and return to the origin.
        expect(strategy.numberOfStops, greaterThan(0));
        expect(strategy.isProfitable, isTrue);

        print('--- Round-Trip Optimization Plan ---');
        for (final stop in strategy.stops) {
          final direction = stop.distanceFromOriginKm > routeDistance
              ? 'Vuelta'
              : 'Ida';
          print(
            'Stop at ${stop.station.name} (${stop.distanceFromOriginKm} km, $direction): '
            'Fill ${stop.litersToFill.toStringAsFixed(1)}L at ${stop.pricePerLiter} €/L. '
            'Cost: ${stop.cost.toStringAsFixed(2)} €',
          );
        }
        print(
          'Total stops: ${strategy.numberOfStops}, Total cost: ${strategy.totalCost.toStringAsFixed(2)} €',
        );
      },
    );

    test(
      'Case 4: Wallet discounts are taken into account in the refuel strategy',
      () {
        final double routeDistance = 500.0;
        final double tankCapacity = 50.0;
        final double consumption = 10.0; // range 500 km
        final double currentFuelFraction =
            0.4; // 20L, range 200 km (needs stop)

        // Midway station has high raw price (1.80) but a discount rule that gives a huge discount (0.45 euros/liter)
        // making it cheap (1.35).
        final station = GasStation(
          id: '1',
          name: 'Midway Discount Station',
          address: '',
          postalCode: '',
          locality: '',
          municipality: '',
          province: '',
          municipioId: '',
          latitude: 0,
          longitude: 0,
          schedule: '24H',
          prices: {FuelType.gasolina95: 1.80},
        );

        final List<StationOnRoute> candidates = [
          StationOnRoute(
            station: station,
            extraDistanceKm: 0.0,
            distanceFromOriginKm: 150.0,
          ),
        ];

        final List<UserDiscount> userDiscounts = [
          UserDiscount(
            title: 'My Custom Discount',
            isPercentage: false,
            amount: 45.0, // 45 cents (0.45 euros) discount
            stationIds: ['1'],
            isEnabled: true,
          ),
        ];

        // If we calculate the strategy without discounts, it will use 1.80
        final strategyNoDiscount = copilot.calculateMultiStopStrategy(
          routeDistanceKm: routeDistance,
          tankCapacityLiters: tankCapacity,
          consumptionPer100km: consumption,
          currentFuelFraction: currentFuelFraction,
          candidateStations: candidates,
          fuelType: FuelType.gasolina95,
          userDiscounts: [],
        );

        // If we calculate with discounts, it should use 1.35
        final strategyWithDiscount = copilot.calculateMultiStopStrategy(
          routeDistanceKm: routeDistance,
          tankCapacityLiters: tankCapacity,
          consumptionPer100km: consumption,
          currentFuelFraction: currentFuelFraction,
          candidateStations: candidates,
          fuelType: FuelType.gasolina95,
          userDiscounts: userDiscounts,
        );

        expect(strategyNoDiscount.stops[0].pricePerLiter, equals(1.80));
        expect(strategyWithDiscount.stops[0].pricePerLiter, equals(1.35));
        expect(
          strategyWithDiscount.totalCost,
          lessThan(strategyNoDiscount.totalCost),
        );

        print('--- Wallet Discount Test ---');
        print(
          'Without discount: ${strategyNoDiscount.stops[0].pricePerLiter} €/L, Cost: ${strategyNoDiscount.totalCost} €',
        );
        print(
          'With discount: ${strategyWithDiscount.stops[0].pricePerLiter} €/L, Cost: ${strategyWithDiscount.totalCost} €',
        );
      },
    );

    test(
      'Case 5: Barcelona-Marseille (Cross-border) fills to max in Spain before crossing to France and avoids French stops',
      () {
        final double routeDistance = 500.0;
        final double tankCapacity = 50.0;
        final double consumption = 6.5;
        final double currentFuelFraction = 0.5; // 25L, initial range = 384.6 km

        final List<StationOnRoute> candidates = [
          StationOnRoute(
            station: GasStation(
              id: '1',
              name: 'Barcelona Start Station',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.40},
            ),
            extraDistanceKm: 0.1,
            distanceFromOriginKm: 5.0,
          ),
          StationOnRoute(
            station: GasStation(
              id: '2',
              name: 'La Jonquera Border (Spain)',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.42},
            ),
            extraDistanceKm: 0.2,
            distanceFromOriginKm: 150.0,
          ),
          StationOnRoute(
            station: GasStation(
              id: '3',
              name: 'Perpignan (France)',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.95},
            ),
            extraDistanceKm: 0.5,
            distanceFromOriginKm: 200.0,
          ),
          StationOnRoute(
            station: GasStation(
              id: '4',
              name: 'Montpellier (France)',
              address: '',
              postalCode: '',
              locality: '',
              municipality: '',
              province: '',
              municipioId: '',
              latitude: 0,
              longitude: 0,
              schedule: '24H',
              prices: {FuelType.gasolina95: 1.98},
            ),
            extraDistanceKm: 0.5,
            distanceFromOriginKm: 330.0,
          ),
        ];

        final strategy = copilot.calculateMultiStopStrategy(
          routeDistanceKm: routeDistance,
          tankCapacityLiters: tankCapacity,
          consumptionPer100km: consumption,
          currentFuelFraction: currentFuelFraction,
          candidateStations: candidates,
          fuelType: FuelType.gasolina95,
        );

        print('--- Barcelona - Marseille Stops Plan ---');
        for (final stop in strategy.stops) {
          print(
            'Stop at ${stop.station.name} (${stop.distanceFromOriginKm} km): '
            'Fill ${stop.litersToFill.toStringAsFixed(1)}L at ${stop.pricePerLiter} €/L. '
            'Cost: ${stop.cost.toStringAsFixed(2)} €',
          );
        }
        print(
          'Total stops: ${strategy.numberOfStops}, Total cost: ${strategy.totalCost.toStringAsFixed(2)} €',
        );

        // Verify that stops are only made in Spain (Station 1 or Station 2) and NONE in France (Station 3 or 4)
        final frenchStops = strategy.stops.where(
          (s) => s.station.name.contains('France') || s.pricePerLiter > 1.80,
        );
        expect(frenchStops, isEmpty);
        expect(strategy.numberOfStops, greaterThan(0));
        expect(strategy.stops.last.pricePerLiter, lessThan(1.50));
      },
    );
  });
}

