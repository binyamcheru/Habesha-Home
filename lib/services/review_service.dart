import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';
import '../models/listing_model.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add Review & Update Listing Rating Transactionally
  Future<void> addReview(String listingId, Review review) async {
    final listingRef = _firestore.collection('listings').doc(listingId);
    final reviewRef = _firestore.collection('reviews').doc(); // Auto-ID

    await _firestore.runTransaction((transaction) async {
      final listingDoc = await transaction.get(listingRef);
      if (!listingDoc.exists) throw 'Listing not found';

      final listingData = listingDoc.data()!;
      
      // Calculate new rating
      double currentRating = (listingData['rating'] ?? 0).toDouble();
      int currentCount = (listingData['reviewCount'] ?? 0);
      
      double newRating = ((currentRating * currentCount) + review.rating) / (currentCount + 1);

      // Add Review
      transaction.set(reviewRef, review.toFirestore());

      // Update Listing
      transaction.update(listingRef, {
        'rating': newRating,
        'reviewCount': currentCount + 1,
      });
    });
  }

  // Get Reviews for a Listing
  Stream<List<Review>> getReviews(String listingId) {
    return _firestore
        .collection('reviews')
        .where('listingId', isEqualTo: listingId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Review.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // Check if a user has already reviewed a listing
  Future<bool> hasUserReviewed(String userId, String listingId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('renterId', isEqualTo: userId)
        .where('listingId', isEqualTo: listingId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }
}
