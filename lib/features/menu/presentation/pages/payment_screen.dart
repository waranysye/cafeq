import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_bottom_navbar.dart';
import '../../../../shared/widgets/custom_header.dart';
import '../../../queue/providers/queue_provider.dart';
import '../../providers/menu_provider.dart';
import '../../../table/providers/table_provider.dart';
import 'menu_detail_screen.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String userName = 'Guest';
  String userEmail = 'customer@cafeq.com';
  bool _hasVoucher = false;
  int _selectedPaymentMethod = 0; // 0 for Credit Card, 1 for E-Wallet
  bool _isProcessing = false;

  final TextEditingController _voucherController = TextEditingController();
  String? _appliedVoucherCode;
  double _voucherDiscountAmount = 0.0;
  bool _isApplyingVoucher = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _voucherController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        userName = prefs.getString('userName') ?? 'Guest';
        userEmail = prefs.getString('userEmail') ?? 'customer@cafeq.com';
        _hasVoucher = prefs.getBool('claimedVoucher') ?? false;
      });
    }
  }

  Future<void> _applyVoucher() async {
    final code = _voucherController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() {
      _isApplyingVoucher = true;
    });

    try {
      final res = await http.post(
        Uri.parse('http://10.0.2.2:3000/api/vouchers/claim'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': userEmail,
          'code': code
        }),
      );

      final json = jsonDecode(res.body);
      if (res.statusCode == 200 && json['success'] == true) {
        setState(() {
          _appliedVoucherCode = json['data']['code'];
          _voucherDiscountAmount = (json['data']['discount'] as num).toDouble();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Voucher $code applied successfully! Discount: Rp ${_voucherDiscountAmount.toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}'),
              backgroundColor: const Color(0xff1A3628),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(json['message'] ?? 'Failed to apply voucher'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isApplyingVoucher = false;
      });
    }
  }

  Future<void> _processPayment(int tableId, int tableNumber, double grandTotal) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      // 1. Update the table status to 'occupied' in the database via backend
      final url = Uri.parse('http://10.0.2.2:3000/api/tables/$tableId/status');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': 'occupied'}),
      );

      if (response.statusCode == 200) {
        // Save order to Express backend / Prisma database
        try {
          final prefs = await SharedPreferences.getInstance();
          final userId = prefs.getString('userId');
          final activeBranch = ref.read(queueProvider).branch;

          final items = ref.read(cartItemsProvider).map((item) => {
            'name': item['name'],
            'qty': item['qty'],
            'price': item['totalPrice'] / item['qty'],
          }).toList();

          await http.post(
            Uri.parse('http://10.0.2.2:3000/api/orders'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'totalAmount': grandTotal,
              'paymentType': 'QRIS',
              'items': items,
              'userId': userId,
              'branch': activeBranch,
              'tableId': tableId,
              'voucherCode': _appliedVoucherCode,
            }),
          );
        } catch (e) {
          print('Failed to save order to database: $e');
        }

        // 2. Trigger a refresh of the tables in tableProvider
        ref.read(tableProvider.notifier).fetchTables();

        // 3. Clear voucher state if used
        if (_hasVoucher) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('claimedVoucher', false);
        }

        // Show a beautiful premium success dialog
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: Color(0xff1A3628),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Payment Success!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff1A3628),
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Meja $tableNumber is now yours. Your fresh coffee brew is being prepared!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff1A3628),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            // Clear cart
                            ref.read(cartItemCountProvider.notifier).state = 0;
                            ref.read(cartTotalPriceProvider.notifier).state = 0.0;
                            ref.read(cartItemsProvider.notifier).state = [];
                            
                            // Pop dialog
                            Navigator.of(context).pop();
                            // Go back to the queue order status screen
                            context.pushReplacement('/queue-order-status');
                          },
                          child: const Text(
                            'Track My Order',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      } else {
        throw Exception('Failed to update table status');
      }
    } catch (e) {
      print('Payment processing error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment failed. Please try again.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final queueState = ref.watch(queueProvider);
    final tables = ref.watch(tableProvider);

    // Parse user's assigned table number
    final userTableStr = queueState.model?.tableNumber ?? '';
    final userTableNumber = int.tryParse(userTableStr.replaceAll(RegExp(r'[^0-9]'), '')) ?? 12;

    // Find the corresponding DB table ID
    final assignedTable = tables.isNotEmpty 
        ? tables.firstWhere((t) => t.number == userTableNumber, orElse: () => tables[0])
        : null;

    // UI Table number (e.g. for table 12 in outdoor area, which is index + 1 = 4)
    int uiTableNumber = userTableNumber;
    int tableId = 0;
    if (assignedTable != null) {
      tableId = assignedTable.id;
      // Get the correct UI table number starting from 1 for the specific area
      final areaTables = tables.where((t) => t.area.toLowerCase() == assignedTable.area.toLowerCase()).toList();
      final tableIndex = areaTables.indexWhere((t) => t.number == userTableNumber);
      if (tableIndex != -1) {
        uiTableNumber = tableIndex + 1;
      }
    }

    final double _subtotal = ref.watch(cartTotalPriceProvider);
    final double discount = _voucherDiscountAmount;
    final double grandTotal = (_subtotal - discount).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headbar & Back Button Row
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xff1A3628)),
                    onPressed: () {
                      context.pop();
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomHeader(userName: userName),
                  ),
                ],
              ),
            ),

            // Screen Title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'Checkout Order',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff1A3628),
                  fontFamily: 'serif',
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xffF8F6F2),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xffF2EFEB), width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ORDER ITEMS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const Divider(height: 24, color: Color(0xffEFEBE7), thickness: 1.5),
                          
                          // Dynamic cart items
                          if (ref.watch(cartItemsProvider).isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(child: Text('Your cart is empty', style: TextStyle(color: Colors.black54))),
                            )
                          else
                            ...ref.watch(cartItemsProvider).asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _buildOrderItem(
                                  item['name'], 
                                  '${item['qty']}x', 
                                  item['displayPrice'],
                                  index,
                                ),
                              );
                            }).toList(),
                          
                          const Divider(height: 32, color: Color(0xffEFEBE7), thickness: 1.5),
                          
                          // Pricing Rows
                          _buildPriceRow('Subtotal', 'Rp ${ref.watch(cartTotalPriceProvider).toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}'),
                          const SizedBox(height: 8),
                          if (_voucherDiscountAmount > 0) ...[
                            _buildPriceRow('Voucher Discount (${_appliedVoucherCode})', '-Rp ${_voucherDiscountAmount.toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}', isDiscount: true),
                            const SizedBox(height: 8),
                          ],
                          _buildPriceRow('Tax (11%)', 'Rp 0', isGray: true),
                          
                          const Divider(height: 32, color: Color(0xffEFEBE7), thickness: 1.5),
                          
                          // Grand Total
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Grand Total',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xff1A3628),
                                ),
                              ),
                              Text(
                                'Rp ${grandTotal.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xff1A3628),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // LIVE VOUCHER SECTION (NEW)
                    const Text(
                      'Have a Voucher Code?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1A3628),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _voucherController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'ENTER VOUCHER CODE',
                              hintStyle: const TextStyle(color: Colors.black38, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                              filled: true,
                              fillColor: const Color(0xffF8F6F2),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xffF2EFEB), width: 1.5),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xffF2EFEB), width: 1.5),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xff1A3628), width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xffA87B6D),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _isApplyingVoucher ? null : _applyVoucher,
                            child: _isApplyingVoucher
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Table info banner
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xffEAF2EC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.table_restaurant, color: Colors.green, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Assigned to Meja $uiTableNumber (${assignedTable != null ? assignedTable.area : 'Outdoor'})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xff183A2B),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Payment Method Section
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1A3628),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Method 1: Credit Card
                    _buildPaymentMethodOption(
                      0,
                      'Credit / Debit Card',
                      'Pay with Mastercard, Visa or JCB',
                      Icons.credit_card,
                    ),
                    const SizedBox(height: 12),

                    // Method 2: E-Wallet
                    _buildPaymentMethodOption(
                      1,
                      'E-Wallet / QRIS',
                      'Pay with GoPay, OVO, Dana or LinkAja',
                      Icons.qr_code_scanner,
                    ),
                  ],
                ),
              ),
            ),

            // Pay Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1A3628),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isProcessing
                      ? null
                      : () => _processPayment(tableId, uiTableNumber, grandTotal),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          'Pay Rp ${grandTotal.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: ref.watch(bottomNavProvider),
        onTap: (index) {
          ref.read(bottomNavProvider.notifier).state = index;
          context.go('/app');
        },
      ),
    );
  }

  Widget _buildOrderItem(String name, String qty, String price, int index) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xff1A3628),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                qty,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        ),
        Text(
          price,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Colors.black87),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () {
            final items = ref.read(cartItemsProvider);
            final item = items[index];
            
            // Update totals
            ref.read(cartItemCountProvider.notifier).state -= (item['qty'] as int);
            ref.read(cartTotalPriceProvider.notifier).state -= (item['totalPrice'] as double);
            
            // Remove item
            final newItems = List<Map<String, dynamic>>.from(items)..removeAt(index);
            ref.read(cartItemsProvider.notifier).state = newItems;
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xffFDEAEA),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isDiscount = false, bool isGray = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isDiscount ? FontWeight.bold : FontWeight.w500,
            color: isDiscount 
                ? const Color(0xffA87B6D) 
                : isGray 
                    ? Colors.black38 
                    : Colors.black54,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isDiscount ? FontWeight.bold : FontWeight.w600,
            color: isDiscount 
                ? const Color(0xffA87B6D) 
                : isGray 
                    ? Colors.black38 
                    : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodOption(int index, String title, String subtitle, IconData icon) {
    final isSelected = _selectedPaymentMethod == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xffF8F6F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xff1A3628) : const Color(0xffF2EFEB),
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xff1A3628).withOpacity(0.1) : const Color(0xffEFEBE7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? const Color(0xff1A3628) : Colors.black54,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xff1A3628),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xff1A3628) : Colors.black38,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
