import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/review_service.dart';
import '../../utils/currency_formatter.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product? product; // Add real product model
  final String productName;
  final String price;
  final double? priceValue;
  final String imageUrl;
  final String category;

  const ProductDetailScreen({
    Key? key,
    this.product,
    required this.productName,
    required this.price,
    this.priceValue,
    required this.imageUrl,
    this.category = 'FRUITS',
  }) : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 4;
  bool isFavorite = false;
  int selectedTab = 0; // 0: Description, 1: Review, 2: Discussion
  late final PageController _pageController;
  late final List<String> _galleryImages;
  int _currentPage = 0;

  // Review state
  List<Review> _reviews = [];
  bool _reviewsLoading = false;
  String? _reviewsError;
  bool _reviewsLoaded = false;

  static const String _loremParagraph =
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.';
  static const List<String> _discussionParagraphs = [
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus sed nisl ac enim porta consectetur. Suspendisse potenti. Proin non augue id ipsum molestie ornare. Integer viverra, urna vel posuere lacinia, tellus mi fermentum massa, a gravida leo lorem vitae nisl.',
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer dapibus porta risus, sit amet dignissim odio accumsan eget. Sed euismod, urna ut placerat varius, turpis tellus posuere lorem, non auctor justo ante et dui.',
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Praesent suscipit, dui eu maximus suscipit, risus libero tincidunt massa, et convallis mauris velit sit amet risus. Nulla facilisi. Maecenas sed dui vel orci bibendum gravida.',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _galleryImages = [
      widget.imageUrl,
      'https://images.unsplash.com/photo-1588167056543-39e4aa7af3bd?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=800&q=80',
    ];

    // Fetch reviews for the header display
    if (widget.product != null) {
      _fetchReviews();
      // Check if product is in wishlist
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final wishlistProvider = Provider.of<WishlistProvider>(context, listen: false);
        setState(() {
          isFavorite = wishlistProvider.isInWishlist(widget.product!.id);
        });
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchReviews() async {
    if (widget.product == null || _reviewsLoaded) return;

    setState(() {
      _reviewsLoading = true;
      _reviewsError = null;
    });

    try {
      final response = await ReviewService.getProductReviews(widget.product!.id);

      if (response['success'] == true) {
        final reviewsData = response['data'] as List;
        setState(() {
          _reviews = reviewsData.map((json) => Review.fromJson(json)).toList();
          _reviewsLoaded = true;
        });
      } else {
        setState(() {
          _reviewsError = response['message'] ?? 'Failed to load reviews';
        });
      }
    } catch (e) {
      setState(() {
        _reviewsError = 'Network error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _reviewsLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final basePrice = widget.priceValue ?? CurrencyFormatter.parseToDouble(widget.price);
    final totalPrice = basePrice * quantity;
    final displayPrice = CurrencyFormatter.rupiah(basePrice);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Image Gallery Section
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.45,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _galleryImages.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          final imageUrl = _galleryImages[index];
                          return Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              }
                              return Container(
                                color: Colors.grey[200],
                                alignment: Alignment.center,
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: const Color(0xFF6BBE3D),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.image,
                                  size: 80,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      // Top Buttons
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildCircleButton(
                                icon: Icons.arrow_back,
                                onTap: () => Navigator.pop(context),
                              ),
                              _buildCircleButton(
                                icon: Icons.share_outlined,
                                onTap: () {
                                  // Share functionality placeholder
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Page Indicator
                      Positioned(
                        bottom: 28,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children:
                              List.generate(_galleryImages.length, (index) {
                            final isActive = index == _currentPage;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: isActive ? 32 : 20,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withOpacity(isActive ? 1 : 0.4),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                // Product Details Card
                Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.08),
                          blurRadius: 20,
                          offset: Offset(0, -8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 160),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF757575),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.productName,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                displayPrice,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF6BBE3D),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      onPressed: () {
                                        if (quantity > 1) {
                                          setState(() {
                                            quantity--;
                                          });
                                        }
                                      },
                                    ),
                                    Text(
                                      '$quantity',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          quantity++;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFFFA726),
                                size: 24,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _calculateAverageRating().toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2C3E50),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '(${_reviews.length} review${_reviews.length != 1 ? 's' : ''})',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF9E9E9E),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  _buildAvatar(
                                      'https://i.pravatar.cc/150?img=1'),
                                  Positioned(
                                    left: 20,
                                    child: _buildAvatar(
                                        'https://i.pravatar.cc/150?img=2'),
                                  ),
                                  Positioned(
                                    left: 40,
                                    child: _buildAvatar(
                                        'https://i.pravatar.cc/150?img=3'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              _buildTab('Description', 0),
                              const SizedBox(width: 24),
                              _buildTab('Review', 1),
                              const SizedBox(width: 24),
                              _buildTab('Disscussion', 2),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildTabContent(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom Buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Favorite Button
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF1744),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF1744).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () async {
                          if (widget.product == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Product information not available'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final wishlistProvider = Provider.of<WishlistProvider>(context, listen: false);
                          setState(() {
                            isFavorite = !isFavorite;
                          });

                          final success = await wishlistProvider.toggleWishlist(widget.product!);
                          
                          if (success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isFavorite ? 'Added to wishlist' : 'Removed from wishlist',
                                ),
                                duration: const Duration(seconds: 2),
                                backgroundColor: const Color(0xFF39B54A),
                              ),
                            );
                          } else if (!success && context.mounted) {
                            // Rollback UI state on failure
                            setState(() {
                              isFavorite = !isFavorite;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  wishlistProvider.errorMessage ?? 'Failed to update wishlist',
                                ),
                                duration: const Duration(seconds: 2),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Add to Cart Button
                    Expanded(
                      child: Consumer<CartProvider>(
                        builder: (context, cartProvider, child) {
                          return Container(
                            height: 64,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6BBE3D),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6BBE3D).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: cartProvider.isLoading 
                                    ? null 
                                    : () async {
                                        if (widget.product != null) {
                                          final success = await cartProvider.addItem(widget.product!.id, quantity);
                                          if (success) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Added to cart successfully!'),
                                                backgroundColor: Color(0xFF6BBE3D),
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                            // Optionally navigate to cart
                                            // Navigator.pushNamed(context, '/cart');
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(cartProvider.errorMessage ?? 'Failed to add to cart'),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        } else {
                                          // Fallback for hardcoded products without ID
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Cannot add demo product to cart. Choose a real product from catalog.'),
                                              backgroundColor: Colors.orange,
                                            ),
                                          );
                                          Navigator.pushNamed(context, '/cart');
                                        }
                                      },
                                borderRadius: BorderRadius.circular(16),
                                child: Center(
                                  child: cartProvider.isLoading
                                      ? const CircularProgressIndicator(color: Colors.white)
                                      : Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Text(
                                              'ADD TO CART',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              CurrencyFormatter.rupiah(totalPrice),
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          );
                        }
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (selectedTab) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 4; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == 3 ? 0 : 18),
                child: Text(
                  _loremParagraph,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF757575),
                    height: 1.6,
                  ),
                ),
              ),
            const SizedBox(height: 100),
          ],
        );
      case 1:
        if (_reviewsLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (_reviewsError != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _reviewsError!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchReviews,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (_reviews.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Text(
                'No reviews yet. Be the first to review this product!',
                style: TextStyle(
                  color: Color(0xFF9E9E9E),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return Column(
          children: [
            for (final review in _reviews) ...[
              _buildReviewItemFromModel(review),
              if (review != _reviews.last)
                const Divider(
                  height: 28,
                  thickness: 1,
                  color: Color(0xFFEAEAEA),
                ),
            ],
            const SizedBox(height: 100),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final paragraph in _discussionParagraphs) ...[
              Text(
                paragraph,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF757575),
                  height: 1.6,
                ),
              ),
              if (paragraph != _discussionParagraphs.last)
                const SizedBox(height: 18),
            ],
            const SizedBox(height: 100),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildReviewItemFromModel(Review review) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: review.user.profileImage != null
                ? Image.network(
                    review.user.profileImage!,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 52,
                        height: 52,
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Icon(Icons.person, color: Color(0xFF9E9E9E)),
                      );
                    },
                  )
                : Container(
                    width: 52,
                    height: 52,
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: Text(
                      review.user.name.isNotEmpty ? review.user.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.user.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                    ),
                    _buildRatingStars(review.rating.toDouble()),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(review.createdAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
                const SizedBox(height: 10),
                if (review.comment != null && review.comment!.isNotEmpty)
                  Text(
                    review.comment!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF757575),
                      height: 1.6,
                    ),
                  ),
                if (review.images != null && review.images!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: review.images!.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              review.images![index],
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 80,
                                  height: 80,
                                  color: Colors.grey.shade200,
                                  alignment: Alignment.center,
                                  child: const Icon(Icons.image, color: Color(0xFF9E9E9E)),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years year${years > 1 ? 's' : ''} ago';
    }
  }

  double _calculateAverageRating() {
    if (_reviews.isEmpty) return 0.0;
    final totalRating = _reviews.fold<int>(0, (sum, review) => sum + review.rating);
    return totalRating / _reviews.length;
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        IconData icon;
        if (rating >= starValue) {
          icon = Icons.star;
        } else if (rating > starValue - 1 && rating < starValue) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }
        return Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFFFFA726),
          ),
        );
      }),
    );
  }

  Widget _buildCircleButton(
      {required IconData icon, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: const Color(0xFF2C3E50)),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildAvatar(String url) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        image: DecorationImage(
          image: NetworkImage(url),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
        // Fetch reviews when review tab is selected
        if (index == 1) {
          _fetchReviews();
        }
      },
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected
                  ? const Color(0xFF2C3E50)
                  : const Color(0xFF9E9E9E),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 3,
            width: title.length * 8.0,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF6BBE3D) : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
