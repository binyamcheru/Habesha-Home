# Quick Setup Guide - Cloudinary Upload Preset

## ⚠️ IMPORTANT: Configure Cloudinary Upload Preset

To make property image uploads work, you **must** create an unsigned upload preset in Cloudinary:

### Step 1: Create Upload Preset in Cloudinary

1. Go to [Cloudinary Dashboard](https://console.cloudinary.com/)
2. Navigate to **Settings** → **Upload** (in the left sidebar)
3. Scroll down to **Upload presets** section
4. Click **"Add upload preset"** button
5. Configure the preset:
   - **Preset name**: `home_rental_unsigned` (or any name you prefer)
   - **Signing mode**: Select **"Unsigned"** ⚠️ (This is important!)
   - **Folder**: `home_rental/properties` (optional, for organization)
   - **Access mode**: **"Public"** (so images are accessible via URL)
   - **Other settings**: Leave defaults or configure as needed
6. Click **"Save"**

### Step 2: Update cloudinary_service.dart

Open `lib/services/cloudinary_service.dart` and update line 17:

```dart
static const String _uploadPreset = 'home_rental_unsigned'; // Use your preset name here
```

**Replace** `'YOUR_UPLOAD_PRESET'` with the actual preset name you created (e.g., `'home_rental_unsigned'`).

### Step 3: Test the Upload

1. Run the app: `flutter run`
2. Sign in as an **Owner**
3. Go to **"Add Property"**
4. Tap the image area
5. Select an image from Gallery or Camera
6. Click **"Upload to Cloudinary"**
7. Wait for the green checkmark ✓
8. Fill in property details and save

## ✅ What's Working Now

- ✅ **All mock data removed** - App only uses Firestore data
- ✅ **Renter Home** - Shows only properties uploaded by owners
- ✅ **Dynamic Filters** - Filter chips populate from real data
- ✅ **Search** - Search works across all listing fields
- ✅ **Featured Listings** - Shows first 3 properties
- ✅ **Real-time Updates** - Listings update automatically when owners add properties

## 📝 Current Status

The app is now **100% database-driven**:
- No mock data is used
- All listings come from Firestore
- All bookings come from Firestore
- Images are stored on Cloudinary
- Image URLs are stored in Firestore

## 🐛 Troubleshooting

**Error: "Please configure upload_preset"**
- You haven't created the upload preset yet
- Follow Step 1 above

**Error: "Upload failed: 400"**
- Check that your preset is set to **"Unsigned"** mode
- Verify the preset name matches exactly (case-sensitive)

**Error: "Upload failed: 401"**
- Your API key might be incorrect
- Double-check your Cloudinary credentials in `cloudinary_service.dart`

**No properties showing:**
- This is normal! You need to add properties first as an Owner
- Sign up as an Owner → Add Property → Upload image → Save
- Then sign out and sign in as a Renter to see them

## 🎯 Next Steps

1. Configure the upload preset (Step 1-2 above)
2. Test adding a property as Owner
3. Test viewing properties as Renter
4. Test booking flow

---

**Need help?** Check `CLOUDINARY_SETUP.md` for detailed instructions.

