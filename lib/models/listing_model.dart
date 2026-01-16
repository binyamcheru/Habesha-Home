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
  final int bedrooms;
  final int bathrooms;
  final double size; // Square footage
  final String status; // "Available", "Rented", "Maintenance"
  final double rating;
  final int reviewCount;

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
    this.bedrooms = 0,
    this.bathrooms = 0,
    this.size = 0,
    this.status = 'Available',
    this.rating = 0.0,
    this.reviewCount = 0,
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
      bedrooms: data['bedrooms'] ?? 0,
      bathrooms: data['bathrooms'] ?? 0,
      size: (data['size'] ?? 0).toDouble(),
      status: data['status'] ?? 'Available',
      rating: (data['rating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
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
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'size': size,
      'status': status,
      'rating': rating,
      'reviewCount': reviewCount,
      // ownerId is added in the service
    };
  }
}
