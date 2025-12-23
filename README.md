# 🛒 Kede - Grocery Mobile App

Flutter mobile application untuk grocery shopping yang terintegrasi dengan backend Laravel REST API.

## 📱 Tentang Aplikasi

Kede adalah aplikasi mobile e-commerce untuk grocery shopping yang menyediakan fitur lengkap seperti:
- 🔐 Authentication (Login, Register, Forgot Password)
- 🛍️ Product Browsing dengan kategori
- 🔍 Product Search
- 🛒 Shopping Cart Management
- ⭐ Product Reviews & Ratings
- 📦 Order Management
- 💳 Payment Integration
- 🔔 Notifications
- ❤️ Wishlist/Favorites

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (3.0.0 atau lebih baru)
- Dart SDK
- Android Studio / VS Code
- Laravel Backend (lihat folder `restapi-kede`)

### Installation

1. **Clone repository**
   ```bash
   git clone <repository-url>
   cd "Kede - Grocery Mobile App"
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Konfigurasi Base URL**
   
   Edit `lib/config/api_config.dart`:
   ```dart
   static const String baseUrl = 'http://10.0.2.2:8000/api/';
   ```
   
   Sesuaikan dengan environment:
   - Android Emulator: `http://10.0.2.2:8000/api/`
   - iOS Simulator: `http://127.0.0.1:8000/api/`
   - Physical Device: `http://YOUR_IP:8000/api/`

4. **Run Laravel Backend**
   ```bash
   cd ../restapi-kede
   php artisan serve
   ```

5. **Run Flutter App**
   ```bash
   flutter run
   ```

## 📚 Dokumentasi

### Panduan Integrasi
- 📖 **[INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md)** - Panduan lengkap integrasi dengan backend
- 📋 **[IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)** - Summary implementasi & checklist
- ⚡ **[QUICK_API_REFERENCE.md](QUICK_API_REFERENCE.md)** - Quick reference untuk penggunaan API
- 📂 **[FILE_STRUCTURE.md](FILE_STRUCTURE.md)** - Struktur file & folder
- ✅ **[INTEGRATION_CHECKLIST.md](INTEGRATION_CHECKLIST.md)** - Checklist progress integrasi

### Backend Documentation
- 🔗 **[API_FOR_FLUTTER.md](../restapi-kede/API_FOR_FLUTTER.md)** - Dokumentasi API endpoints

## 🏗️ Arsitektur

### State Management
Aplikasi menggunakan **Provider** pattern untuk state management:
- `AuthProvider` - Manajemen autentikasi & user state
- `ProductProvider` - Manajemen data produk
- `CartProvider` - Manajemen shopping cart
- `CategoryProvider` - Manajemen kategori

### Services Layer
Services menangani komunikasi dengan backend API:
- `AuthService` - Login, register, logout, profile
- `ProductService` - Product CRUD, search, filters
- `CartService` - Cart operations
- `CategoryService` - Category operations

### Models
Data models untuk parsing JSON dari API:
- `User`, `LoginResponse`
- `Product`, `Category`
- `Cart`, `CartItem`

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1               # State management
  http: ^1.1.0                   # HTTP client
  flutter_secure_storage: ^9.0.0 # Secure token storage
  dio: ^5.4.0                    # Advanced HTTP client
  cached_network_image: ^3.3.0   # Image caching
  image_picker: ^1.0.7           # Image picker
```

## 🎨 Design System

### Colors
- Primary: `#6BBE3D` (Green)
- Secondary: `#2C3E50` (Dark Blue)
- Text: `#7F8C8D` (Gray)
- Border: `#E0E0E0` (Light Gray)

### Typography
- Headlines: Montserrat/SF Pro
- Body: System default

## 🔧 Configuration

### Android
File: `android/app/src/main/AndroidManifest.xml`
```xml
<uses-permission android:name="android.permission.INTERNET" />
<application android:usesCleartextTraffic="true" ...>
```

### iOS
File: `ios/Runner/Info.plist`
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Manual Testing
1. Pastikan Laravel backend berjalan
2. Run aplikasi: `flutter run`
3. Test flow: Login → Browse Products → Add to Cart → Checkout

## 📱 Supported Platforms
- ✅ Android (5.0+)
- ✅ iOS (12.0+)
- ⏳ Web (dalam pengembangan)
- ⏳ Desktop (dalam pengembangan)

## 🤝 Contributing

1. Fork repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📝 License

This project is licensed under the MIT License.

## 👥 Team

**Kelompok 1 - UTS Project**
- Developer 1
- Developer 2
- Developer 3

## 🙏 Acknowledgments

- Flutter Team
- Laravel Team
- All contributors

## 📞 Support

Jika ada pertanyaan atau issue, silakan:
1. Baca dokumentasi di folder `docs/`
2. Check existing issues di GitHub
3. Create new issue jika diperlukan

---

**Happy Coding! 🚀**

