class Review {
  final int id;
  final int productId;
  final int userId;
  final int orderId;
  final int rating;
  final String? comment;
  final List<String>? images;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ReviewUser user;

  Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.orderId,
    required this.rating,
    this.comment,
    this.images,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      userId: json['user_id'] as int,
      orderId: json['order_id'] as int,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      images: json['images'] != null
          ? List<String>.from(json['images'] as List)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      user: ReviewUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'user_id': userId,
      'order_id': orderId,
      'rating': rating,
      'comment': comment,
      'images': images,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'user': user.toJson(),
    };
  }
}

class ReviewUser {
  final int id;
  final String name;
  final String? email;
  final String? profileImage;

  ReviewUser({
    required this.id,
    required this.name,
    this.email,
    this.profileImage,
  });

  factory ReviewUser.fromJson(Map<String, dynamic> json) {
    return ReviewUser(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String?,
      profileImage: json['profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profile_image': profileImage,
    };
  }
}