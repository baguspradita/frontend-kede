import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import '../../models/cart_model.dart';
import '../reviews/write_review_screen.dart';

class CodOrderProcessingScreen extends StatefulWidget {
  final Map<String, dynamic> orderData;
  final List<CartItem>? cartItems;
  
  const CodOrderProcessingScreen({
    Key? key,
    required this.orderData,
    this.cartItems,
  }) : super(key: key);

  @override
  State<CodOrderProcessingScreen> createState() => _CodOrderProcessingScreenState();
}

class _CodOrderProcessingScreenState extends State<CodOrderProcessingScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  bool _isCompleted = false;
  
  late AnimationController _iconController;
  late AnimationController _checkController;
  late AnimationController _mapController;
  late AnimationController _courierController;
  
  final List<OrderStep> _steps = [
    OrderStep(
      title: 'Pesanan Sedang Dibuat',
      subtitle: 'Sistem sedang memproses pesanan Anda',
      icon: Icons.shopping_bag_outlined,
      duration: 3,
    ),
    OrderStep(
      title: 'Kurir Sudah Ditugaskan',
      subtitle: 'Kurir telah ditugaskan untuk mengantar pesanan Anda',
      icon: Icons.person_outline,
      duration: 2,
    ),
    OrderStep(
      title: 'Kurir Menuju Alamat Anda',
      subtitle: 'Kurir sedang dalam perjalanan ke lokasi Anda',
      icon: Icons.two_wheeler_outlined,
      duration: 5,
    ),
    OrderStep(
      title: 'Kurir Sampai',
      subtitle: 'Kurir telah tiba di lokasi Anda',
      icon: Icons.location_on_outlined,
      duration: 2,
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    
    _mapController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    
    _courierController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    
    _startProcessing();
  }

  @override
  void dispose() {
    _iconController.dispose();
    _checkController.dispose();
    _mapController.dispose();
    _courierController.dispose();
    super.dispose();
  }

  Future<void> _startProcessing() async {
    for (int i = 0; i < _steps.length; i++) {
      setState(() => _currentStep = i);
      
      // Start map animation when courier is on the way (step 2)
      if (i == 2) {
        _mapController.forward(from: 0);
        _courierController.repeat();
      }
      
      await Future.delayed(Duration(seconds: _steps[i].duration));
    }
    
    setState(() => _isCompleted = true);
    _iconController.stop();
    _mapController.stop();
    _courierController.stop();
    _checkController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF6BBE3D),
                const Color(0xFF39B54A),
                const Color(0xFF27AE60),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        _buildHeader(),
                        const SizedBox(height: 48),
                        _buildTimeline(),
                        if (_currentStep == 2 && !_isCompleted) ...[
                          const SizedBox(height: 32),
                          _buildMapAnimation(),
                        ],
                        if (_isCompleted) ...[
                          const SizedBox(height: 48),
                          _buildSuccessCard(),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_isCompleted) _buildBottomButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: _isCompleted ? 120 : 100,
          height: _isCompleted ? 120 : 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isCompleted 
                ? [const Color(0xFF27AE60), const Color(0xFF2ECC71)]
                : [const Color(0xFF6BBE3D), const Color(0xFF39B54A)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (_isCompleted 
                  ? const Color(0xFF27AE60) 
                  : const Color(0xFF6BBE3D)).withOpacity(0.4),
                blurRadius: 30,
                offset: const Offset(0, 10),
                spreadRadius: 5,
              ),
            ],
          ),
          child: _isCompleted
              ? ScaleTransition(
                  scale: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _checkController,
                      curve: Curves.elasticOut,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                )
              : AnimatedBuilder(
                  animation: _iconController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_iconController.value * 0.2),
                      child: Icon(
                        _steps[_currentStep].icon,
                        color: Colors.white,
                        size: 50,
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 28),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            _isCompleted ? 'Pesanan Berhasil! 🎉' : 'Memproses Pesanan COD',
            key: ValueKey(_isCompleted),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  offset: Offset(0, 2),
                  blurRadius: 4,
                )
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isCompleted
              ? 'Pesanan Anda telah berhasil dibuat'
              : 'Mohon tunggu sebentar...',
          style: const TextStyle(
            fontSize: 15,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTimeline() {
    return Column(
      children: List.generate(
        _steps.length,
        (index) => _buildTimelineItem(index),
      ),
    );
  }

  Widget _buildTimelineItem(int index) {
    final bool isActive = index <= _currentStep || _isCompleted;
    final bool isCurrent = index == _currentStep && !_isCompleted;
    final step = _steps[index];
    
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: isActive 
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF6BBE3D),
                          const Color(0xFF39B54A),
                        ],
                      )
                    : null,
                  color: isActive ? null : Colors.white30,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCurrent
                        ? Colors.white
                        : (isActive ? const Color(0xFF6BBE3D) : Colors.white30),
                    width: isCurrent ? 3 : 2,
                  ),
                  boxShadow: isActive ? [
                    BoxShadow(
                      color: const Color(0xFF6BBE3D).withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ] : null,
                ),
                child: isActive
                    ? Icon(
                        _isCompleted || index < _currentStep
                            ? Icons.check_rounded
                            : step.icon,
                        color: Colors.white,
                        size: 28,
                      )
                    : Icon(
                        step.icon,
                        color: Colors.white60,
                        size: 28,
                      ),
              ),
              if (index < _steps.length - 1)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isActive 
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFF6BBE3D),
                              const Color(0xFF39B54A).withOpacity(0.5),
                            ],
                          )
                        : null,
                      color: isActive ? null : Colors.white30,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: index < _steps.length - 1 ? 40 : 0,
                top: 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                      color: isActive ? Colors.white : Colors.white60,
                      shadows: isActive ? const [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        )
                      ] : null,
                    ),
                    child: Text(step.title),
                  ),
                  const SizedBox(height: 6),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: 14,
                      color: isActive ? Colors.white70 : Colors.white.withOpacity(0.5),
                    ),
                    child: Text(step.subtitle),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: 220,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF6BBE3D),
                  Color(0xFF39B54A),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pesanan Telah Selesai ✨',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Order #${widget.orderData['id'] ?? 'N/A'}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFFFB84D).withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB84D),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.attach_money_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Siapkan uang tunai untuk pembayaran COD saat kurir tiba',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF8B4513),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapAnimation() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Fake map background with grid
            CustomPaint(
              size: const Size(double.infinity, 300),
              painter: MapGridPainter(),
            ),
            // Animated route line
            AnimatedBuilder(
              animation: _mapController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(double.infinity, 300),
                  painter: RoutePainter(progress: _mapController.value),
                );
              },
            ),
            // Start marker (Store)
            Positioned(
              left: 40,
              top: 50,
              child: _buildMarker(
                icon: Icons.store_rounded,
                label: 'Toko',
                color: const Color(0xFF6BBE3D),
              ),
            ),
            // End marker (User location)
            Positioned(
              right: 40,
              bottom: 50,
              child: _buildMarker(
                icon: Icons.home_rounded,
                label: 'Alamat Anda',
                color: const Color(0xFF39B54A),
              ),
            ),
            // Animated courier
            AnimatedBuilder(
              animation: _mapController,
              builder: (context, child) {
                final progress = _mapController.value;
                final left = 40 + (MediaQuery.of(context).size.width - 140) * progress;
                final top = 50 + (200) * progress;
                
                return Positioned(
                  left: left,
                  top: top,
                  child: AnimatedBuilder(
                    animation: _courierController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: math.sin(_courierController.value * 2 * math.pi) * 0.1,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF27AE60),
                                Color(0xFF2ECC71),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF27AE60).withOpacity(0.5),
                                blurRadius: 20,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.two_wheeler_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            // Label overlay
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF6BBE3D).withOpacity(0.9),
                        const Color(0xFF39B54A).withOpacity(0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.near_me_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Kurir dalam perjalanan',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarker({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.05),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF6BBE3D),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFF6BBE3D), width: 2),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Home',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const WriteReviewScreen(),
                          settings: RouteSettings(
                            arguments: {
                              'orderId': widget.orderData['id'],
                              'products': widget.cartItems,
                            },
                          ),
                        ),
                      );
                    } else {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shadowColor: const Color(0xFF6BBE3D).withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF6BBE3D),
                          Color(0xFF39B54A),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.rate_review_rounded, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Tulis Review',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for map grid background
class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE8EAF6)
      ..strokeWidth = 1;

    // Draw vertical lines
    for (int i = 0; i < 10; i++) {
      final x = (size.width / 10) * i;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    // Draw horizontal lines
    for (int i = 0; i < 8; i++) {
      final y = (size.height / 8) * i;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for route line
class RoutePainter extends CustomPainter {
  final double progress;

  RoutePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF6BBE3D),
          Color(0xFF39B54A),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(60, 70);
    
    // Curved path
    final controlPoint1 = Offset(size.width * 0.3, 120);
    final controlPoint2 = Offset(size.width * 0.7, 180);
    final endPoint = Offset(size.width - 60, size.height - 70);
    
    path.cubicTo(
      controlPoint1.dx,
      controlPoint1.dy,
      controlPoint2.dx,
      controlPoint2.dy,
      endPoint.dx,
      endPoint.dy,
    );

    // Draw only the progress part of the path
    final metric = path.computeMetrics().first;
    final extractPath = metric.extractPath(0, metric.length * progress);
    
    canvas.drawPath(extractPath, paint);

    // Draw dotted line for remaining path
    if (progress < 1.0) {
      final remainingPath = metric.extractPath(
        metric.length * progress,
        metric.length,
      );
      
      final dottedPaint = Paint()
        ..color = const Color(0xFFB0B7C3)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      // Draw dashed line
      final dashWidth = 10.0;
      final dashSpace = 8.0;
      double distance = 0.0;

      for (ui.PathMetric pathMetric in remainingPath.computeMetrics()) {
        while (distance < pathMetric.length) {
          final extractLength = distance + dashWidth;
          final nextDistance = extractLength + dashSpace;
          
          if (extractLength < pathMetric.length) {
            final extractedPath = pathMetric.extractPath(distance, extractLength);
            canvas.drawPath(extractedPath, dottedPaint);
          }
          
          distance = nextDistance;
        }
      }
    }
  }

  @override
  bool shouldRepaint(RoutePainter oldDelegate) => oldDelegate.progress != progress;
}

class OrderStep {
  final String title;
  final String subtitle;
  final IconData icon;
  final int duration;

  OrderStep({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.duration,
  });
}
