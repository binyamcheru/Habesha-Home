import 'package:flutter/material.dart';
import '../../widgets/primary_button.dart';
import '../../models/listing_model.dart';
import '../../services/payment_service.dart';
import '../../services/booking_service.dart';
import 'booking_success_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentScreen extends StatefulWidget {
  final String bookingId;
  final double totalAmount;
  final Listing listing;
  
  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.totalAmount,
    required this.listing,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _bookingService = BookingService();
  final _paymentService = PaymentService();
  final _auth = FirebaseAuth.instance;
  bool _isProcessing = false;

  void _handlePayment() {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => _isProcessing = true);

    _paymentService.startChapaPayment(
      context: context,
      bookingId: widget.bookingId,
      amount: widget.totalAmount + (widget.totalAmount * 0.1), // Total with fees
      listing: widget.listing,
      customerEmail: user.email ?? 'customer@example.com',
      customerPhone: '', // Chapa will ask for phone if not provided
      customerName: user.displayName ?? 'Guest User',
      onSuccess: () async {
        try {
          // Update booking status to 'Paid'
          await _bookingService.updateBookingStatus(widget.bookingId, 'Paid');

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BookingSuccessScreen(
                  bookingId: widget.bookingId,
                  listing: widget.listing,
                ),
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            setState(() => _isProcessing = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payment Successful but failed to update booking: $e'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isProcessing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment Error: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final serviceFee = widget.totalAmount * 0.1;
    final totalToPay = widget.totalAmount + serviceFee;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ethiopian Market Message
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: theme.colorScheme.primary),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Pay securely using Telebirr, CBE Birr, or M-Pesa via Chapa.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  Text(
                    'Available Methods',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey[900],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Local Wallet Cards
                  const _WalletCard(
                    title: 'Telebirr',
                    image: 'assets/images/telebirr.png', // User should add this
                    isSelected: true,
                  ),
                  const SizedBox(height: 12),
                  const _WalletCard(
                    title: 'CBE Birr',
                    image: 'assets/images/cbe_birr.png',
                    isSelected: false,
                  ),
                  const SizedBox(height: 12),
                  const _WalletCard(
                    title: 'Other Wallets & Cards',
                    icon: Icons.account_balance_wallet_rounded,
                    isSelected: false,
                  ),

                  const SizedBox(height: 32),
                  
                  Text(
                    'Price Summary',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey[900],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        _ModernSummaryRow(
                          label: 'Stay duration total',
                          value: '${widget.totalAmount.toStringAsFixed(2)} ETB',
                        ),
                        const SizedBox(height: 12),
                        _ModernSummaryRow(
                          label: 'Service fee',
                          value: '${serviceFee.toStringAsFixed(2)} ETB',
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(),
                        ),
                        _ModernSummaryRow(
                          label: 'Total amount',
                          value: '${totalToPay.toStringAsFixed(2)} ETB',
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Payment Bar
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                PrimaryButton(
                  label: 'Proceed to Payment',
                  isLoading: _isProcessing,
                  onPressed: _handlePayment,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 14, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Text(
                      'Secured by Chapa Payment Gateway',
                      style: TextStyle(color: Colors.grey[400], fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  final String title;
  final String? image;
  final IconData? icon;
  final bool isSelected;

  const _WalletCard({
    required this.title,
    this.image,
    this.icon,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? theme.colorScheme.primary : Colors.grey[200]!,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isSelected ? theme.colorScheme.primary.withOpacity(0.1) : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: icon != null 
              ? Icon(icon, color: isSelected ? theme.colorScheme.primary : Colors.grey[400])
              : const Icon(Icons.payment_rounded, color: Colors.grey), // Placeholder for image
          ),
          const SizedBox(width: 16),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: isSelected ? Colors.black : Colors.grey[700],
            ),
          ),
          const Spacer(),
          if (isSelected)
            Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary),
        ],
      ),
    );
  }
}

class _ModernSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _ModernSummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
            color: isTotal ? Colors.black : Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.bold,
            color: isTotal ? Theme.of(context).colorScheme.primary : Colors.black,
          ),
        ),
      ],
    );
  }
}
