import 'package:flutter/material.dart';
import '../../models/cart_model.dart';
import '../../services/review_service.dart';

class WriteReviewScreen extends StatefulWidget {
  const WriteReviewScreen({Key? key}) : super(key: key);

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  double _rating = 3.0;
  final TextEditingController _commentController = TextEditingController();
  int? _orderId;
  List<CartItem>? _products;
  CartItem? _selectedProduct;
  bool _submitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _orderId = args['orderId'] as int?;
      _products = args['products'] as List<CartItem>?;
      if (_products != null && _products!.isNotEmpty) {
        _selectedProduct = _products!.first;
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_orderId == null || _selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order information is missing')),
      );
      return;
    }

    setState(() => _submitting = true);

    final res = await ReviewService.createReview(
      orderId: _orderId!,
      productId: _selectedProduct!.product.id,
      rating: _rating.round(),
      comment: _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
    );

    setState(() => _submitting = false);

    if (res['success'] == true) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Review submitted'),
          content: const Text('Thank you for your review!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
      final msg = res['message'] ?? 'Failed to submit review';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF9),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (_selectedProduct != null) ...[
              Text(
                'Review: ${_selectedProduct!.product.name}',
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],
            const Text(
              'Rate this product',
              style: TextStyle(
                color: Color(0xFF111827),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Jangan lupa berikan rating dan ulasan Anda untuk membantu kami meningkatkan kualitas produk dan layanan kami.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              _rating.toStringAsFixed(1),
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 36,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _buildStarRow(),
            const SizedBox(height: 32),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Let us know what you think',
                style: TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildReviewField(),
            if (_products != null && _products!.length > 1) ...[
              const SizedBox(height: 20),
              _buildProductSelector(),
            ],
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _submitting ? null : _submitReview,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF39B54A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('SUBMIT REVIEW'),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leadingWidth: 72,
      leading: Padding(
        padding: const EdgeInsets.only(left: 18, top: 8, bottom: 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1.4),
            ),
            child: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50)),
          ),
        ),
      ),
      title: const Text(
        'Write Reviews',
        style: TextStyle(
          color: Color(0xFF111827),
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
      ),
    );
  }

  Widget _buildStarRow() {
    const Color activeColor = Color(0xFFFF9F1C);
    const Color inactiveColor = Color(0xFFE2E8F0);
    final int filledStars = _rating.floor();
    final bool hasHalf = (_rating - filledStars) >= 0.5;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        Color color;
        IconData icon;
        if (index < filledStars) {
          color = activeColor;
          icon = Icons.star;
        } else if (index == filledStars && hasHalf) {
          color = activeColor;
          icon = Icons.star_half;
        } else {
          color = inactiveColor;
          icon = Icons.star_outline;
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: IconButton(
            onPressed: () {
              setState(() => _rating = index + 1.0);
            },
            icon: Icon(icon, color: color, size: 28),
          ),
        );
      }),
    );
  }

  Widget _buildReviewField() {
    return TextField(
      controller: _commentController,
      maxLines: 6,
      decoration: InputDecoration(
        hintText: 'Write your review here',
        hintStyle: const TextStyle(color: Color(0xFFC4C4C4), fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF39B54A)),
        ),
      ),
    );
  }

  Widget _buildProductSelector() {
    if (_products == null || _products!.length <= 1) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select product to review',
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: DropdownButton<CartItem>(
            value: _selectedProduct,
            isExpanded: true,
            underline: const SizedBox(),
            items: _products!.map((product) {
              return DropdownMenuItem<CartItem>(
                value: product,
                child: Text(
                  product.product.name,
                  style: const TextStyle(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedProduct = value);
              }
            },
          ),
        ),
      ],
    );
  }
}
