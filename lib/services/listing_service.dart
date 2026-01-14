import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/listing_model.dart';

class ListingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get all listings (for renters)
  Stream<List<Listing>> getAllListings() {
    return _firestore
        .collection('listings')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Listing.fromFirestore(doc.data()!, doc.id))
            .toList());
  }

  // Get listings by owner ID
  Stream<List<Listing>> getListingsByOwner(String ownerId) {
    return _firestore
        .collection('listings')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Listing.fromFirestore(doc.data()!, doc.id))
            .toList());
  }

  // Get single listing by ID
  Future<Listing?> getListingById(String listingId) async {
    try {
      final doc = await _firestore.collection('listings').doc(listingId).get();
      if (doc.exists && doc.data() != null) {
        return Listing.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Error getting listing: $e';
    }
  }

  // Create new listing
  Future<String> createListing(Listing listing) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw 'User must be logged in to create listing';
      }

      final listingData = listing.toFirestore();
      listingData['ownerId'] = currentUser.uid;
      listingData['createdAt'] = FieldValue.serverTimestamp();

      final docRef = await _firestore.collection('listings').add(listingData);
      return docRef.id;
    } catch (e) {
      throw 'Error creating listing: $e';
    }
  }

  // Helper method for AddPropertyScreen
  Future<String> addListing({
    required String title,
    required String location,
    required double price,
    required String description,
    required String imageUrl,
    required List<String> features,
    required String ownerId,
    required int bedrooms,
    required int bathrooms,
    required String type,
    required double size,
  }) async {
    final listing = Listing(
      id: '', // Will be set by Firestore
      title: title,
      location: location,
      price: price,
      description: description,
      imageUrl: imageUrl,
      features: features,
      type: type,
      ownerId: ownerId,
      bedrooms: bedrooms,
      bathrooms: bathrooms,
      size: size,
      status: 'Available',
    );
    return createListing(listing);
  }

  // Update listing
  Future<void> updateListing(String listingId, Listing listing) async {
    try {
      final listingData = listing.toFirestore();
      listingData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('listings').doc(listingId).update(listingData);
    } catch (e) {
      throw 'Error updating listing: $e';
    }
  }

  // Delete listing
  Future<void> deleteListing(String listingId) async {
    try {
      await _firestore.collection('listings').doc(listingId).delete();
    } catch (e) {
      throw 'Error deleting listing: $e';
    }
  }
}

