class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final int stock;
  final String? unit;
  final List<String> images;
  final Category? category;
  final double? rating;
  final int? reviewCount;
  final bool? isFavorite;
  final DateTime? createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.stock,
    this.unit,
    required this.images,
    this.category,
    this.rating,
    this.reviewCount,
    this.isFavorite,
    this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    List<String> imageList = [];
    if (json['images'] != null) {
      if (json['images'] is List) {
        imageList = (json['images'] as List).map((e) => e.toString()).toList();
      } else if (json['images'] is String) {
        imageList = [json['images'] as String];
      }
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    double? parseOptionalDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: parseDouble(json['price']),
      discountPrice: parseOptionalDouble(json['discount_price']),
      stock: json['stock'] is int ? json['stock'] as int : int.tryParse(json['stock'].toString()) ?? 0,
      unit: json['unit'] as String?,
      images: imageList,
      category: json['category'] != null 
          ? Category.fromJson(json['category'] as Map<String, dynamic>) 
          : null,
      rating: parseOptionalDouble(json['rating']),
      reviewCount: json['review_count'] is int ? json['review_count'] as int : int.tryParse(json['review_count'].toString()),
      isFavorite: json['is_favorite'] is bool ? json['is_favorite'] as bool : (json['is_favorite'] == 1 || json['is_favorite'] == '1'),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'stock': stock,
      'unit': unit,
      'images': images,
      'category': category?.toJson(),
      'rating': rating,
      'review_count': reviewCount,
      'is_favorite': isFavorite,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  double get finalPrice => discountPrice ?? price;
  
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  
  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((price - discountPrice!) / price) * 100).round();
  }
}

class Category {
  final int id;
  final String name;
  final String? description;
  final String? image;
  final int? productCount;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.image,
    this.productCount,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      productCount: json['product_count'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'product_count': productCount,
    };
  }
}
