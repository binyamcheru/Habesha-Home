import '../models/listing_model.dart';

final mockListings = [
  Listing(
    id: '1',
    title: 'Bright 2-Bed Apartment',
    description:
        'Sunny apartment in the city center with fast wifi and balcony. Perfect for couples or small families.',
    price: 1200.0,
    imageUrl:
        'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=1000&auto=format&fit=crop&q=80',
    location: 'Downtown, New York',
    type: 'Apartment',
    ownerId: 'mock_owner_1',
  ),
  Listing(
    id: '2',
    title: 'Cozy Studio',
    description: 'Compact studio near university — perfect for students. Fully furnished with modern amenities.',
    price: 550.0,
    imageUrl:
        'https://images.unsplash.com/photo-1554995207-c18c203602cb?w=1000&auto=format&fit=crop&q=80',
    location: 'University District, Boston',
    type: 'Studio',
    ownerId: 'mock_owner_2',
  ),
  Listing(
    id: '3',
    title: 'Modern Loft',
    description: 'Open-plan loft with high ceilings and great light. Industrial design with premium finishes.',
    price: 1800.0,
    imageUrl:
        'https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=1000&auto=format&fit=crop&q=80',
    location: 'SoHo, New York',
    type: 'Loft',
    ownerId: 'mock_owner_1',
  ),
  Listing(
    id: '4',
    title: 'Quiet Suburban Home',
    description: 'Family house with garden and parking. Spacious 3-bedroom home in safe neighborhood.',
    price: 1500.0,
    imageUrl:
        'https://images.unsplash.com/photo-1560448204-8f57f1a9f9f7?w=1000&auto=format&fit=crop&q=80',
    location: 'Suburbs, Seattle',
    type: 'House',
    ownerId: 'mock_owner_3',
  ),
  Listing(
    id: '5',
    title: 'Luxury Penthouse',
    description: 'Stunning penthouse with city views. Rooftop access and premium amenities included.',
    price: 3500.0,
    imageUrl:
        'https://images.unsplash.com/photo-1512918728675-ed5a9ecdebfd?w=1000&auto=format&fit=crop&q=80',
    location: 'Midtown, Manhattan',
    type: 'Apartment',
    ownerId: 'mock_owner_2',
  ),
  Listing(
    id: '6',
    title: 'Beachside Villa',
    description: 'Beautiful villa steps from the beach. Perfect for vacations or long-term stays.',
    price: 2200.0,
    imageUrl:
        'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1000&auto=format&fit=crop&q=80',
    location: 'Miami Beach, Florida',
    type: 'House',
    ownerId: 'mock_owner_1',
  ),
  Listing(
    id: '7',
    title: 'Charming Cottage',
    description: 'Quaint cottage with character. Cozy and well-maintained with a private yard.',
    price: 900.0,
    imageUrl:
        'https://images.unsplash.com/photo-1570129477492-45c003edd2be?w=1000&auto=format&fit=crop&q=80',
    location: 'Portland, Oregon',
    type: 'House',
    ownerId: 'mock_owner_3',
  ),
  Listing(
    id: '8',
    title: 'Trendy 1-Bed Apartment',
    description: 'Modern 1-bedroom in trendy neighborhood. Walk to cafes, restaurants, and parks.',
    price: 1100.0,
    imageUrl:
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=1000&auto=format&fit=crop&q=80',
    location: 'Williamsburg, Brooklyn',
    type: 'Apartment',
    ownerId: 'mock_owner_2',
  ),
];

// Featured listings (first 3 for horizontal scroll)
final featuredListings = mockListings.take(3).toList();
