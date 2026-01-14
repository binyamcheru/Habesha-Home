import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a new booking
  Future<String> createBooking({
    required String listingId,
    required String listingTitle,
    required String listingLocation,
    required String listingImageUrl,
    required String ownerId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    required double totalPrice,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw 'User must be logged in to create booking';
      }

      // Get renter name from Firestore
      final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
      final renterName = userDoc.data()?['displayName'] ?? currentUser.email ?? 'Unknown';

      final booking = Booking(
        id: '', // Will be set by Firestore
        listingId: listingId,
        listingTitle: listingTitle,
        listingLocation: listingLocation,
        listingImageUrl: listingImageUrl,
        renterId: currentUser.uid,
        renterName: renterName,
        ownerId: ownerId,
        checkIn: checkIn,
        checkOut: checkOut,
        guests: guests,
        totalPrice: totalPrice,
        status: 'Pending',
        createdAt: DateTime.now(),
      );

      final docRef = await _firestore.collection('bookings').add(booking.toFirestore());
      return docRef.id;
    } catch (e) {
      throw 'Error creating booking: $e';
    }
  }

  // Get bookings for a renter
  Stream<List<Booking>> getRenterBookings(String renterId) {
    return _firestore
        .collection('bookings')
        .where('renterId', isEqualTo: renterId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Booking.fromFirestore(doc.data()!, doc.id))
            .toList());
  }

  // Get bookings for an owner
  Stream<List<Booking>> getOwnerBookings(String ownerId) {
    return _firestore
        .collection('bookings')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Booking.fromFirestore(doc.data()!, doc.id))
            .toList());
  }

  // Update booking status (for owner to accept/reject)
  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      final bookingDoc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!bookingDoc.exists) throw 'Booking not found';
      
      final bookingData = bookingDoc.data()!;
      final oldStatus = bookingData['status'];

      // If status is changing TO 'Paid' from something else
      if (status == 'Paid' && oldStatus != 'Paid') {
        final totalPrice = (bookingData['totalPrice'] ?? 0).toDouble();
        final ownerId = bookingData['ownerId'];
        
        // Calculate owner share (e.g., 90% share, 10% commission)
        final ownerShare = totalPrice * 0.9;

        final batch = _firestore.batch();
        
        // 1. Update booking status
        batch.update(_firestore.collection('bookings').doc(bookingId), {
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // 2. Increment owner balance in their user document
        batch.update(_firestore.collection('users').doc(ownerId), {
          'balance': FieldValue.increment(ownerShare),
          'totalEarned': FieldValue.increment(ownerShare),
        });

        await batch.commit();
      } else {
        // Normal status update
        await _firestore.collection('bookings').doc(bookingId).update({
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw 'Error updating booking status: $e';
    }
  }

  // Cancel booking (for renter)
  Future<void> cancelBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': 'Cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error cancelling booking: $e';
    }
  }

  // Get single booking by ID
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (doc.exists && doc.data() != null) {
        return Booking.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Error getting booking: $e';
    }
  }

  // Delete booking (for owner)
  Future<void> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).delete();
    } catch (e) {
      throw 'Error deleting booking: $e';
    }
  }
}
