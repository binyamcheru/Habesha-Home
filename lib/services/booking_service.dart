import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking_model.dart';
import 'notification_service.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Check if dates are available
  Future<bool> checkAvailability(String listingId, DateTime checkIn, DateTime checkOut) async {
    final querySnapshot = await _firestore
        .collection('bookings')
        .where('listingId', isEqualTo: listingId)
        .where('status', whereIn: ['Pending', 'Confirmed', 'Paid']) // Exclude Cancelled/Rejected
        .get();

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final existingCheckIn = (data['checkIn'] as Timestamp).toDate();
      final existingCheckOut = (data['checkOut'] as Timestamp).toDate();

      // Check for overlap
      // New CheckIn is before Existing CheckOut AND New CheckOut is after Existing CheckIn
      if (checkIn.isBefore(existingCheckOut) && checkOut.isAfter(existingCheckIn)) {
        return false; // Not available
      }
    }
    return true; // Available
  }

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

      // 1. Check Availability
      final isAvailable = await checkAvailability(listingId, checkIn, checkOut);
      if (!isAvailable) {
        throw 'Dates are already booked. Please select different dates.';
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

      // Notify Owner
      await NotificationService().createNotification(
        userId: ownerId,
        title: 'New Booking Request',
        body: '$renterName has requested to book $listingTitle',
        type: 'booking',
        data: {'bookingId': docRef.id, 'listingId': listingId},
      );

      return docRef.id;
    } catch (e) {
      // Re-throw if it's our specific error, otherwise wrap
      if (e.toString().contains('Dates are already booked')) rethrow;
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

        // 2. Increment owner balance and total earned in their user document
        batch.update(_firestore.collection('users').doc(ownerId), {
          'balance': FieldValue.increment(ownerShare),
          'totalEarned': FieldValue.increment(ownerShare),
        });

        // 3. Create transaction record
        final txRef = _firestore.collection('transactions').doc();
        batch.set(txRef, {
          'id': txRef.id,
          'ownerId': ownerId,
          'amount': ownerShare,
          'type': 'Credit',
          'description': 'Earnings for ${bookingData['listingTitle'] ?? 'Property'}',
          'bookingId': bookingId,
          'createdAt': FieldValue.serverTimestamp(),
        });

        await batch.commit();
      } else {
        // Normal status update
        await _firestore.collection('bookings').doc(bookingId).update({
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      // Notify Renter
      final renterId = bookingData['renterId'];
      final listingTitle = bookingData['listingTitle'] ?? 'property';
      
      await NotificationService().createNotification(
        userId: renterId,
        title: 'Booking $status',
        body: 'Your booking for $listingTitle has been $status by the host.',
        type: 'booking',
        data: {'bookingId': bookingId},
      );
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
  // Delete booking (for owner)
  Future<void> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).delete();
    } catch (e) {
      throw 'Error deleting booking: $e';
    }
  }

  // Check if user has stayed (Paid or Completed) at this listing
  Future<bool> hasStayed(String userId, String listingId) async {
    final snapshot = await _firestore
        .collection('bookings')
        .where('renterId', isEqualTo: userId)
        .where('listingId', isEqualTo: listingId)
        .where('status', whereIn: ['Paid', 'Completed'])
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }
}
