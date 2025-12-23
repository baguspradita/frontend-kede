# Integrasi Backend Laravel dengan Flutter

Dokumentasi ini menjelaskan cara integrasi yang telah dilakukan antara backend Laravel dan frontend Flutter.

## 📁 Struktur File yang Dibuat

```
lib/
├── config/
│   └── api_config.dart          # Konfigurasi API dan base URL
├── models/
│   ├── user_model.dart          # Model User dan LoginResponse
│   ├── product_model.dart       # Model Product dan Category
│   └── cart_model.dart          # Model Cart dan CartItem
├── services/
│   ├── token_manager.dart       # Manajemen token menggunakan secure storage
│   ├── auth_service.dart        # Service untuk autentikasi
│   ├── product_service.dart     # Service untuk produk
│   ├── cart_service.dart        # Service untuk cart
│   └── category_service.dart    # Service untuk kategori
└── providers/
    ├── auth_provider.dart       # Provider untuk state management auth
    ├── product_provider.dart    # Provider untuk state management produk
    ├── cart_provider.dart       # Provider untuk state management cart
    └── category_provider.dart   # Provider untuk state management kategori
```

## 🚀 Cara Penggunaan

### 1. Konfigurasi Base URL

Edit file `lib/config/api_config.dart` dan sesuaikan `baseUrl` dengan URL Laravel API Anda:

```dart
static const String baseUrl = 'http://your-api-url.com/api/';
```

**Untuk Development Lokal:**
- Android Emulator: `http://10.0.2.2:8000/api/`
- iOS Simulator: `http://127.0.0.1:8000/api/`
- Physical Device: `http://192.168.x.x:8000/api/` (gunakan IP lokal)

### 2. Setup Providers di Main.dart

Tambahkan MultiProvider di `main.dart`:

```dart
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/category_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
      ],
      child: MyApp(),
    ),
  );
}
```

### 3. Contoh Implementasi Login

```dart
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SignInScreen extends StatelessWidget {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> _login(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await authProvider.login(
      emailController.text,
      passwordController.text,
    );

    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authProvider.errorMessage ?? 'Login failed')),
      );
    }
  }
}
```

### 4. Contoh Mengambil Produk

```dart
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load products saat screen dibuka
    Future.microtask(() {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      productProvider.loadProducts();
      productProvider.loadPopularProducts();
      productProvider.loadDeals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: provider.products.length,
          itemBuilder: (context, index) {
            final product = provider.products[index];
            return ListTile(
              title: Text(product.name),
              subtitle: Text('Rp ${product.price}'),
            );
          },
        );
      },
    );
  }
}
```

### 5. Contoh Menambahkan ke Cart

```dart
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

Future<void> addToCart(BuildContext context, int productId) async {
  final cartProvider = Provider.of<CartProvider>(context, listen: false);
  
  final success = await cartProvider.addItem(productId, 1);
  
  if (success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Item added to cart')),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(cartProvider.errorMessage ?? 'Failed to add item')),
    );
  }
}
```

### 6. Contoh Mengambil Cart

```dart
class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<CartProvider>(context, listen: false).loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        final cart = provider.cart;
        if (cart == null || cart.items.isEmpty) {
          return Center(child: Text('Cart is empty'));
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return ListTile(
                    title: Text(item.product.name),
                    subtitle: Text('Qty: ${item.quantity}'),
                    trailing: Text('Rp ${item.subtotal}'),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Text('Total: Rp ${cart.total}', 
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
```

## 🔐 Autentikasi

Token disimpan secara otomatis menggunakan `flutter_secure_storage` setelah login berhasil. Setiap request yang memerlukan autentikasi akan menggunakan token ini secara otomatis.

### Check Auth Status

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // ... providers lainnya
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Check auth status saat app start
    Provider.of<AuthProvider>(context, listen: false).checkAuthStatus();
    
    return MaterialApp(
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return SplashScreen();
          }
          
          return auth.isAuthenticated ? HomeScreen() : SignInScreen();
        },
      ),
    );
  }
}
```

## 📦 Dependencies yang Diperlukan

Pastikan dependencies berikut sudah ditambahkan ke `pubspec.yaml`:

```yaml
dependencies:
  http: ^1.1.0
  flutter_secure_storage: ^9.0.0
  dio: ^5.4.0
  provider: ^6.1.1
```

Jalankan:
```bash
flutter pub get
```

## 🌐 Endpoint API yang Tersedia

### Authentication
- `POST /auth/register` - Registrasi user baru
- `POST /auth/login` - Login
- `POST /auth/logout` - Logout (authenticated)
- `POST /auth/forgot-password` - Forgot password

### Products
- `GET /products` - List produk
- `GET /products/search?query=...` - Search produk
- `GET /products/popular` - Produk populer
- `GET /products/deals` - Produk diskon
- `GET /products/{id}` - Detail produk

### Categories
- `GET /categories` - List kategori
- `GET /categories/{id}` - Detail kategori
- `GET /categories/{id}/products` - Produk dalam kategori

### Cart (Authenticated)
- `GET /cart` - Lihat cart
- `POST /cart/items` - Tambah item
- `PUT /cart/items/{id}` - Update quantity
- `DELETE /cart/items/{id}` - Hapus item
- `DELETE /cart` - Kosongkan cart

## 🛠️ Troubleshooting

### 1. Connection Error

Jika mendapat error koneksi:
- Pastikan Laravel server sudah berjalan
- Periksa base URL sudah benar
- Untuk Android Emulator gunakan `10.0.2.2` bukan `localhost`
- Pastikan CORS sudah dikonfigurasi di Laravel

### 2. 401 Unauthorized

Jika mendapat 401:
- Pastikan token valid
- Cek apakah token sudah tersimpan dengan benar
- Logout dan login ulang

### 3. Token Expired

Implementasi refresh token bisa ditambahkan di interceptor Dio atau http client.

## 📱 Platform Configuration

### Android

Tambahkan permission di `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Untuk development dengan HTTP (non-HTTPS), tambahkan:

```xml
<application
    android:usesCleartextTraffic="true"
    ...>
```

### iOS

Update `ios/Runner/Info.plist`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 📝 Notes

- Semua model sudah mendukung JSON serialization
- Error handling sudah diimplementasikan di setiap service
- Token management menggunakan secure storage
- State management menggunakan Provider pattern
- Semua API call asynchronous dengan Future

## 🎯 Next Steps

1. Implementasi service untuk:
   - Orders
   - Addresses
   - Favorites
   - Notifications
   - Reviews
   - Payments

2. Tambahkan error handling yang lebih robust
3. Implementasi refresh token mechanism
4. Tambahkan loading states dan shimmer effects
5. Implementasi caching untuk offline support

---

**Happy Coding! 🚀**
