import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Cloudinary Service for uploading images
/// 
/// To get your credentials:
/// 1. Sign up at https://cloudinary.com/users/register_free
/// 2. Go to Dashboard -> Settings -> Upload
/// 3. Copy your Cloud Name, API Key, and API Secret
class CloudinaryService {
  // TODO: Replace these with your Cloudinary credentials
  static const String _cloudName = 'dt0jaczz6';
  static const String _apiKey = '698489753529626';
  
  // You can get this from Cloudinary Dashboard -> Settings -> Upload
  // For unsigned uploads, create an upload preset in Cloudinary
  static const String _uploadPreset = 'home_rental_unsigned'; // Optional: for unsigned uploads
  
  final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery or camera
  Future<XFile?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      throw 'Error picking image: $e';
    }
  }

  /// Upload image to Cloudinary (Signed Upload)
  /// Returns the secure URL of the uploaded image
  Future<String> uploadImage(File imageFile, {String? folder}) async {
    try {
      // Generate timestamp and signature for signed uploads
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      // Create upload signature (if using signed uploads)
      // For unsigned uploads, use upload_preset instead
      
      // Prepare the request
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      );

      // Create multipart request
      final request = http.MultipartRequest('POST', uri);
      request.fields['api_key'] = _apiKey;
      request.fields['timestamp'] = timestamp.toString();
      
      // Add folder if provided
      if (folder != null) {
        request.fields['folder'] = folder;
      }

  // For unsigned uploads, use upload_preset
  // IMPORTANT: You must create an unsigned upload preset in Cloudinary Dashboard
  // 1. Go to Settings -> Upload -> Upload presets
  // 2. Click "Add upload preset"
  // 3. Name it (e.g., "home_rental_unsigned")
  // 4. Set "Signing mode" to "Unsigned"
  // 5. Optionally set Folder: "home_rental/properties"
  // 6. Set "Access mode" to "Public"
  // 7. Save and copy the preset name here
  if (_uploadPreset.isNotEmpty && _uploadPreset != 'YOUR_UPLOAD_PRESET') {
    request.fields['upload_preset'] = _uploadPreset;
    // Remove api_key and timestamp for unsigned uploads (not needed)
    request.fields.remove('api_key');
    request.fields.remove('timestamp');
  } else {
    // Without upload preset, we cannot do unsigned uploads securely
    // User must configure the preset in Cloudinary Dashboard
    throw 'Please configure upload_preset:\n\n'
        '1. Go to Cloudinary Dashboard\n'
        '2. Settings -> Upload -> Upload presets\n'
        '3. Create new preset with "Unsigned" signing mode\n'
        '4. Copy preset name to _uploadPreset in cloudinary_service.dart';
  }

      // Add the image file
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
        ),
      );

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data['secure_url'] as String;
      } else {
        throw 'Upload failed: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      throw 'Error uploading image to Cloudinary: $e';
    }
  }

  /// Upload image from XFile (convenience method)
  Future<String> uploadImageFromXFile(XFile xFile, {String? folder}) async {
    final file = File(xFile.path);
    return uploadImage(file, folder: folder);
  }

  /// Delete image from Cloudinary (optional - requires public_id)
  Future<void> deleteImage(String publicId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      // Generate signature for deletion (should be done on backend for security)
      
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/destroy',
      );

      final response = await http.post(
        uri,
        body: {
          'public_id': publicId,
          'api_key': _apiKey,
          'timestamp': timestamp.toString(),
          // 'signature': signature, // Should be generated on backend
        },
      );

      if (response.statusCode != 200) {
        throw 'Delete failed: ${response.body}';
      }
    } catch (e) {
      throw 'Error deleting image: $e';
    }
  }

  /// Extract public_id from Cloudinary URL
  static String? extractPublicId(String cloudinaryUrl) {
    try {
      final uri = Uri.parse(cloudinaryUrl);
      final pathSegments = uri.pathSegments;
      if (pathSegments.length >= 2) {
        // Format: /v1234567890/folder/image.jpg
        final path = pathSegments.sublist(2).join('/');
        return path.substring(0, path.lastIndexOf('.'));
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

