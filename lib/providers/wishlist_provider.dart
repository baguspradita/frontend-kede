import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/wishlist_service.dart';

class WishlistProvider with ChangeNotifier {
  List<Product> _wishlistItems = [];
  bool _isLoading = false;
  String? _errorMessage;
  Set<int> _wishlistProductIds = {};

  List<Product> get wishlistItems => _wishlistItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _wishlistItems.length;

  // Check if product is in wishlist
  bool isInWishlist(int productId) {
    return _wishlistProductIds.contains(productId);
  }

  // Load wishlist items
  Future<void> loadWishlist() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await WishlistService.getWishlist();

    _isLoading = false;

    if (result['success']) {
      _wishlistItems = result['data'] ?? [];
      _wishlistProductIds = _wishlistItems.map((item) => item.id).toSet();
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }

    notifyListeners();
  }

  // Add product to wishlist
  Future<bool> addToWishlist(Product product) async {
    // Optimistically add to UI
    if (!_wishlistProductIds.contains(product.id)) {
      _wishlistItems.add(product);
      _wishlistProductIds.add(product.id);
      notifyListeners();
    }

    final result = await WishlistService.addToWishlist(product.id);

    if (!result['success']) {
      // Rollback on failure
      _wishlistItems.removeWhere((item) => item.id == product.id);
      _wishlistProductIds.remove(product.id);
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }

    return true;
  }

  // Remove product from wishlist
  Future<bool> removeFromWishlist(int productId) async {
    // Find and save the product for potential rollback
    final removedProduct = _wishlistItems.firstWhere(
      (item) => item.id == productId,
      orElse: () => _wishlistItems.first,
    );
    final index = _wishlistItems.indexWhere((item) => item.id == productId);

    // Optimistically remove from UI
    _wishlistItems.removeWhere((item) => item.id == productId);
    _wishlistProductIds.remove(productId);
    notifyListeners();

    final result = await WishlistService.removeFromWishlist(productId);

    if (!result['success']) {
      // Rollback on failure
      if (index != -1) {
        _wishlistItems.insert(index, removedProduct);
        _wishlistProductIds.add(productId);
      }
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }

    return true;
  }

  // Toggle wishlist status
  Future<bool> toggleWishlist(Product product) async {
    if (isInWishlist(product.id)) {
      return await removeFromWishlist(product.id);
    } else {
      return await addToWishlist(product);
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
