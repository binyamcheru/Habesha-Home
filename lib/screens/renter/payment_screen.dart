import 'package:flutter/material.dart';
import '../../widgets/primary_button.dart';
import '../../models/listing_model.dart';
import '../../services/booking_service.dart';
import 'booking_success_screen.dart';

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
  final _formKey = GlobalKey<FormState>();
  bool _isProcessing = false;

  void _handlePayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isProcessing = true);

      // Simulate network delay for payment processing
      await Future.delayed(const Duration(seconds: 2));

      try {
        // Update booking status in Firestore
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
    }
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Payment Methods Section
              Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey[900],
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),
              const _PremiumPaymentMethodCard(
                icon: Icons.credit_card_rounded,
                title: 'Credit or Debit Card',
                subtitle: 'Pay securely with Visa, Mastercard, etc.',
                isSelected: true,
              ),
              const SizedBox(height: 12),
              const _PremiumPaymentMethodCard(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Digital Wallets',
                subtitle: 'Apple Pay, Google Pay, or PayPal',
                isSelected: false,
              ),
              const SizedBox(height: 32),
              // Card Information Section
              Text(
                'Card Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey[900],
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[100]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _ModernPaymentInput(
                      label: 'Card Number',
                      hint: '0000 0000 0000 0000',
                      icon: Icons.payment_rounded,
                      validator: (v) => v?.length != 16 ? 'Invalid card number' : null,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _ModernPaymentInput(
                            label: 'Expiry Date',
                            hint: 'MM/YY',
                            icon: Icons.calendar_month_rounded,
                            validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                            keyboardType: TextInputType.datetime,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _ModernPaymentInput(
                            label: 'CVV',
                            hint: '123',
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                            validator: (v) => v?.length != 3 ? 'Invalid' : null,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Price Summary Section
              Text(
                'Price Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey[900],
                  letterSpacing: -0.3,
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
                      value: '\$${widget.totalAmount.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 12),
                    _ModernSummaryRow(
                      label: 'Booking service fee',
                      value: '\$${serviceFee.toStringAsFixed(2)}',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(),
                    ),
                    _ModernSummaryRow(
                      label: 'Total amount (USD)',
                      value: '\$${totalToPay.toStringAsFixed(2)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              // Pay Button
              PrimaryButton(
                label: 'Pay \$${totalToPay.toStringAsFixed(2)}',
                isLoading: _isProcessing,
                onPressed: _handlePayment,
              ),
              const SizedBox(height: 24),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.security_rounded, size: 16, color: Colors.grey[400]),
                    const SizedBox(width: 8),
                    Text(
                      'Secure 256-bit SSL Encrypted Payment',
                      style: TextStyle(
                        color: Colors.grey[505],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumPaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;

  const _PremiumPaymentMethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? theme.colorScheme.primary : Colors.grey[100]!,
          width: 2,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? theme.colorScheme.primary : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey[400],
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: isSelected ? Colors.black : Colors.grey[700],
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary, size: 24),
        ],
      ),
    );
  }
}

class _ModernPaymentInput extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;

  const _ModernPaymentInput({
    required this.label,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.validator,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: Colors.grey[400],
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          obscureText: isPassword,
          validator: validator,
          keyboardType: keyboardType,
          style: const TextStyle(fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[300]),
            prefixIcon: Icon(icon, size: 20, color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            errorStyle: const TextStyle(fontSize: 10),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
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
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 15,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
            color: isTotal ? Colors.black : Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 15,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.bold,
            color: isTotal ? theme.colorScheme.primary : Colors.black,
          ),
        ),
      ],
    );
  }
}
