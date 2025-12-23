# 🚀 Quick API Integration Reference

Panduan cepat untuk mengintegrasikan API ke dalam screen Flutter Anda.

## 📋 Table of Contents
1. [Authentication](#authentication)
2. [Products](#products)
3. [Categories](#categories)
4. [Cart](#cart)
5. [Common Patterns](#common-patterns)

---

## Authentication

### Import yang Diperlukan
```dart
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/providers/auth_provider.dart';
```

### Login
```dart
Future<void> _login() async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  
  final success = await authProvider.login(
    'user@example.com',
    'password123',
  );

  if (success) {
    Navigator.pushReplacementNamed(context, '/home');
  } else {
    // Show error: authProvider.errorMessage
  }
}
```

### Register
```dart
Future<void> _register() async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  
  final success = await authProvider.register(
    name: 'John Doe',
    email: 'john@example.com',
    password: 'password123',
    passwordConfirmation: 'password123',
  );

  if (success) {
    // Registration successful
    Navigator.pop(context);
  }
}
```

### Logout
```dart
Future<void> _logout() async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  await authProvider.logout();
  Navigator.pushReplacementNamed(context, '/signin');
}
```

### Check Auth Status
```dart
@override
void initState() {
  super.initState();
  Provider.of<AuthProvider>(context, listen: false).checkAuthStatus();
}

// Di Widget
Consumer<AuthProvider>(
  builder: (context, auth, child) {
    if (auth.isAuthenticated) {
      return HomeScreen();
    } else {
      return SignInScreen();
    }
  },
)
```

### Get Current User
```dart
Consumer<AuthProvider>(
  builder: (context, auth, child) {
    if (auth.user != null) {
      return Text('Hello, ${auth.user!.name}');
    }
    return Text('Not logged in');
  },
)
```

---

## Products

### Import yang Diperlukan
```dart
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/providers/product_provider.dart';
```

### Load All Products
```dart
@override
void initState() {
  super.initState();
  Future.microtask(() {
    Provider.of<ProductProvider>(context, listen: false).loadProducts();
  });
}
```

### Display Products
```dart
Consumer<ProductProvider>(
  builder: (context, productProvider, child) {
    if (productProvider.isLoading) {
      return CircularProgressIndicator();
    }

    return ListView.builder(
      itemCount: productProvider.products.length,
      itemBuilder: (context, index) {
        final product = productProvider.products[index];
        return ListTile(
          title: Text(product.name),
          subtitle: Text('Rp ${product.finalPrice}'),
          trailing: product.hasDiscount 
            ? Chip(label: Text('-${product.discountPercentage}%'))
            : null,
        );
      },
    );
  },
)
```

### Load Popular Products
```dart
Future.microtask(() {
  Provider.of<ProductProvider>(context, listen: false).loadPopularProducts();
});

// Display
Consumer<ProductProvider>(
  builder: (context, provider, child) {
    return ListView.builder(
      itemCount: provider.popularProducts.length,
      itemBuilder: (context, index) {
        final product = provider.popularProducts[index];
        // ... build your UI
      },
    );
  },
)
```

### Load Deals/Discounts
```dart
Provider.of<ProductProvider>(context, listen: false).loadDeals();

// Access via: productProvider.deals
```

### Search Products
```dart
final searchController = TextEditingController();

void _search() {
  Provider.of<ProductProvider>(context, listen: false)
    .searchProducts(searchController.text);
}

TextField(
  controller: searchController,
  onSubmitted: (_) => _search(),
  decoration: InputDecoration(
    hintText: 'Search products...',
    suffixIcon: IconButton(
      icon: Icon(Icons.search),
      onPressed: _search,
    ),
  ),
)
```

### Get Product Detail
```dart
Future<void> _loadProductDetail(int productId) async {
  await Provider.of<ProductProvider>(context, listen: false)
    .loadProductDetail(productId);
}

// Access via: productProvider.selectedProduct
Consumer<ProductProvider>(
  builder: (context, provider, child) {
    final product = provider.selectedProduct;
    if (product == null) return CircularProgressIndicator();
    
    return Column(
      children: [
        Text(product.name),
        Text('Rp ${product.finalPrice}'),
        Text(product.description),
      ],
    );
  },
)
```

---

## Categories

### Import yang Diperlukan
```dart
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/providers/category_provider.dart';
```

### Load Categories
```dart
@override
void initState() {
  super.initState();
  Future.microtask(() {
    Provider.of<CategoryProvider>(context, listen: false).loadCategories();
  });
}
```

### Display Categories
```dart
Consumer<CategoryProvider>(
  builder: (context, categoryProvider, child) {
    if (categoryProvider.isLoading) {
      return CircularProgressIndicator();
    }

    return ListView.builder(
      itemCount: categoryProvider.categories.length,
      itemBuilder: (context, index) {
        final category = categoryProvider.categories[index];
        return ListTile(
          title: Text(category.name),
          subtitle: Text('${category.productCount ?? 0} products'),
          onTap: () => _loadCategoryProducts(category.id),
        );
      },
    );
  },
)
```

### Load Products by Category
```dart
Future<void> _loadCategoryProducts(int categoryId) async {
  final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
  await categoryProvider.loadCategoryProducts(categoryId);
}

// Display
Consumer<CategoryProvider>(
  builder: (context, provider, child) {
    return ListView.builder(
      itemCount: provider.categoryProducts.length,
      itemBuilder: (context, index) {
        final product = provider.categoryProducts[index];
        // ... build your UI
      },
    );
  },
)
```

---

## Cart

### Import yang Diperlukan
```dart
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/providers/cart_provider.dart';
```

### Load Cart
```dart
@override
void initState() {
  super.initState();
  Future.microtask(() {
    Provider.of<CartProvider>(context, listen: false).loadCart();
  });
}
```

### Add to Cart
```dart
Future<void> _addToCart(int productId, int quantity) async {
  final cartProvider = Provider.of<CartProvider>(context, listen: false);
  
  final success = await cartProvider.addItem(productId, quantity);
  
  if (success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added to cart!')),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(cartProvider.errorMessage ?? 'Failed')),
    );
  }
}
```

### Display Cart
```dart
Consumer<CartProvider>(
  builder: (context, cartProvider, child) {
    final cart = cartProvider.cart;
    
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
          child: Column(
            children: [
              Text('Subtotal: Rp ${cart.subtotal}'),
              Text('Total: Rp ${cart.total}', 
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  },
)
```

### Update Cart Item
```dart
Future<void> _updateQuantity(int itemId, int newQuantity) async {
  await Provider.of<CartProvider>(context, listen: false)
    .updateItem(itemId, newQuantity);
}

// Increment
cartProvider.incrementItem(itemId);

// Decrement
cartProvider.decrementItem(itemId);
```

### Remove from Cart
```dart
Future<void> _removeItem(int itemId) async {
  await Provider.of<CartProvider>(context, listen: false)
    .removeItem(itemId);
}
```

### Clear Cart
```dart
Future<void> _clearCart() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Clear Cart?'),
      content: Text('Are you sure you want to clear your cart?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Clear'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    await Provider.of<CartProvider>(context, listen: false).clearCart();
  }
}
```

### Cart Badge
```dart
Consumer<CartProvider>(
  builder: (context, cart, child) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(Icons.shopping_cart),
          onPressed: () => Navigator.pushNamed(context, '/cart'),
        ),
        if (cart.itemCount > 0)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${cart.itemCount}',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
      ],
    );
  },
)
```

---

## Common Patterns

### Loading State
```dart
Consumer<SomeProvider>(
  builder: (context, provider, child) {
    if (provider.isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    
    // Your content
    return YourWidget();
  },
)
```

### Error Handling
```dart
Consumer<SomeProvider>(
  builder: (context, provider, child) {
    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 48, color: Colors.red),
            SizedBox(height: 16),
            Text(provider.errorMessage!),
            ElevatedButton(
              onPressed: () => provider.loadData(),
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }
    
    // Your content
    return YourWidget();
  },
)
```

### Pull to Refresh
```dart
Future<void> _handleRefresh() async {
  await Provider.of<ProductProvider>(context, listen: false).loadProducts();
}

RefreshIndicator(
  onRefresh: _handleRefresh,
  child: ListView.builder(
    // Your list
  ),
)
```

### Image Loading
```dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:uts_kelompok1/config/api_config.dart';

Widget _buildProductImage(String imageUrl) {
  // Handle both relative and absolute URLs
  final fullUrl = imageUrl.startsWith('http')
      ? imageUrl
      : '${ApiConfig.baseUrl.replaceAll('/api/', '')}$imageUrl';
      
  return CachedNetworkImage(
    imageUrl: fullUrl,
    placeholder: (context, url) => CircularProgressIndicator(),
    errorWidget: (context, url, error) => Icon(Icons.error),
  );
}
```

### Show Success/Error Message
```dart
void _showMessage(String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red : Colors.green,
      duration: Duration(seconds: 2),
    ),
  );
}
```

### Confirm Dialog
```dart
Future<bool> _showConfirmDialog(String title, String message) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Confirm'),
        ),
      ],
    ),
  );
  
  return confirmed ?? false;
}
```

---

## 💡 Tips

1. **Always use `listen: false`** when calling provider methods inside functions
2. **Use Consumer** when you want to rebuild on provider changes
3. **Check loading state** before showing data
4. **Handle errors gracefully** with user-friendly messages
5. **Use pull-to-refresh** for better UX
6. **Show loading indicators** during async operations
7. **Clear errors** after showing them to prevent stale error states

---

## 🔗 Related Files

- Full Guide: `INTEGRATION_GUIDE.md`
- Implementation Summary: `IMPLEMENTATION_SUMMARY.md`
- API Documentation: `../restapi-kede/API_FOR_FLUTTER.md`
- Example Screens: `lib/screens/examples/`

---

**Happy Coding! 🎉**
