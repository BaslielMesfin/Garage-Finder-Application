# 🚗 GarageFinder

A real-time, location-based mobile application that helps drivers find nearby vehicle repair services during breakdowns. GarageFinder connects users with garages and mechanic services using GPS integration.

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-blue?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Backend-orange?logo=firebase)
![License](https://img.shields.io/badge/License-MIT-green)

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🗺️ **Nearby Garages** | View garages on interactive map sorted by distance |
| 🔍 **Search** | Find garages by name or service type |
| 📞 **Call Garage** | Direct phone call to garage |
| 🧭 **Directions** | Open Google Maps with driving directions |
| ⭐ **Ratings** | Rate garages and see community ratings |
| ❤️ **Favorites** | Save frequently used garages |
| 💡 **Car Tips** | Maintenance tips with symptoms & solutions |
| 🌙 **Dark Mode** | Toggle between light and dark themes |
| 👤 **User Profile** | Manage profile with photo, phone, location |

---

## 📱 Screenshots

*Coming soon*

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.x
- Dart 3.x
- Android Studio or VS Code
- Firebase project (for authentication & database)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/BaslielMesfin/Garage-Finder-Application.git
   cd Garage-Finder-Application
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Enable Authentication (Email/Password, Google Sign-In)
   - Create Firestore database
   - Download `google-services.json` and place in `android/app/`

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 🏗️ Project Structure

```
lib/
├── core/           # Theme, colors, text styles
├── models/         # Data models (Garage, User, Rating)
├── providers/      # State management (Auth, Garage, Theme)
├── screens/        # UI screens
│   ├── auth/       # Login, Sign-up
│   ├── home/       # Home with map
│   ├── search/     # Garage search
│   ├── favorites/  # Saved garages
│   ├── tips/       # Car maintenance tips
│   ├── profile/    # User profile
│   └── garage/     # Garage details
├── services/       # Firebase, Location services
└── widgets/        # Reusable components
```

---

## 🛠️ Tech Stack

- **Framework**: Flutter
- **Language**: Dart
- **Backend**: Firebase (Auth + Firestore)
- **Maps**: flutter_map + OpenStreetMap
- **Navigation**: Google Maps (external)
- **State**: Provider

---

## 📄 Documentation

- [Software Requirements Specification (SRS)](docs/SRS.md)

---

## 👨‍💻 Author

**Basliel Mesfin**

---

## 📝 License

This project is licensed under the MIT License.
