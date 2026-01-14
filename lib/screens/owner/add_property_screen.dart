import 'package:flutter/material.dart';
import 'dart:io';
import '../../services/listing_service.dart';
import '../../services/cloudinary_service.dart';
import '../../widgets/primary_button.dart';
import '../../models/listing_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class AddPropertyScreen extends StatefulWidget {
  final Listing? listing;
  const AddPropertyScreen({super.key, this.listing});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _listingService = ListingService();
  final _cloudinaryService = CloudinaryService();
  final _auth = FirebaseAuth.instance;
  final _imagePicker = ImagePicker();

  late String _title;
  late String _location;
  late double _price;
  late String _description;
  late String _propertyType;
  late int _bedrooms;
  late int _bathrooms;
  late double _size;
  late List<String> _selectedFeatures;
  XFile? _selectedImage;
  bool _isLoading = false;

  final List<String> _propertyTypes = ['Apartment', 'House', 'Studio', 'Villa', 'Condo'];
  final List<Map<String, dynamic>> _amenities = [
    {'name': 'WiFi', 'icon': Icons.wifi_rounded},
    {'name': 'Pool', 'icon': Icons.pool_rounded},
    {'name': 'AC', 'icon': Icons.ac_unit_rounded},
    {'name': 'Kitchen', 'icon': Icons.kitchen_rounded},
    {'name': 'Parking', 'icon': Icons.local_parking_rounded},
    {'name': 'Gym', 'icon': Icons.fitness_center_rounded},
    {'name': 'Laundry', 'icon': Icons.local_laundry_service_rounded},
    {'name': 'TV', 'icon': Icons.tv_rounded},
  ];

  @override
  void initState() {
    super.initState();
    final listing = widget.listing;
    _title = listing?.title ?? '';
    _location = listing?.location ?? '';
    _price = listing?.price ?? 0;
    _description = listing?.description ?? '';
    _propertyType = listing?.type ?? 'Apartment';
    _bedrooms = listing?.bedrooms ?? 1;
    _bathrooms = listing?.bathrooms ?? 1;
    _size = listing?.size ?? 0;
    _selectedFeatures = List.from(listing?.features ?? []);
  }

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
    final isEditing = widget.listing != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8), // Sophisticated light blue-grey
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Listing' : 'New Listing', 
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFF1A1C1E))),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF1A1C1E),
        elevation: 0,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Picker Section
              Text(
                'Property Image'.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Colors.grey[500],
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1A1C1E).withOpacity(0.08),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: Image.file(
                            File(_selectedImage!.path),
                            fit: BoxFit.cover,
                          ),
                        )
                      : widget.listing?.imageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: Image.network(
                                widget.listing!.imageUrl,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withOpacity(0.05),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.add_a_photo_rounded, size: 32, color: theme.colorScheme.primary),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Add beautiful photos',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Click to browse or take a photo',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                ),
              ),
              const SizedBox(height: 32),
              
              _ModernFormSection(
                title: 'Basic Details',
                children: [
                  _ModernInput(
                    label: 'Property Title',
                    initialValue: _title,
                    hint: 'e.g. Luxury Seaview Apartment',
                    icon: Icons.home_rounded,
                    validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                    onSaved: (v) => _title = v ?? '',
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _ModernDropdown(
                          label: 'Property Type',
                          value: _propertyType,
                          items: _propertyTypes,
                          icon: Icons.category_rounded,
                          onChanged: (v) => setState(() => _propertyType = v!),
                        ),
                      ),
                      const SizedBox(width: 10), // Reduced gap
                      Expanded(
                        child: _ModernInput(
                          label: 'Monthly Price (ETB)',
                          initialValue: _price > 0 ? _price.toStringAsFixed(0) : '',
                          hint: 'e.g. 12,000',
                          icon: Icons.payments_rounded,
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.isEmpty ? 'Price is required' : null,
                          onSaved: (v) => _price = double.tryParse(v ?? '') ?? 0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _ModernInput(
                    label: 'Location',
                    initialValue: _location,
                    hint: 'Enter full address',
                    icon: Icons.location_on_rounded,
                    validator: (v) => v == null || v.isEmpty ? 'Location is required' : null,
                    onSaved: (v) => _location = v ?? '',
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              _ModernFormSection(
                title: 'Space & Layout',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _CounterField(
                          label: 'Bedrooms',
                          value: _bedrooms,
                          icon: Icons.king_bed_rounded,
                          onChanged: (v) => setState(() => _bedrooms = v),
                        ),
                      ),
                      const SizedBox(width: 10), // Reduced gap
                      Expanded(
                        child: _CounterField(
                          label: 'Bathrooms',
                          value: _bathrooms,
                          icon: Icons.bathtub_rounded,
                          onChanged: (v) => setState(() => _bathrooms = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _ModernInput(
                    label: 'Square Footage (sqft)',
                    initialValue: _size > 0 ? _size.toStringAsFixed(0) : '',
                    hint: 'e.g. 1500',
                    icon: Icons.space_dashboard_rounded,
                    keyboardType: TextInputType.number,
                    onSaved: (v) => _size = double.tryParse(v ?? '') ?? 0,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              _ModernFormSection(
                title: 'Description',
                children: [
                  _ModernInput(
                    label: 'Property Story',
                    initialValue: _description,
                    hint: 'Tell potential renters what makes this place special...',
                    icon: Icons.description_rounded,
                    maxLines: 5,
                    onSaved: (v) => _description = v ?? '',
                  ),
                ],
              ),
              const SizedBox(height: 32),

              _ModernFormSection(
                title: 'Amenities',
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _amenities.map((amenity) {
                      final isSelected = _selectedFeatures.contains(amenity['name']);
                      return _ModernFeatureChip(
                        label: amenity['name'],
                        icon: amenity['icon'],
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedFeatures.remove(amenity['name']);
                            } else {
                              _selectedFeatures.add(amenity['name']);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              
              _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : PrimaryButton(
                    label: isEditing ? 'Update Listing' : 'Publish Listing',
                    onPressed: _submit,
                  ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      if (_selectedImage == null && widget.listing == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an image')),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        final userId = _auth.currentUser?.uid;
        if (userId == null) return;

        String imageUrl = widget.listing?.imageUrl ?? '';
        
        // Upload image if a new one is selected
        if (_selectedImage != null) {
          imageUrl = await _cloudinaryService.uploadImageFromXFile(
            _selectedImage!,
            folder: 'home_rental/properties',
          );
        }

        if (widget.listing != null) {
          // Update existing
          final updatedListing = Listing(
            id: widget.listing!.id,
            title: _title,
            location: _location,
            price: _price,
            description: _description,
            imageUrl: imageUrl,
            features: _selectedFeatures,
            type: _propertyType,
            ownerId: userId,
            bedrooms: _bedrooms,
            bathrooms: _bathrooms,
            size: _size,
            status: widget.listing!.status,
          );
          await _listingService.updateListing(widget.listing!.id, updatedListing);
        } else {
          // Create new
          await _listingService.addListing(
            title: _title,
            location: _location,
            price: _price,
            description: _description,
            imageUrl: imageUrl,
            features: _selectedFeatures,
            ownerId: userId,
            bedrooms: _bedrooms,
            bathrooms: _bathrooms,
            type: _propertyType,
            size: _size,
          );
        }

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.listing != null 
                  ? 'Property updated successfully!' 
                  : 'Property listed successfully!'),
              backgroundColor: Colors.green[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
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
            fontSize: 20,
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
  final String? Function(String?)? validator;
  final Function(String?) onSaved;
  final String? initialValue;

  const _ModernInput({
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
    required this.onSaved,
    this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Color(0xFF64748B),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: initialValue,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          onSaved: onSaved,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.normal),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 10, right: 6),
              child: Icon(icon, size: 18, color: const Color(0xFF94A3B8)),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5), // Match theme
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.black, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _ModernDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final IconData icon;
  final Function(String?) onChanged;

  const _ModernDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Color(0xFF64748B),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          isExpanded: true, // Crucial for preventing internal overlap
          icon: const Icon(Icons.expand_more_rounded, size: 20),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 8, right: 4), // Reduced fixed width
              child: Icon(icon, size: 18, color: const Color(0xFF94A3B8)),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.black, width: 2),
            ),
            contentPadding: const EdgeInsets.only(right: 8, top: 12, bottom: 12), // Compact padding
          ),
          items: items.map((type) {
            return DropdownMenuItem(
              value: type, 
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(type),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _CounterField extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Function(int) onChanged;

  const _CounterField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Color(0xFF64748B),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
                color: const Color(0xFF1E293B),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value.toString(),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onChanged(value + 1),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                color: const Color(0xFF1E293B),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModernFeatureChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModernFeatureChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[800],
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
