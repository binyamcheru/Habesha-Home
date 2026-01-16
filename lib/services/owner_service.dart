import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OwnerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get owner balance and payout settings
  Stream<DocumentSnapshot<Map<String, dynamic>>> getOwnerData() {
    final user = _auth.currentUser;
    if (user == null) throw 'User not logged in';
    return _firestore.collection('users').doc(user.uid).snapshots();
  }

  // Update payout settings
  Future<void> updatePayoutSettings({
    required String method, // 'Telebirr', 'CBE Birr', 'M-Pesa', 'Bank'
    required String accountNo,
    required String accountName,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'User not logged in';

      await _firestore.collection('users').doc(user.uid).update({
        'payoutSettings': {
          'method': method,
          'accountNo': accountNo,
          'accountName': accountName,
          'verified': true, // Mock verification status
          'updatedAt': FieldValue.serverTimestamp(),
        }
      });
    } catch (e) {
      throw 'Error updating payout settings: $e';
    }
  }

  // Request withdrawal
  Future<void> requestWithdrawal(double amount) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'User not logged in';

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final currentBalance = (userDoc.data()?['balance'] ?? 0).toDouble();

      if (amount > currentBalance) {
        throw 'Insufficient balance';
      }

      final batch = _firestore.batch();
      
      // 1. Deduct from balance
      batch.update(_firestore.collection('users').doc(user.uid), {
        'balance': FieldValue.increment(-amount),
      });

      // 2. Create payout request
      final payoutRef = _firestore.collection('payouts').doc();
      batch.set(payoutRef, {
        'id': payoutRef.id,
        'ownerId': user.uid,
        'amount': amount,
        'status': 'Pending',
        'payoutSettings': userDoc.data()?['payoutSettings'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. Create transaction record (Debit)
      final txRef = _firestore.collection('transactions').doc();
      batch.set(txRef, {
        'id': txRef.id,
        'ownerId': user.uid,
        'amount': amount,
        'type': 'Debit',
        'description': 'Withdrawal to ${userDoc.data()?['payoutSettings']?['method'] ?? 'bank'}',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (e) {
      throw 'Error requesting withdrawal: $e';
    }
  }

  // Get payout history
  Stream<QuerySnapshot<Map<String, dynamic>>> getPayoutHistory() {
    final user = _auth.currentUser;
    if (user == null) throw 'User not logged in';
    return _firestore
        .collection('payouts')
        .where('ownerId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTransactionHistory() {
    final user = _auth.currentUser;
    if (user == null) throw 'User not logged in';
    return _firestore
        .collection('transactions')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots();
  }

  // Add transaction (Credit/Debit)
  Future<void> addTransaction({
    required String ownerId,
    required double amount,
    required String type, // 'Credit' or 'Debit'
    required String description,
    String? bookingId,
  }) async {
    try {
      final batch = _firestore.batch();
      
      // 1. Update owner balance and total earned if credit
      final userRef = _firestore.collection('users').doc(ownerId);
      final updateData = {
        'balance': FieldValue.increment(amount),
      };
      if (type == 'Credit') {
        updateData['totalEarned'] = FieldValue.increment(amount);
      }
      batch.update(userRef, updateData);

      // 2. Create transaction record
      final txRef = _firestore.collection('transactions').doc();
      batch.set(txRef, {
        'id': txRef.id,
        'ownerId': ownerId,
        'amount': amount,
        'type': type,
        'description': description,
        'bookingId': bookingId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (e) {
      throw 'Error adding transaction: $e';
    }
  }
}
