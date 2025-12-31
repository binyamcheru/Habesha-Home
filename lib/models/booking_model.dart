import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final String listingId;
  final String listingTitle;
  final String listingLocation;
  final String listingImageUrl;
  final String renterId;
  final String renterName;
  final String ownerId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final double totalPrice;
  final String status; // 'Pending', 'Confirmed', 'Completed', 'Cancelled'
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.listingLocation,
    required this.listingImageUrl,
    required this.renterId,
    required this.renterName,
    required this.ownerId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  // Create from Firestore document
  factory Booking.fromFirestore(Map<String, dynamic> data, String id) {
    return Booking(
      id: id,
      listingId: data['listingId'] ?? '',
      listingTitle: data['listingTitle'] ?? '',
      listingLocation: data['listingLocation'] ?? '',
      listingImageUrl: data['listingImageUrl'] ?? '',
      renterId: data['renterId'] ?? '',
      renterName: data['renterName'] ?? '',
      ownerId: data['ownerId'] ?? '',
      checkIn: (data['checkIn'] as Timestamp).toDate(),
      checkOut: (data['checkOut'] as Timestamp).toDate(),
      guests: data['guests'] ?? 1,
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      status: data['status'] ?? 'Pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'listingId': listingId,
      'listingTitle': listingTitle,
      'listingLocation': listingLocation,
      'listingImageUrl': listingImageUrl,
      'renterId': renterId,
      'renterName': renterName,
      'ownerId': ownerId,
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': Timestamp.fromDate(checkOut),
      'guests': guests,
      'totalPrice': totalPrice,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
