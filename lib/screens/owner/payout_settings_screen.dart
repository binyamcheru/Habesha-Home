import 'package:flutter/material.dart';
import '../../services/owner_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PayoutSettingsScreen extends StatefulWidget {
  const PayoutSettingsScreen({super.key});

  @override
  State<PayoutSettingsScreen> createState() => _PayoutSettingsScreenState();
}

class _PayoutSettingsScreenState extends State<PayoutSettingsScreen> {
  final _ownerService = OwnerService();
  final _formKey = GlobalKey<FormState>();
  
  String _selectedMethod = 'Telebirr';
  final _accountNoController = TextEditingController();
  final _accountNameController = TextEditingController();
  bool _isLoading = false;

  final Map<String, IconData> _methodIcons = {
    'Telebirr': Icons.phone_android_rounded,
    'CBE Birr': Icons.account_balance_rounded,
    'M-Pesa': Icons.mobile_friendly_rounded,
    'E-birr': Icons.wallet_rounded,
    'Bank Account': Icons.business_rounded,
  };

  @override
  void dispose() {
    _accountNoController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _ownerService.updatePayoutSettings(
          method: _selectedMethod,
          accountNo: _accountNoController.text,
          accountName: _accountNameController.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payout settings saved successfully'), 
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Payout Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _ownerService.getOwnerData(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data()?['payoutSettings'] as Map<String, dynamic>?;
            if (data != null && _accountNoController.text.isEmpty && !snapshot.hasError) {
              _selectedMethod = data['method'] ?? 'Telebirr';
              _accountNoController.text = data['accountNo'] ?? '';
              _accountNameController.text = data['accountName'] ?? '';
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Receive Payouts',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select your preferred wallet or bank account to receive your rental earnings.',
                    style: TextStyle(color: Colors.grey[500], fontSize: 15, height: 1.4),
                  ),
                  const SizedBox(height: 32),
                  
                  const Text('Select Method', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 16),
                  
                  // Visual Selection Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: _methodIcons.length,
                    itemBuilder: (context, index) {
                      final method = _methodIcons.keys.elementAt(index);
                      final icon = _methodIcons.values.elementAt(index);
                      final isSelected = _selectedMethod == method;
                      
                      return InkWell(
                        onTap: () => setState(() => _selectedMethod = method),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? theme.colorScheme.primary.withOpacity(0.05) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? theme.colorScheme.primary : Colors.grey[200]!,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                icon, 
                                color: isSelected ? theme.colorScheme.primary : Colors.grey[400],
                                size: 28,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                method,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                                  color: isSelected ? Colors.black : Colors.grey[500],
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 40),
                  
                  _buildInputField(
                    label: _selectedMethod == 'Bank Account' ? 'Account Number' : 'Phone Number',
                    hint: _selectedMethod == 'Bank Account' ? '100021xxxxxxx' : '09xxxxxxxx',
                    controller: _accountNoController,
                    icon: _selectedMethod == 'Bank Account' ? Icons.numbers_rounded : Icons.phone_callback_rounded,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Please enter your account details';
                      if (_selectedMethod != 'Bank Account') {
                        if (!RegExp(r'^(07|09)\d{8}$').hasMatch(v)) {
                          return 'Enter a valid 10-digit number (09... or 07...)';
                        }
                      } else {
                        if (v.length < 10) return 'Account number too short';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  _buildInputField(
                    label: 'Account Holder Name',
                    hint: 'Full Name on Account',
                    controller: _accountNameController,
                    icon: Icons.person_outline_rounded,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Account holder name is required';
                      if (v.trim().split(' ').length < 2) return 'Please enter first and last name';
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 48),
                  
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveSettings,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 64),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 0,
                    ),
                    child: _isLoading 
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Payout Settings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.2)),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[300], fontSize: 14),
            prefixIcon: Icon(icon, size: 20, color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: Colors.grey[100]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: Colors.black, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: Colors.red[200]!),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          ),
        ),
      ],
    );
  }
}
