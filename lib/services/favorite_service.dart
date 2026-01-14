import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../models/listing_model.dart';

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference for favorites
  // Structure: favorites/{userId}/listings/{listingId}
  CollectionReference _userFavorites(String userId) => 
      _firestore.collection('favorites').doc(userId).collection('listings');

  // Toggle favorite status
  Future<void> toggleFavorite(String listingId) async {
    final user = _auth.currentUser;
    if (user == null) throw 'User not logged in';

    try {
      final docRef = _userFavorites(user.uid).doc(listingId);
      final doc = await docRef.get();

      if (doc.exists) {
        await docRef.delete();
      } else {
        await docRef.set({
          'listingId': listingId,
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error toggling favorite: $e');
      rethrow; // Rethrow to let UI handle it permissions/network errors
    }
  }

  // Stream of favorite listing IDs for the current user
  Stream<Set<String>> getFavoriteListingIds() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value({});

    return _userFavorites(user.uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => doc.id).toSet();
        })
        .handleError((error) {
          // In simple maps, handleError without return works if we accept swallowing
          // But to be safe and emit empty set, we should use similar transform methodology
          // For now, I'll remove the return and just let it be empty if possible
          // But map returns Stream<T>, handleError returns Stream<T>. 
          // If we want to Emit a value on error, we need transform. 
          print('Error fetching favorites ids: $error');
        }); 
        // Note: The simple handleError above swallows the error event. The stream will not emit anything for that event.
        // This is acceptable for IDs, preventing the crash. To emit {}, we'd use transform.
  }

  // Stream of full Favorite Listings (joining with listing collection)
  Stream<List<Listing>> getFavoriteListings() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _userFavorites(user.uid)
        .orderBy('addedAt', descending: true)
        .snapshots()
        .transform(StreamTransformer<QuerySnapshot<Map<String, dynamic>>, List<Listing>>.fromHandlers(
          handleData: (snapshot, sink) async {
            try {
              final listingIds = snapshot.docs.map((doc) => doc.id).toList();
              if (listingIds.isEmpty) {
                sink.add([]);
                return;
              }

              final listings = await Future.wait(
                listingIds.map((id) => _firestore.collection('listings').doc(id).get())
              );

              final validListings = listings
                  .where((doc) => doc.exists && doc.data() != null)
                  .map((doc) => Listing.fromFirestore(doc.data()!, doc.id))
                  .toList();
                  
              sink.add(validListings);
            } catch (e) {
              print('Error fetching favorite details: $e');
              sink.add([]);
            }
          },
          handleError: (error, stack, sink) {
             print('Error in favorites stream: $error');
             sink.add([]); 
          },
        ));
  }
}
