import 'product_model.dart';

class CartItem {
  final int id;
  final Product product;
  final int quantity;
  final double subtotal;

  CartItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return CartItem(
      id: json['id'] as int,
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] is int ? json['quantity'] as int : int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      subtotal: parseDouble(json['subtotal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.toJson(),
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}

class Cart {
  final List<CartItem> items;
  final double subtotal;
  final double? tax;
  final double? discount;
  final double? shipping;
  final double total;

  Cart({
    required this.items,
    required this.subtotal,
    this.tax,
    this.discount,
    this.shipping,
    required this.total,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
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

    List<CartItem> itemList = [];
    if (json['items'] != null && json['items'] is List) {
      itemList = (json['items'] as List)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    // Handle potential key mismatch between API ('total_amount') and model ('subtotal'/'total')
    final subtotalValue = parseDouble(json['subtotal'] ?? json['total_amount']);

    return Cart(
      items: itemList,
      subtotal: subtotalValue,
      tax: parseOptionalDouble(json['tax']),
      discount: parseOptionalDouble(json['discount']),
      shipping: parseOptionalDouble(json['shipping']),
      total: parseDouble(json['total'] ?? json['total_amount'] ?? subtotalValue),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'shipping': shipping,
      'total': total,
    };
  }

  int get itemCount => items.length;
  
  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);
}
