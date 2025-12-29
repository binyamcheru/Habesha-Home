# Cloudinary Setup Guide

This app uses Cloudinary for image storage instead of Firebase Storage. Follow these steps to set it up:

## Step 1: Create a Cloudinary Account (Free)

1. Go to [https://cloudinary.com/users/register_free](https://cloudinary.com/users/register_free)
2. Sign up with your email (it's free!)
3. Verify your email

## Step 2: Get Your Cloudinary Credentials

1. After logging in, go to **Dashboard**
2. You'll see your credentials displayed:
   - **Cloud Name** (e.g., `your-cloud-name`)
   - **API Key** (e.g., `123456789012345`)
   - **API Secret** (e.g., `abcdefghijklmnopqrstuvwxyz123456`)

## Step 3: Create an Upload Preset (Recommended)

For **unsigned uploads** (easier to use from mobile apps):

1. Go to **Settings** → **Upload**
2. Scroll down to **Upload presets**
3. Click **"Add upload preset"**
4. Configure:
   - **Preset name**: `home_rental_unsigned` (or any name you prefer)
   - **Signing mode**: Select **"Unsigned"**
   - **Folder**: `home_rental/properties` (optional, for organization)
   - **Access mode**: `Public` (so images are accessible via URL)
5. Click **Save**

## Step 4: Update Cloudinary Service

1. Open `lib/services/cloudinary_service.dart`
2. Replace the placeholder values:

```dart
static const String _cloudName = 'YOUR_CLOUD_NAME';        // Your cloud name
static const String _apiKey = 'YOUR_API_KEY';               // Your API key
static const String _uploadPreset = 'YOUR_UPLOAD_PRESET';   // Your upload preset name
```

**Example:**
```dart
static const String _cloudName = 'myrentalapp';
static const String _apiKey = '123456789012345';
static const String _uploadPreset = 'home_rental_unsigned';
```

**Note:** You don't need to set `_apiSecret` if using unsigned upload presets.

## Step 5: Set Android Permissions (If Not Already Set)

For Android, make sure these permissions are in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/> <!-- For Android 13+ -->
```

## Step 6: Set iOS Permissions (If Needed)

For iOS, add these to `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to upload property images</string>
<key>NSCameraUsageDescription</key>
<string>We need access to your camera to take property photos</string>
```

## Security Note (Important!)

⚠️ **For Production Apps:**

- **Never** commit your `_apiSecret` or `_apiKey` to version control
- Use environment variables or a backend server for signed uploads
- For now, using an **unsigned upload preset** is safe since you can restrict it to specific folders and formats

## Testing

1. Run the app
2. Sign in as an Owner
3. Go to "Add Property"
4. Tap the image area
5. Select "Gallery" or "Camera"
6. Choose/take a photo
7. Click "Upload to Cloudinary"
8. Wait for upload confirmation
9. Fill in property details and save

The image URL will be stored in Firestore, and the actual image will be hosted on Cloudinary!

## Troubleshooting

**Error: "Please configure upload_preset"**
- Make sure you created an unsigned upload preset in Cloudinary Dashboard
- Check that the preset name matches what you entered in `cloudinary_service.dart`

**Error: "Upload failed: 401"**
- Your API key might be incorrect
- Double-check your Cloudinary credentials

**Error: "Upload failed: 400"**
- Your upload preset might not be configured correctly
- Make sure it's set to "Unsigned" mode

## Cloudinary Free Tier Limits

- **25 GB storage**
- **25 GB monthly bandwidth**
- **25,000 monthly transformations**
- Perfect for a small to medium rental app! 🎉

---

**Questions?** Check the [Cloudinary Documentation](https://cloudinary.com/documentation)

