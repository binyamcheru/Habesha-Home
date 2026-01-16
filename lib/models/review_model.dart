import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String listingId;
  final String renterId;
  final String renterName;
  final double rating;
  final String comment;
  final DateTime timestamp;

  Review({
    required this.id,
    required this.listingId,
    required this.renterId,
    required this.renterName,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  factory Review.fromFirestore(Map<String, dynamic> data, String id) {
    return Review(
      id: id,
      listingId: data['listingId'] ?? '',
      renterId: data['renterId'] ?? '',
      renterName: data['renterName'] ?? 'Renter',
      rating: (data['rating'] ?? 0).toDouble(),
      comment: data['comment'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'listingId': listingId,
      'renterId': renterId,
      'renterName': renterName,
      'rating': rating,
      'comment': comment,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
