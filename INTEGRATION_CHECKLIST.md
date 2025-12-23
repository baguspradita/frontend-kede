# ✅ Checklist Integrasi Backend Laravel dengan Flutter

## 🎯 Setup Awal

### 1. Dependencies
- [x] Tambahkan dependencies di pubspec.yaml
  - [x] http: ^1.1.0
  - [x] flutter_secure_storage: ^9.0.0
  - [x] dio: ^5.4.0
  - [x] provider: ^6.1.1
- [x] Jalankan `flutter pub get`

### 2. Base Configuration
- [ ] Update base URL di `lib/config/api_config.dart`
  ```dart
  static const String baseUrl = 'http://10.0.2.2:8000/api/';
  ```
- [ ] Test koneksi Laravel backend (pastikan `php artisan serve` berjalan)
- [ ] Cek CORS configuration di Laravel

### 3. Provider Setup
- [x] Setup MultiProvider di main.dart
- [ ] Test provider dapat diakses di screen

---

## 🔐 Authentication

### Login
- [ ] Update `signin_screen.dart` menggunakan AuthProvider
  - [ ] Import Provider & AuthProvider
  - [ ] Implementasi login function
  - [ ] Tambahkan loading state
  - [ ] Handle error dengan SnackBar
  - [ ] Redirect ke home setelah login sukses
- [ ] Test login dengan kredensial valid
- [ ] Test login dengan kredensial invalid

### Register
- [ ] Update `create_account_screen.dart` menggunakan AuthProvider
  - [ ] Implementasi register function
  - [ ] Validasi form input
  - [ ] Tambahkan loading state
  - [ ] Handle error response
  - [ ] Redirect setelah register sukses
- [ ] Test register dengan data valid
- [ ] Test validasi (email format, password match, dll)

### Logout
- [ ] Implementasi logout di profile/settings screen
- [ ] Clear token setelah logout
- [ ] Redirect ke signin screen
- [ ] Test logout functionality

### Auto-Login Check
- [ ] Implement checkAuthStatus di initState
- [ ] Redirect otomatis ke home jika sudah login
- [ ] Show splash screen saat checking auth
- [ ] Test auto-login setelah app restart

---

## 🛍️ Products

### Product List
- [ ] Update `home_screen.dart`
  - [ ] Load products di initState
  - [ ] Display loading state
  - [ ] Show products in grid/list
  - [ ] Handle empty state
  - [ ] Handle error state
  - [ ] Implement pull-to-refresh
- [ ] Test product list loading
- [ ] Test refresh functionality

### Popular Products
- [ ] Load popular products di home screen
- [ ] Display dalam horizontal scroll
- [ ] Test popular products section

### Deals/Discounts
- [ ] Load deals di home screen
- [ ] Display dengan badge diskon
- [ ] Test deals section

### Product Search
- [ ] Implementasi search functionality
  - [ ] Tambahkan search TextField
  - [ ] Call searchProducts dari provider
  - [ ] Display search results
  - [ ] Handle empty search results
- [ ] Test search dengan berbagai keyword

### Product Detail
- [ ] Update `product_detail_screen.dart`
  - [ ] Load product detail by ID
  - [ ] Display product images
  - [ ] Show product info (name, price, description)
  - [ ] Display discount info jika ada
  - [ ] Add to cart button
  - [ ] Show loading state
- [ ] Test product detail navigation
- [ ] Test add to cart dari detail

---

## 🗂️ Categories

### Category List
- [ ] Update `categories_screen.dart`
  - [ ] Load categories di initState
  - [ ] Display categories in grid/list
  - [ ] Navigate to category detail on tap
  - [ ] Show product count for each category
- [ ] Test category list loading

### Category Detail
- [ ] Update `category_detail_screen.dart`
  - [ ] Load category products
  - [ ] Display category info
  - [ ] Show products in grid
  - [ ] Handle empty category
- [ ] Test category navigation
- [ ] Test products filtering by category

---

## 🛒 Cart

### View Cart
- [ ] Update `cart_screen.dart`
  - [ ] Load cart di initState
  - [ ] Display cart items
  - [ ] Show product image & info
  - [ ] Display quantity & subtotal
  - [ ] Show total amount
  - [ ] Handle empty cart
- [ ] Test cart loading

### Add to Cart
- [ ] Implement add to cart dari product list
- [ ] Implement add to cart dari product detail
- [ ] Show success message setelah add
- [ ] Update cart badge count
- [ ] Test add to cart functionality

### Update Quantity
- [ ] Tambahkan increment button
- [ ] Tambahkan decrement button
- [ ] Update quantity via TextField
- [ ] Reload cart setelah update
- [ ] Test quantity update

### Remove Item
- [ ] Tambahkan remove button untuk setiap item
- [ ] Show confirmation dialog
- [ ] Remove item on confirm
- [ ] Update cart display
- [ ] Test remove functionality

### Clear Cart
- [ ] Tambahkan "Clear Cart" button
- [ ] Show confirmation dialog
- [ ] Clear all items on confirm
- [ ] Show empty cart message
- [ ] Test clear cart

### Cart Badge
- [ ] Tambahkan cart icon di AppBar
- [ ] Show badge dengan item count
- [ ] Update badge saat cart berubah
- [ ] Navigate to cart on tap
- [ ] Test badge update

---

## 🚀 Advanced Features (Optional)

### Orders
- [ ] Buat OrderService
- [ ] Buat OrderProvider
- [ ] Implement checkout functionality
- [ ] Display order history
- [ ] Show order detail
- [ ] Implement order tracking
- [ ] Test order flow

### Addresses
- [ ] Buat AddressService
- [ ] Buat AddressProvider
- [ ] List user addresses
- [ ] Add new address
- [ ] Edit address
- [ ] Delete address
- [ ] Set default address
- [ ] Test address management

### Wishlist/Favorites
- [ ] Buat FavoriteService
- [ ] Buat FavoriteProvider
- [ ] Add to favorites
- [ ] Remove from favorites
- [ ] Display favorites list
- [ ] Test favorites functionality

### Reviews
- [ ] Buat ReviewService
- [ ] Display product reviews
- [ ] Write review
- [ ] Edit review
- [ ] Delete review
- [ ] Test review functionality

### Notifications
- [ ] Buat NotificationService
- [ ] Display notifications list
- [ ] Mark as read
- [ ] Delete notification
- [ ] Test notifications

### Payments
- [ ] Buat PaymentService
- [ ] Integrate payment gateway
- [ ] Process payment
- [ ] Check payment status
- [ ] Test payment flow

---

## 🎨 UI/UX Enhancements

### Loading States
- [ ] Implement shimmer for loading
- [ ] Show skeleton screens
- [ ] Add progress indicators
- [ ] Test loading animations

### Error Handling
- [ ] Implement retry mechanism
- [ ] Show user-friendly error messages
- [ ] Add error illustrations
- [ ] Test error scenarios

### Animations
- [ ] Add page transitions
- [ ] Implement smooth scrolling
- [ ] Add micro-interactions
- [ ] Test animations performance

### Images
- [ ] Implement image caching
- [ ] Add placeholder images
- [ ] Handle image loading errors
- [ ] Optimize image sizes

---

## 🧪 Testing

### Manual Testing
- [ ] Test login flow
- [ ] Test registration
- [ ] Test product browsing
- [ ] Test search functionality
- [ ] Test cart operations
- [ ] Test checkout process
- [ ] Test pada Android emulator
- [ ] Test pada physical device
- [ ] Test pada iOS simulator (jika ada Mac)

### API Testing
- [ ] Test semua endpoint dengan Postman
- [ ] Verify response format
- [ ] Test error responses
- [ ] Test authentication flow

### Edge Cases
- [ ] Test dengan internet lambat
- [ ] Test tanpa koneksi internet
- [ ] Test dengan data kosong
- [ ] Test dengan token expired
- [ ] Test dengan invalid input

---

## 📱 Platform Configuration

### Android
- [ ] Add Internet permission di AndroidManifest.xml
- [ ] Enable cleartext traffic untuk HTTP
- [ ] Test pada Android device

### iOS
- [ ] Update Info.plist untuk HTTP
- [ ] Test pada iOS simulator
- [ ] Test pada iOS device

---

## 📝 Documentation

### Code Documentation
- [ ] Tambahkan comments pada code penting
- [ ] Document API usage
- [ ] Add README untuk setiap feature

### User Documentation
- [ ] Buat user guide
- [ ] Document fitur-fitur app
- [ ] Add screenshots

---

## 🚀 Deployment Preparation

### Backend
- [ ] Setup production database
- [ ] Configure environment variables
- [ ] Setup SSL certificate
- [ ] Deploy ke server/hosting
- [ ] Test production API

### Frontend
- [ ] Update base URL ke production
- [ ] Build release APK/IPA
- [ ] Test release build
- [ ] Prepare app store assets

---

## 📊 Progress Tracking

**Total Tasks**: ~150
**Completed**: ___
**In Progress**: ___
**Not Started**: ___

**Estimated Completion**: ___________

---

## 🎯 Priority Tasks (Must Complete)

1. [ ] Setup base URL configuration
2. [ ] Implement login functionality
3. [ ] Implement product list display
4. [ ] Implement add to cart
5. [ ] Implement cart display
6. [ ] Test complete user flow: Login → Browse → Add to Cart → View Cart

---

## 💡 Notes & Issues

```
Catatan masalah atau hal penting:

1. 

2. 

3. 

```

---

**Last Updated**: _____________
**Updated By**: _____________

---

Print checklist ini dan tandai setiap task yang sudah selesai! ✅
