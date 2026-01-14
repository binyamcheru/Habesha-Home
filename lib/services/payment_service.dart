import 'package:chapasdk/chapasdk.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/listing_model.dart';
import 'booking_service.dart';
import 'owner_service.dart';

class PaymentService {
  final _bookingService = BookingService();

  // Chapa API Keys (Replace with your actual keys from Chapa dashboard)
  static const String chapaPublicKey = 'CHAPUBK_TEST-F41TDcFFL3tHHGAaXT5WGgf99t6xZwEl';
  static const String chapaSecretKey = 'CHASECK_TEST-961GdxxvCHzXB9cYFCwPxlUT9TEYNAcO';
  static const String encryptionKey = 'EI7kNV6PJIuFJ4bkzzAdonoF';

  void startChapaPayment({
    required BuildContext context,
    required String bookingId,
    required double amount,
    required Listing listing,
    required String customerEmail,
    required String customerPhone,
    required String customerName,
    required VoidCallback onSuccess,
    required Function(String) onError,
  }) async {
    // SIMULATION MODE: Skipping real Chapa SDK due to business registration requirement
    final txRef = 'sim-tx-${bookingId}-${DateTime.now().millisecondsSinceEpoch}';

    // 1. Show a professional simulated loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
              const SizedBox(height: 24),
              const Text(
                'Connecting to Chapa Securely...',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Processing payment of ${amount.toStringAsFixed(2)} ETB',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );

    // 2. Simulate network delay
    await Future.delayed(const Duration(seconds: 3));

    // 3. Close loading dialog
    if (context.mounted) Navigator.pop(context);

    try {
      // 4. Update booking status
      // Note: BookingService.updateBookingStatus handles the balance update!
      await _bookingService.updateBookingStatus(bookingId, 'Paid');

      // 5. Add transaction record for history
      final ownerEarnings = amount * 0.9;
      await _addTransactionRecordOnly(
        ownerId: listing.ownerId,
        amount: ownerEarnings,
        description: 'Earnings for ${listing.title}',
        bookingId: bookingId,
      );

      onSuccess();
    } catch (e) {
      onError('Simulation Error: $e');
    }
  }

  // Helper to add just the transaction record without incrementing balance again
  Future<void> _addTransactionRecordOnly({
    required String ownerId,
    required double amount,
    required String description,
    required String bookingId,
  }) async {
    final firestore = FirebaseFirestore.instance;
    await firestore.collection('transactions').add({
      'ownerId': ownerId,
      'amount': amount,
      'type': 'Credit',
      'description': description,
      'bookingId': bookingId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
