class Place {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String description;

  // OPTIONAL fields (camera_screen expects these)
  final String? category;
  final double? rating;

  Place({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.description,
    this.category,
    this.rating,
  });

  factory Place.fromMap(String id, Map<String, dynamic> data) {
    return Place(
      id: id,
      name: data['name'] ?? '',
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      description: data['description'] ?? '',
      category: data['category'],
      rating: data['rating'] != null
          ? (data['rating'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'category': category,
      'rating': rating,
    };
  }
}
