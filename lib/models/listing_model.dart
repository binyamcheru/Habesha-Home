class Listing {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final String location;
  final String type; // e.g., "Apartment", "House", "Studio"
  final String ownerId; // ID of the owner who created this listing
  final List<String> features;

  Listing({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.location,
    required this.type,
    required this.ownerId,
    this.features = const [],
  });

  // Create from Firestore document
  factory Listing.fromFirestore(Map<String, dynamic> data, String id) {
    return Listing(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      location: data['location'] ?? '',
      type: data['type'] ?? '',
      ownerId: data['ownerId'] ?? '',
      features: List<String>.from(data['features'] ?? []),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'location': location,
      'type': type,
      'features': features,
      // ownerId is added in the service
    };
  }
}
