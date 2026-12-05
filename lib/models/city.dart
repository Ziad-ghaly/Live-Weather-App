class City {
  final String name;
  final double latitude;
  final double longitude;

  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is City &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(name, latitude, longitude);
}

const List<City> supportedCities = [
  City(name: 'Cairo', latitude: 30.04, longitude: 31.24),
  City(name: 'Amman', latitude: 31.95, longitude: 35.93),
  City(name: 'Riyadh', latitude: 24.71, longitude: 46.68),
  City(name: 'Dubai', latitude: 25.20, longitude: 55.27),
  City(name: 'London', latitude: 51.51, longitude: -0.13),
];
