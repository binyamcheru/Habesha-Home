# 🏠 Habesha Home - Modern Ethiopian Home Rental Marketplace

Habesha Home is a premium, full-featured home rental marketplace built with Flutter and Firebase. It empowers property owners in Ethiopia to monetize their listings while providing renters with a seamless, secure, and intuitive experience for finding their next home.

**🎨 Design**: [Figma Project](https://www.figma.com/design/DanemErtcRsN8wI6Mx3YaW/Untitled?node-id=0-1&t=0a8QFXCtQVPuUPoF-1)

## ✨ Features

### 🤵 For Renters
*   **Premium Discovery**: Browse high-quality listings with rich aesthetics and cinematic visuals.
*   **Secure Booking**: Detailed booking flow with check-in/out date selection and guest management.
*   **Mobile Payments**: Integrated with **Chapa SDK** for secure, local digital wallet and card payments.
*   **Real-time Chat**: Direct communication with property owners for inquiries and support.
*   **Rating & Reviews**: Share experiences and view community feedback to make informed decisions.
*   **Favorites**: Save your favorite homes for quick access later.

### 🏨 For Property Owners
*   **Smart Dashboard**: Overview of earnings, active listings, and booking requests.
*   **Wallet System**: Comprehensive wallet to track balance, view detailed transaction history (credits/debits), and manage payouts.
*   **Payout Management**: Securely request withdrawals and configure payout settings.
*   **Listing Management**: Easily list and update property details, amenities, and pricing.
*   **Instant Notifications**: Stay updated with real-time alerts for new bookings and payments.

## 📱 Screenshots

<p align="center">
  <img src="screenshots/photo_2026-01-16_20-10-17.jpg" width="30%" alt="Splash Screen" />
  <img src="screenshots/photo_2026-01-16_20-10-19.jpg" width="30%" alt="Login" />
  <img src="screenshots/photo_2026-01-16_20-10-20.jpg" width="30%" alt="Discovery" />
</p>

<p align="center">
  <img src="screenshots/photo_2026-01-16_20-10-21.jpg" width="30%" alt="Property Details" />
  <img src="screenshots/photo_2026-01-16_20-10-23.jpg" width="30%" alt="Booking Flow" />
  <img src="screenshots/photo_2026-01-16_20-10-24.jpg" width="30%" alt="Payment Screen" />
</p>

<p align="center">
  <img src="screenshots/photo_2026-01-16_20-10-26.jpg" width="30%" alt="Owner Wallet" />
  <img src="screenshots/photo_2026-01-16_20-17-11.jpg" width="30%" alt="Notifications" />
  <img src="screenshots/photo_2026-01-16_20-10-22.jpg" width="30%" alt="Profile" />
</p>

## 🛠 Tech Stack

*   **Frontend**: Flutter (Dart)
*   **Backend**: Firebase Firestore (NoSQL Database)
*   **Security**: Firebase Authentication
*   **Payments**: Chapa SDK
*   **State Management**: StreamBuilder & ChangeNotifiers
*   **UI/UX**: Custom themed Material Design with premium dark/light mode support.

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK (v3.10.4 or higher)
*   Firebase Account
*   Chapa Merchant Account (for real payments)

### Installation
1.  **Clone the repo**:
    ```bash
    git clone https://github.com/binyamcheru/Habesha-Home.git
    ```
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Firebase Setup**: 
    *   Initialize Firebase using `flutterfire configure`.
    *   Enable Email/Password authentication in Firebase Console.
    *   Create a Firestore database.
4.  **Run the app**:
    ```bash
    flutter run
    ```

## 📄 License
This project is for demonstration purposes. All rights reserved.

---
Built with ❤️ for the Ethiopian housing market.
