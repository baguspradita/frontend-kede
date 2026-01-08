import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../services/payment_service.dart';
import '../../services/auth_service.dart';
import '../../services/address_service.dart';
import '../../providers/cart_provider.dart';
import '../../models/user_model.dart';
import '../../models/cart_model.dart';
import '../../models/address_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'cod_order_processing_screen.dart';

enum PaymentMethod { cod, ipaymu }

class _LifecycleObserver extends WidgetsBindingObserver {
  final VoidCallback onResumed;

  _LifecycleObserver({required this.onResumed});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onResumed();
    }
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({Key? key}) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _currentStep = 0;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.ipaymu;
  bool _saveShippingAddress = false;
  bool _savePaymentAddress = false;
  bool _placing = false;
  bool _loadingUser = true;
  bool _loadingAddresses = true;
  bool _useNewAddress = false;
  List<Address> _savedAddresses = [];
  Address? _selectedAddress;
  Timer? _statusTimer;
  int? _pendingPaymentOrderId;
  bool _paidPopupShown = false;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _zipController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _cardHolderController =
      TextEditingController(text: 'Samuel Witwicky');
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _monthYearController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _streetAddressController = TextEditingController();
  final TextEditingController _codAddressController = TextEditingController();

  String _shippingCountry = 'USA';
  String? _paymentCountry;

  final List<String> _countries = const [
    'USA',
    'Canada',
    'United Kingdom',
    'Australia',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(_LifecycleObserver(onResumed: _onAppResumed));
    _loadUserData();
    _loadSavedAddresses();
  }

  void _onAppResumed() {
    final orderId = _pendingPaymentOrderId;
    if (orderId != null) {
      _startPaymentStatusPolling(orderId);
    }
  }

  Future<void> _loadUserData() async {
    final res = await AuthService.getProfile();
    if (res['success'] == true) {
      final User user = res['data'];
      if (!mounted) return;
      setState(() {
        _fullNameController.text = user.name;
        _emailController.text = user.email;
        _loadingUser = false;
      });
    } else {
      if (!mounted) return;
      setState(() => _loadingUser = false);
    }
  }

  Future<void> _loadSavedAddresses() async {
    setState(() => _loadingAddresses = true);
    final res = await AddressService.getAddresses();
    if (res['success'] == true && mounted) {
      final addresses = res['data'] as List<Address>;
      final bool hasAddresses = addresses.isNotEmpty;
      final Address? defaultAddress = hasAddresses
          ? addresses.firstWhere(
              (addr) => addr.isDefault,
              orElse: () => addresses.first,
            )
          : null;
      setState(() {
        _savedAddresses = addresses;
        if (!hasAddresses) {
          // If there are no saved addresses, show the new-address form.
          _useNewAddress = true;
          _selectedAddress = null;
        } else {
          // Only auto-select when user is using saved addresses.
          if (!_useNewAddress) {
            _selectedAddress = defaultAddress;
          }
        }
        _loadingAddresses = false;
      });
    } else {
      if (mounted) {
        setState(() => _loadingAddresses = false);
      }
    }
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    WidgetsBinding.instance.removeObserver(_LifecycleObserver(onResumed: _onAppResumed));
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _zipController.dispose();
    _cityController.dispose();
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _monthYearController.dispose();
    _cvvController.dispose();
    _streetAddressController.dispose();
    _codAddressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cartProvider = context.read<CartProvider>();
    final cart = cartProvider.cart;
    
    if (cart == null || cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty')),
      );
      return;
    }

    // Validate address selection or new address fields
    if (!_useNewAddress && _selectedAddress == null && _savedAddresses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or add an address')),
      );
      return;
    }

    if (_useNewAddress || _selectedAddress == null) {
      if (_fullNameController.text.isEmpty ||
          _streetAddressController.text.isEmpty ||
          _cityController.text.isEmpty ||
          _zipController.text.isEmpty ||
          _phoneController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all shipping details')),
        );
        return;
      }
    }

    setState(() => _placing = true);

    int addressId;

    // 1. Use selected address or create new one
    if (_useNewAddress || _selectedAddress == null) {
      // Create new address
      final addressRes = await AddressService.createAddress(
        label: 'Shipping Address',
        recipientName: _fullNameController.text,
        phone: _phoneController.text,
        fullAddress: _streetAddressController.text,
        city: _cityController.text,
        province: _shippingCountry,
        postalCode: _zipController.text,
        isDefault: _saveShippingAddress,
        isSelected: true,
      );

      if (addressRes['success'] != true) {
        setState(() => _placing = false);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(addressRes['message'] ?? 'Failed to save address')),
        );
        return;
      }

      addressId = addressRes['data']['id'];
    } else {
      // Use selected existing address
      addressId = _selectedAddress!.id;
    }
    
    // 2. Place Order
    final paymentMethod = _selectedPaymentMethod == PaymentMethod.ipaymu ? 'IPAYMU' : 'COD';
    
    final items = cart.items.map((item) => {
      'product_id': item.product.id,
      'quantity': item.quantity,
    }).toList();

    final res = await OrderService.createOrder(
      addressId: addressId, 
      paymentMethod: paymentMethod, 
      items: items,
      notes: null
    );
    
    setState(() => _placing = false);

    if (res['success'] == true) {
      // Clear cart locally (backend should already have created order)
      await cartProvider.clearCart();
      if (!mounted) return;

      final orderData = res['data'];
      final orderId = orderData['id'];

      if (_selectedPaymentMethod == PaymentMethod.cod) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => CodOrderProcessingScreen(
              orderData: orderData,
              cartItems: cart.items,
            ),
          ),
        );
      } else {
        final payRes = await PaymentService.processPayment(
          orderId: orderId,
          paymentMethod: 'IPAYMU',
        );

        if (payRes['success'] == true) {
          final redirectUrl = payRes['data']['redirect_url'];
          if (redirectUrl != null && redirectUrl.toString().isNotEmpty) {
            final uri = Uri.parse(redirectUrl);
            _pendingPaymentOrderId = orderId;
            _paidPopupShown = false;
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Redirecting to iPaymu payment...')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Payment link not available')),
            );
          }
        } else {
          final msg = payRes['message'] ?? 'Failed to start payment';
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        }
      }
    } else {
      final msg = res['message'] ?? 'Failed to place order';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  void _startPaymentStatusPolling(int orderId) {
    _statusTimer?.cancel();
    int attempts = 0;

    _statusTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      attempts++;
      final statusRes = await PaymentService.fetchStatus(orderId: orderId);

      if (!mounted) return;

      if (statusRes['success'] == true) {
        final data = statusRes['data'] as Map<String, dynamic>?;
        final paymentStatus = data?['payment_status']?.toString().toLowerCase();

        if (paymentStatus == 'paid') {
          timer.cancel();
          _pendingPaymentOrderId = null;
          if (!_paidPopupShown) {
            _paidPopupShown = true;
            if (!mounted) return;
            showDialog<void>(
              context: context,
              barrierDismissible: true,
              builder: (_) => AlertDialog(
                title: const Text('Paid successfully'),
                content: const Text('Your payment has been confirmed.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          }
        } else if (paymentStatus == 'failed' || paymentStatus == 'cancelled') {
          timer.cancel();
          _pendingPaymentOrderId = null;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment was not completed.')),
          );
        }
      }

      if (attempts >= 60) {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF9),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepper(),
            const SizedBox(height: 28),
            if (_currentStep == 0)
              _buildShippingStep()
            else
              _buildPaymentStep(),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomAction(context),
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
        'Checkout',
        style: TextStyle(
          color: Color(0xFF1F2937),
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

  Widget _buildStepper() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStepCircle(isActive: true, isCompleted: _currentStep == 1),
            Expanded(
              child: Container(
                height: 2,
                color: _currentStep == 1
                    ? const Color(0xFF39B54A)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            _buildStepCircle(isActive: _currentStep == 1, isCompleted: false),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text(
              'Shipping Address',
              style: const TextStyle(
                color: Color(0xFF39B54A),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Payment Method',
              style: TextStyle(
                color: _currentStep == 1
                    ? const Color(0xFF39B54A)
                    : const Color(0xFF94A3B8),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepCircle({required bool isActive, required bool isCompleted}) {
    final Color borderColor = isActive || isCompleted
        ? const Color(0xFF39B54A)
        : const Color(0xFFC7CED6);
    final Color fillColor = isCompleted
        ? const Color(0xFF39B54A)
        : isActive
            ? Colors.white
            : Colors.white;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: fillColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
      ),
    );
  }

  Widget _buildShippingStep() {
    if (_loadingUser || _loadingAddresses) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF39B54A)),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Saved addresses section
        if (_savedAddresses.isNotEmpty && !_useNewAddress) ...[
          const Text(
            'Select Saved Address',
            style: TextStyle(
              color: Color(0xFF111827),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ..._savedAddresses.map((addr) => _buildAddressCard(addr)),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () {
              setState(() => _useNewAddress = true);
            },
            icon: const Icon(Icons.add),
            label: const Text('Use New Address'),
          ),
          const SizedBox(height: 18),
        ] else ...[
        _buildLabeledField(
          label: 'Full Name',
          controller: _fullNameController,
          hint: 'Enter your full name',
        ),
        const SizedBox(height: 18),
        _buildLabeledField(
          label: 'Email Address',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),
        _buildLabeledField(
          label: 'Phone',
          controller: _phoneController,
          hint: 'Enter your phone number',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 18),
        _buildLabeledField(
          label: 'Street Address',
          controller: _streetAddressController,
          hint: 'Enter your street address',
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _buildLabeledField(
                label: 'Zip Code',
                controller: _zipController,
                hint: 'Enter here',
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildLabeledField(
                label: 'City',
                controller: _cityController,
                hint: 'Enter here',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildDropdownField(
          label: 'Country',
          value: _shippingCountry,
          onChanged: (value) {
            if (value == null) return;
            setState(() => _shippingCountry = value);
          },
        ),
        const SizedBox(height: 12),
        if (_savedAddresses.isNotEmpty && _useNewAddress)
          TextButton.icon(
            onPressed: () {
              setState(() => _useNewAddress = false);
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to Saved Addresses'),
          ),
        const SizedBox(height: 8),
        _buildSaveAddressCheckbox(
          value: _saveShippingAddress,
          onChanged: (value) {
            setState(() => _saveShippingAddress = value ?? false);
          },
        ),
        ],
      ],
    );
  }

  Widget _buildAddressCard(Address addr) {
    final isSelected = _selectedAddress?.id == addr.id;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? const Color(0xFF39B54A) : const Color(0xFFE5E7EB),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() => _selectedAddress = addr);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          addr.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (addr.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF39B54A),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Default',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${addr.recipientName} • ${addr.phone}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      addr.fullAddress,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${addr.city}, ${addr.province} ${addr.postalCode}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Radio<int>(
                value: addr.id,
                groupValue: _selectedAddress?.id,
                onChanged: (val) {
                  setState(() => _selectedAddress = addr);
                },
                activeColor: const Color(0xFF39B54A),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentStep() {
    final bool useIpaymu = _selectedPaymentMethod == PaymentMethod.ipaymu;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildPaymentChip(PaymentMethod.cod, 'COD')),
            const SizedBox(width: 12),
            Expanded(child: _buildPaymentChip(PaymentMethod.ipaymu, 'iPaymu')),
          ],
        ),
        const SizedBox(height: 24),
        if (useIpaymu) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF6BBE3D).withOpacity(0.2)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bayar dengan iPaymu (VA/E-wallet)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Setelah konfirmasi, kamu akan diarahkan ke halaman pembayaran iPaymu sandbox untuk menyelesaikan transaksi.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ] else ...[
          const Text(
            'Payment will be made upon delivery.',
             style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _buildPaymentChip(PaymentMethod method, String label) {
    final bool selected = _selectedPaymentMethod == method;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedPaymentMethod = method);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF39B54A) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF39B54A),
            width: selected ? 0 : 1.6,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF39B54A),
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  Widget _buildCreditCardPreview({required bool isPrimary}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: isPrimary
                  ? const [Color(0xFF5D2EFF), Color(0xFF3A0CA3)]
                  : const [Color(0xFF0391BF), Color(0xFF0277BD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Credit Card',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Rp 45.662',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '**** **** **** 1234',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 15,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (isPrimary)
          Positioned(
            right: 16,
            bottom: -12,
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.check, color: Color(0xFF39B54A), size: 22),
            ),
          ),
      ],
    );
  }

  Widget _buildLabeledField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF111827),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: _inputDecoration(hint: hint),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    ValueChanged<String?>? onChanged,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF111827),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: _countries
              .map(
                (country) => DropdownMenuItem<String>(
                  value: country,
                  child: Text(country),
                ),
              )
              .toList(),
          onChanged: onChanged,
          decoration: _inputDecoration(hint: hint ?? 'Select country'),
          icon: const Icon(Icons.expand_more, color: Color(0xFF39B54A)),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFC4C4C4), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
    );
  }

  Widget _buildSaveAddressCheckbox({
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            side: const BorderSide(color: Color(0xFF39B54A), width: 1.4),
            activeColor: const Color(0xFF39B54A),
            checkColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Save shipping address',
            style: TextStyle(
              color: Color(0xFF1F2937),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _placing
              ? null
              : () async {
                  if (_currentStep == 0) {
                    setState(() => _currentStep = 1);
                  } else {
                    await _placeOrder();
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF39B54A),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          child: _placing ? const CircularProgressIndicator(color: Colors.white) : const Text('NEXT'),
        ),
      ),
    );
  }
}
