import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/category_service.dart';

class CategoryProvider with ChangeNotifier {
  List<Category> _categories = [];
  Category? _selectedCategory;
  List<Product> _categoryProducts = [];
  
  bool _isLoading = false;
  bool _isLoadingProducts = false;
  String? _errorMessage;

  List<Category> get categories => _categories;
  Category? get selectedCategory => _selectedCategory;
  List<Product> get categoryProducts => _categoryProducts;
  
  bool get isLoading => _isLoading;
  bool get isLoadingProducts => _isLoadingProducts;
  String? get errorMessage => _errorMessage;

  // Load categories
  Future<void> loadCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await CategoryService.getCategories();

    _isLoading = false;

    if (result['success']) {
      _categories = result['data'];
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }
    
    notifyListeners();
  }

  // Load category detail
  Future<void> loadCategoryDetail(int categoryId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await CategoryService.getCategoryDetail(categoryId);

    _isLoading = false;

    if (result['success']) {
      _selectedCategory = result['data'];
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }
    
    notifyListeners();
  }

  // Load products by category
  Future<void> loadCategoryProducts(int categoryId) async {
    _isLoadingProducts = true;
    _errorMessage = null;
    notifyListeners();

    final result = await CategoryService.getCategoryProducts(categoryId);

    _isLoadingProducts = false;

    if (result['success']) {
      _categoryProducts = result['data'];
      _errorMessage = null;
    } else {
      _errorMessage = result['message'];
    }
    
    notifyListeners();
  }

  // Select category
  void selectCategory(Category category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Clear selected category
  void clearSelectedCategory() {
    _selectedCategory = null;
    _categoryProducts = [];
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
