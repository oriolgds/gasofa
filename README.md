# ⛽ GASOFA
![GASOFA Banner](assets/readme/banner.png)

**GASOFA** is a premium, high-performance Flutter application designed to help users in Spain find the best fuel prices in real-time. With a sleek pastel design, intuitive navigation, and powerful features, GASOFA makes saving money at the pump a seamless experience.

[![Build Android AAB](https://github.com/oriolgds/gasofa/actions/workflows/android-build.yml/badge.svg)](https://github.com/oriolgds/gasofa/actions/workflows/android-build.yml)
---

## 🚀 Key Features

*   **📍 Intelligent Map View**: Explore gas stations nearby with interactive markers and real-time pricing directly on the map.
*   **📋 Smart List View**: Filter and sort stations by distance, price, or fuel type to find the best deal instantly.
*   **⭐ Favorites System**: Save your preferred stations for quick access and price tracking.
*   **🔄 Global Fuel Selector**: Switch between Diesel, Gasoline (95/98), LPG, and more globally across the entire app.
*   **🔍 Detailed Station Insights**: Access full addresses, operating hours, and precise locations for every station.
*   **🌓 Adaptive Theme**: Stunning light and dark modes with a pastel color palette.
*   **🛡️ Data Persistence**: Lightning-fast offline support and caching using Isar Database.

---

## 🏗️ Technical Architecture (Analysis of `lib/`)

The project follows a modular, service-oriented architecture designed for scalability and maintainability.

### 📂 Directory Structure

*   **`lib/screens/`**: UI entry points. Implements the **MainShell** (bottom navigation container) and specialized views like Map, List, and Station Details.
*   **`lib/services/`**: The core logic layer.
    *   `api_service.dart`: Handles communication with the Spanish Ministry of Industry (MITYC) data source.
    *   `database_service.dart`: Manages the **Isar** local database for high-speed caching of station data.
    *   `location_service.dart`: Provides real-time geolocation, distance calculations, and permission handling.
*   **`lib/providers/`**: State management using the **Provider** pattern. Centralizes the logic for fuel selection, station filtering, and data synchronization across the app.
*   **`lib/models/`**: Strongly typed data structures, including `GasStation` entities, `FuelType` enums, and Isar-compatible schemas.
*   **`lib/widgets/`**: Reusable UI components like `GasStationCard`, `FuelPickerSheet`, custom `PriceBadge`, and loading shimmers.
*   **`lib/config/`**: App-wide configuration, including the custom **Pastel Theme** tokens and global constants.

---

## 🛠️ Tech Stack

*   **Framework**: [Flutter](https://flutter.dev)
*   **State Management**: [Provider](https://pub.dev/packages/provider)
*   **Database**: [Isar](https://isar.dev) (High-performance NoSQL local database)
*   **Maps**: [flutter_map](https://pub.dev/packages/flutter_map) + OpenStreetMap
*   **Location**: [geolocator](https://pub.dev/packages/geolocator)
*   **Networking**: [http](https://pub.dev/packages/http)
*   **Icons**: [Cupertino Icons](https://pub.dev/packages/cupertino_icons)

---

## 🏁 Getting Started

### Prerequisites

*   Flutter SDK (v3.10.7 or higher)
*   Dart SDK
*   Android Studio / VS Code with Flutter extension

### Installation

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/oriolgds/gasofa.git
    ```
2.  **Navigate to the project directory**:
    ```bash
    cd gasofa
    ```
3.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
4.  **Generate Isar models**:
    ```bash
    flutter pub run build_runner build
    ```
5.  **Run the app**:
    ```bash
    flutter run
    ```

---

## 👤 Author

**Oriol GDS**
*   GitHub: [@oriolgds](https://github.com/oriolgds)

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
