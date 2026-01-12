import 'package:flutter/material.dart';
import 'dart:io';
import '../../services/listing_service.dart';
import '../../widgets/primary_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _listingService = ListingService();
  final _auth = FirebaseAuth.instance;
  final _imagePicker = ImagePicker();

  String _title = '';
  String _location = '';
  double _price = 0;
  String _description = '';
  XFile? _selectedImage;
  bool _isLoading = false;

  Future<void> _showImageSourceDialog() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Select Image Source',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.photo_library_rounded),
            title: const Text('Gallery'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_rounded),
            title: const Text('Camera'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await _imagePicker.pickImage(source: source);
    if (image != null) {
      setState(() => _selectedImage = image);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Add Property', style: TextStyle(fontWeight: FontWeight.bold)),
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
              // Image Picker Placeholder
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.grey[200]!, width: 2),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.file(
                            File(_selectedImage!.path),
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_rounded, size: 48, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            Text(
                              'Upload Property Photos',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 32),
              
              _ModernFormSection(
                title: 'Basic Information',
                children: [
                  _ModernInput(
                    label: 'Property Title',
                    hint: 'e.g. Modern Villa with Pool',
                    icon: Icons.title_rounded,
                    onSaved: (v) => _title = v ?? '',
                  ),
                  const SizedBox(height: 20),
                  _ModernInput(
                    label: 'Description',
                    hint: 'Describe your beautiful place...',
                    icon: Icons.description_rounded,
                    maxLines: 4,
                    onSaved: (v) => _description = v ?? '',
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              _ModernFormSection(
                title: 'Location & Pricing',
                children: [
                  _ModernInput(
                    label: 'Location',
                    hint: 'e.g. Bali, Indonesia',
                    icon: Icons.location_on_rounded,
                    onSaved: (v) => _location = v ?? '',
                  ),
                  const SizedBox(height: 20),
                  _ModernInput(
                    label: 'Price per Month (USD)',
                    hint: 'e.g. 2500',
                    icon: Icons.attach_money_rounded,
                    keyboardType: TextInputType.number,
                    onSaved: (v) => _price = double.tryParse(v ?? '') ?? 0,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              _ModernFormSection(
                title: 'Features',
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _ModernFeatureChip(label: 'WiFi', icon: Icons.wifi),
                      _ModernFeatureChip(label: 'Pool', icon: Icons.pool),
                      _ModernFeatureChip(label: 'AC', icon: Icons.ac_unit),
                      _ModernFeatureChip(label: 'Kitchen', icon: Icons.kitchen),
                      _ModernFeatureChip(label: 'Parking', icon: Icons.local_parking),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 48),
              
              _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : PrimaryButton(
                    label: 'List Property',
                    onPressed: _submit,
                  ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);
      try {
        final userId = _auth.currentUser?.uid;
        if (userId == null) return;

        // In a real app, we'd upload the image to Firebase Storage here
        // For now, we use a placeholder or the selected image path as mock
        await _listingService.addListing(
          title: _title,
          location: _location,
          price: _price,
          description: _description,
          imageUrl: 'https://images.unsplash.com/photo-1570129477492-45c003edd2be?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=60',
          features: ['WiFi', 'Pool', 'AC'],
          ownerId: userId,
        );

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }
}

class _ModernFormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ModernFormSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.black,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }
}

class _ModernInput extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType keyboardType;
  final Function(String?) onSaved;

  const _ModernInput({
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    required this.onSaved,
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
          maxLines: maxLines,
          keyboardType: keyboardType,
          onSaved: onSaved,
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _ModernFeatureChip extends StatefulWidget {
  final String label;
  final IconData icon;

  const _ModernFeatureChip({required this.label, required this.icon});

  @override
  State<_ModernFeatureChip> createState() => _ModernFeatureChipState();
}

class _ModernFeatureChipState extends State<_ModernFeatureChip> {
  bool isSelected = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => setState(() => isSelected = !isSelected),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : Colors.grey[200]!,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.icon,
              size: 16,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
