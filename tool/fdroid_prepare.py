from pathlib import Path


PACKAGE_CACHE = Path(".pub-cache/hosted/pub.dev")


def find_package(name: str) -> Path:
    packages = list(PACKAGE_CACHE.glob(f"{name}-*"))
    if len(packages) != 1:
        raise SystemExit(
            f"Expected one cached {name} package, found {len(packages)}"
        )
    return packages[0]


def prepare_geolocator() -> None:
    android_dir = find_package("geolocator_android") / "android"
    gradle_file = android_dir / "build.gradle"
    gradle_lines = gradle_file.read_text().splitlines(keepends=True)
    dependency_lines = [
        line
        for line in gradle_lines
        if "com.google.android.gms:play-services-location" in line
    ]
    if len(dependency_lines) != 1:
        raise SystemExit("Expected one geolocator Play Services dependency")
    gradle_file.write_text(
        "".join(
            line
            for line in gradle_lines
            if "com.google.android.gms:play-services-location" not in line
        )
    )

    manager_file = (
        android_dir
        / "src/main/java/com/baseflow/geolocator/location/GeolocationManager.java"
    )
    manager = manager_file.read_text()
    for import_line in (
        "import com.google.android.gms.common.ConnectionResult;\n",
        "import com.google.android.gms.common.GoogleApiAvailability;\n",
    ):
        if manager.count(import_line) != 1:
            raise SystemExit(f"Expected one {import_line.strip()} import")
        manager = manager.replace(import_line, "", 1)

    method_start = manager.find("  public LocationClient createLocationClient(")
    method_end = manager.find(
        "\n  @Override\n  public boolean onActivityResult", method_start
    )
    if method_start < 0 or method_end < 0:
        raise SystemExit("Could not locate geolocator client selection method")

    location_manager_method = """  public LocationClient createLocationClient(
      Context context,
      boolean forceAndroidLocationManager,
      @Nullable LocationOptions locationOptions) {
    return new LocationManagerClient(context, locationOptions);
  }
"""
    manager_file.write_text(
        manager[:method_start]
        + location_manager_method.rstrip()
        + manager[method_end:]
    )

    fused_client = (
        android_dir
        / "src/main/java/com/baseflow/geolocator/location/FusedLocationClient.java"
    )
    if not fused_client.is_file():
        raise SystemExit("Could not locate geolocator fused location client")
    fused_client.unlink()


def main() -> None:
    prepare_geolocator()


if __name__ == "__main__":
    main()
