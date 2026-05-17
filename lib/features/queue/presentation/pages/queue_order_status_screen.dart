import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../shared/widgets/custom_bottom_navbar.dart';
import '../../../../shared/widgets/custom_header.dart';

class QueueOrderStatusScreen extends ConsumerStatefulWidget {
  const QueueOrderStatusScreen({super.key});

  @override
  ConsumerState<QueueOrderStatusScreen> createState() => _QueueOrderStatusScreenState();
}

class _QueueOrderStatusScreenState extends ConsumerState<QueueOrderStatusScreen> {
  String userName = 'Guest';
  Map<String, dynamic>? _latestOrder;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _loadUserNameAndOrder();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchLatestOrder();
    });
  }

  Future<void> _loadUserNameAndOrder() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        userName = prefs.getString('userName') ?? 'Guest';
      });
    }
    await _fetchLatestOrder();
  }

  Future<void> _fetchLatestOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId') ?? '';
      final response = await http.get(Uri.parse('http://10.0.2.2:3000/api/orders?userId=$userId'));
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true && json['data'] != null) {
          final List<dynamic> ordersList = json['data'];
          if (ordersList.isNotEmpty && mounted) {
            setState(() {
              _latestOrder = ordersList.first;
            });
          }
        }
      }
    } catch (e) {
      print('Error fetching latest order: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    String orderTitle = 'Beverage Order';
    String orderCode = 'Order #CQ-Loading';
    String estWait = 'Pending';
    String itemImage = 'assets/images/Ceremonial Matcha.png';

    final orderStatus = _latestOrder?['status'] ?? 'pending';

    if (_latestOrder != null) {
      orderCode = 'Order #CQ-${_latestOrder!['id']}';
      
      final List<dynamic> items = _latestOrder!['items'] ?? [];
      if (items.isNotEmpty) {
        final firstItem = items.first;
        final firstName = firstItem['menu']?['name'] ?? 'Beverage';
        if (items.length > 1) {
          orderTitle = '$firstName & ${items.length - 1} more';
        } else {
          orderTitle = firstName;
        }

        if (firstName.toLowerCase().contains('matcha')) {
          itemImage = 'assets/images/Ceremonial Matcha.png';
        } else if (firstName.toLowerCase().contains('palm')) {
          itemImage = 'assets/images/Palm Sugar Latte.png';
        } else if (firstName.toLowerCase().contains('pistachio')) {
          itemImage = 'assets/images/Pistachio Croissant.png';
        }
      }

      if (orderStatus == 'pending') {
        estWait = 'Received';
      } else if (orderStatus == 'preparing') {
        estWait = 'Preparing (5-8 mins)';
      } else if (orderStatus == 'ready') {
        estWait = 'Ready Now!';
      } else if (orderStatus == 'served') {
        estWait = 'Served';
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xff1A3628)),
                    onPressed: () => context.go('/app'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomHeader(userName: userName),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Status',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1A3628),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Order Summary Header
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            image: DecorationImage(
                              image: AssetImage(itemImage),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                orderTitle,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xff1A3628),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                orderCode,
                                style: const TextStyle(fontSize: 13, color: Colors.black54),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xffEFEBE7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.schedule, size: 14, color: Colors.black87),
                                    const SizedBox(width: 6),
                                    Text(
                                      estWait,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Vertical Timeline
                    _buildTimelineStep(
                      icon: Icons.check,
                      title: 'Order Received',
                      subtitle: _latestOrder != null ? 'Kitchen has received your order' : 'Processing...',
                      isActive: true,
                      isLast: false,
                    ),
                    _buildTimelineStep(
                      icon: Icons.restaurant,
                      title: 'Preparing',
                      subtitle: orderStatus == 'pending' 
                        ? 'Waiting in queue...' 
                        : (orderStatus == 'preparing' 
                          ? 'Our baristas are crafting your drink with care.' 
                          : 'Order preparation complete!'),
                      isActive: orderStatus == 'preparing' || orderStatus == 'ready' || orderStatus == 'served',
                      isLast: false,
                    ),
                    _buildTimelineStep(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Ready for Pickup',
                      subtitle: (orderStatus == 'ready' || orderStatus == 'served')
                        ? 'Your order is ready at the counter!' 
                        : 'Coming soon',
                      isActive: orderStatus == 'ready' || orderStatus == 'served',
                      isLast: true,
                    ),
                    const SizedBox(height: 32),

                    // Updates Card (Replaced QR Code)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xffF2EFEB),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xffD5E8D4),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.notifications_active_outlined, color: Color(0xff183A2B), size: 28),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Updates & Tracking',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xff1A3628),
                              fontFamily: 'serif',
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Hang tight! We\'ll notify you the moment your order is ready. You can monitor your live table availability while waiting.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff1A3628),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () {
                                context.push('/tablelocation');
                              },
                              icon: const Icon(Icons.map_outlined, size: 20),
                              label: const Text(
                                'View Live Table Map',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Support text
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.help_outline, size: 16, color: Colors.black54),
                          const SizedBox(width: 6),
                          Text(
                            'Need help with your order?',
                            style: TextStyle(fontSize: 14, color: Colors.black87.withOpacity(0.7)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: 1, // Queue is index 1
        onTap: (index) {
          if (index == 0) context.go('/app'); // Home
          if (index == 1) context.go('/queue'); // Queue
          if (index == 2) context.go('/bookings'); // Bookings
          if (index == 3) context.go('/profile'); // Profile
        },
      ),
    );
  }

  Widget _buildTimelineStep({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isActive ? const Color(0xff1A3628) : const Color(0xffEFEBE7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: isActive ? Colors.white : Colors.black38,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isActive ? const Color(0xff1A3628).withOpacity(0.3) : const Color(0xffEFEBE7),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20.0, top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isActive ? const Color(0xff1A3628) : Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: isActive ? Colors.black87 : Colors.black38,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
