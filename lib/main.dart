import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/screens/auth/create_account_screen.dart';
import 'package:uts_kelompok1/screens/auth/signin_screen.dart';
import 'package:uts_kelompok1/screens/account/profile_screen.dart';
import 'package:uts_kelompok1/screens/account/address_list_screen.dart';
import 'package:uts_kelompok1/screens/account/add_address_screen.dart';
import 'package:uts_kelompok1/screens/account/order_list_screen.dart';
import 'package:uts_kelompok1/screens/cart/cart_screen.dart';
import 'package:uts_kelompok1/screens/cart/checkout_screen.dart';
import 'package:uts_kelompok1/screens/home/home_screen.dart';
import 'package:uts_kelompok1/screens/onboarding/onboarding_page_view.dart';
import 'package:uts_kelompok1/screens/reviews/write_review_screen.dart';

// Import providers untuk integrasi backend
import 'package:uts_kelompok1/providers/auth_provider.dart';
import 'package:uts_kelompok1/providers/product_provider.dart';
import 'package:uts_kelompok1/providers/cart_provider.dart';
import 'package:uts_kelompok1/providers/category_provider.dart';
import 'package:uts_kelompok1/providers/wishlist_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kede - Grocery App',
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/welcome': (context) => const OnboardingPageView(),
        '/signin': (context) => const SignInScreen(),
        '/create-account': (context) => const CreateAccountScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/addresses': (context) => const AddressListScreen(),
        '/add-address': (context) => const AddAddressScreen(),
        '/orders': (context) => const OrderListScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/write-review': (context) => const WriteReviewScreen(),
      },
      theme: ThemeData(
        primaryColor: const Color(0xFF6BBE3D),
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF6BBE3D),
          secondary: const Color(0xFF2C3E50),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6BBE3D),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            minimumSize: const Size(double.infinity, 56),
          ),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            color: Color(0xFF7F8C8D),
            fontSize: 16,
          ),
          labelLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Periksa status autentikasi saat aplikasi dimulai
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6BBE3D),
              ),
            ),
          );
        }

        if (auth.isAuthenticated) {
          return const HomeScreen();
        } else {
          return const OnboardingPageView();
        }
      },
    );
  }
}
