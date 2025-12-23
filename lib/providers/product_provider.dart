import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> _popularProducts = [];
  List<Product> _deals = [];
  Product? _selectedProduct;
  
  bool _isLoading = false;
  bool _isLoadingPopular = false;
  bool _isLoadingDeals = false;
  String? _errorMessage;

  List<Product> get products => _products;
  List<Product> get popularProducts => _popularProducts;
  List<Product> get deals => _deals;
  Product? get selectedProduct => _selectedProduct;
  
  bool get isLoading => _isLoading;
  bool get isLoadingPopular => _isLoadingPopular;
  bool get isLoadingDeals => _isLoadingDeals;
  String? get errorMessage => _errorMessage;

  // Load products
  Future<void> loadProducts({int? categoryId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await ProductService.getProducts(categoryId: categoryId);

    _isLoading = false;

    if (result['success']) {
      _products = result['data'];
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }
    
    notifyListeners();
  }

  // Load popular products
  Future<void> loadPopularProducts() async {
    _isLoadingPopular = true;
    notifyListeners();

    final result = await ProductService.getPopularProducts();

    _isLoadingPopular = false;

    if (result['success']) {
      _popularProducts = result['data'];
    }
    
    notifyListeners();
  }

  // Load deals
  Future<void> loadDeals() async {
    _isLoadingDeals = true;
    notifyListeners();

    final result = await ProductService.getDeals();

    _isLoadingDeals = false;

    if (result['success']) {
      _deals = result['data'];
    }
    
    notifyListeners();
  }

  // Search products
  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      await loadProducts();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await ProductService.searchProducts(query);

    _isLoading = false;

    if (result['success']) {
      _products = result['data'];
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }
    
    notifyListeners();
  }

  // Load product detail
  Future<void> loadProductDetail(int productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await ProductService.getProductDetail(productId);

    _isLoading = false;

    if (result['success']) {
      _selectedProduct = result['data'];
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }
    
    notifyListeners();
  }

  // Clear selected product
  void clearSelectedProduct() {
    _selectedProduct = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
