class NearbyLocation {
  const NearbyLocation({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.distanceKm,
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String type;
  final double distanceKm;

  factory NearbyLocation.fromJson(Map<String, dynamic> json) {
    return NearbyLocation(
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lng'] as num).toDouble(),
      type: json['type'] as String,
      distanceKm: (json['distance_km'] as num).toDouble(),
    );
  }
}
