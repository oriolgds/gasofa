 <div align="center">
  <img src="assets/readme/banner.png" alt="GASOFA" width="100%">
</div>

<div align="center">

[![Build Android](https://github.com/oriolgds/gasofa/actions/workflows/android-build.yml/badge.svg)](https://github.com/oriolgds/gasofa/actions/workflows/android-build.yml)
[![Flutter](https://img.shields.io/badge/Flutter-Dart-54C5F8?logo=flutter&logoColor=white)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**Find cheaper fuel. Plan smarter trips. Spend less at the pump.**

[Website](https://gasofa.tech) · [Report a bug](https://github.com/oriolgds/gasofa/issues) · [Contribute](https://github.com/oriolgds/gasofa/pulls)

</div>

---

## About

GASOFA is an open-source fuel price companion built with Flutter.

It helps drivers find affordable fuel stations, compare prices, plan routes around cheaper stops and keep track of their favourite stations.

The goal is simple: make fuel prices easier to understand and help people spend less on every trip.

## Features

| Feature | Description |
|---|---|
| **Live fuel prices** | Browse fuel prices from stations across Spain. |
| **Interactive map** | Find nearby stations and compare prices on a map. |
| **Advanced filters** | Sort and filter by distance, price, fuel type and other criteria. |
| **Price history** | Explore historical prices and track how they change over time. |
| **Route planner** | Find fuel stations along your journey and compare possible detours. |
| **AI Copilot** | Get insights and recommendations to make better refuelling decisions. |
| **Discounts** | Explore official discount schemes and manage your own discount cards. |
| **Community reports** | Submit fuel price reports to help improve the information available to everyone. |
| **Offline caching** | Keep previously loaded station information available locally. |
| **European statistics** | Compare fuel prices and taxes across European countries. |

## Built with

GASOFA is built using Flutter and a collection of open-source tools.

| Technology | Purpose |
|---|---|
| [Flutter](https://flutter.dev) | Application framework |
| [Dart](https://dart.dev) | Programming language |
| [Provider](https://pub.dev/packages/provider) | State management |
| [Isar](https://isar.dev) | Local database and caching |
| [flutter_map](https://pub.dev/packages/flutter_map) | Interactive maps |
| [Geolocator](https://pub.dev/packages/geolocator) | Location services |
| [Firebase](https://firebase.google.com) | Analytics, crash reporting and remote configuration |
| [NVIDIA NIM](https://build.nvidia.com/) | AI-powered features |

## Getting started

Want to run GASOFA locally or contribute to its development?

### Requirements

- Flutter SDK compatible with Dart `^3.10.7`
- Dart SDK
- Android Studio or VS Code with Flutter support

### Installation

Clone the repository:

```bash
git clone https://github.com/oriolgds/gasofa.git
cd gasofa
```

Install dependencies:

```bash
flutter pub get
```

Set up the environment file:

```bash
cp .env.example .env
```

Configure any required environment values in `.env`. Never commit private credentials.

Run the application:

```bash
flutter run
```

## Project structure

The codebase is organised by application responsibility.

```text
lib/
├── config/       # Application configuration and themes
├── models/       # Data models and entities
├── providers/    # Application state management
├── screens/      # Application screens
├── services/     # APIs, database and business logic
└── widgets/      # Reusable UI components
```

## Data sources

Fuel station information is retrieved from public data services, including Spain's official fuel station information portal.

- [Geoportal de Gasolineras](https://geoportalgasolineras.es/)
- [Fuel price API documentation](api_precios_combustible_europa.md)
- [Historical price API documentation](historical-spain.md)

Prices and availability depend on the underlying data providers. Information may be delayed or incomplete.

## Contributing

GASOFA is open to contributions.

Whether you want to fix a bug, improve the interface, add a feature or suggest an idea, contributions are welcome.

1. Fork the repository.
2. Create a branch for your changes.
3. Make your changes.
4. Open a pull request describing what you changed and why.

For larger changes, opening an issue first is recommended so we can discuss the approach.

## License

GASOFA is licensed under the [MIT License](LICENSE).

You are free to use, modify and distribute the software, subject to the terms of the license.

---

<div align="center">

**Made with care by [@oriolgds](https://github.com/oriolgds).**

</div>
