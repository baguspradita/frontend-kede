import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../services/cart_service.dart';

class CartProvider with ChangeNotifier {
  Cart? _cart;
  bool _isLoading = false;
  String? _errorMessage;

  Cart? get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  int get itemCount => _cart?.itemCount ?? 0;
  int get totalQuantity => _cart?.totalQuantity ?? 0;
  double get subtotal => _cart?.subtotal ?? 0.0;
  double get total => _cart?.total ?? 0.0;

  // Load cart
  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();

    final result = await CartService.getCart();

    _isLoading = false;

    if (result['success']) {
      _cart = result['data'];
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }
    
    notifyListeners();
  }

  // Add item to cart
  Future<bool> addItem(int productId, int quantity) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await CartService.addItem(
      productId: productId,
      quantity: quantity,
    );

    _isLoading = false;

    if (result['success']) {
      await loadCart(); // Reload cart after adding
      _errorMessage = null;
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Update item quantity
  Future<bool> updateItem(int itemId, int quantity) async {
    if (quantity <= 0) {
      return await removeItem(itemId);
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await CartService.updateItem(
      itemId: itemId,
      quantity: quantity,
    );

    _isLoading = false;

    if (result['success']) {
      await loadCart(); // Reload cart after updating
      _errorMessage = null;
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeItem(int itemId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await CartService.removeItem(itemId);

    _isLoading = false;

    if (result['success']) {
      await loadCart(); // Reload cart after removing
      _errorMessage = null;
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Clear cart
  Future<bool> clearCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await CartService.clearCart();

    _isLoading = false;

    if (result['success']) {
      _cart = null;
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Increment item quantity
  Future<void> incrementItem(int itemId) async {
    final item = _cart?.items.firstWhere((item) => item.id == itemId);
    if (item != null) {
      await updateItem(itemId, item.quantity + 1);
    }
  }

  // Decrement item quantity
  Future<void> decrementItem(int itemId) async {
    final item = _cart?.items.firstWhere((item) => item.id == itemId);
    if (item != null) {
      if (item.quantity > 1) {
        await updateItem(itemId, item.quantity - 1);
      } else {
        await removeItem(itemId);
      }
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
