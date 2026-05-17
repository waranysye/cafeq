import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/widgets/custom_bottom_navbar.dart';
import '../../../../shared/widgets/custom_header.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../menu/presentation/pages/menu_detail_screen.dart';

class BookingSuccessScreen extends ConsumerStatefulWidget {
  const BookingSuccessScreen({super.key});

  @override
  ConsumerState<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends ConsumerState<BookingSuccessScreen> {
  String userName = 'Guest';
  String bookingDate = '';
  String bookingTime = '';
  int bookingGuests = 2;
  String bookingArea = '';
  String bookingSpecialRequest = '';
  bool bookingIsPreOrder = false;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        userName = prefs.getString('userName') ?? 'Guest';
        bookingDate = prefs.getString('booking_date') ?? '';
        bookingTime = prefs.getString('booking_time') ?? '';
        bookingGuests = prefs.getInt('booking_guests') ?? 2;
        bookingArea = prefs.getString('booking_area') ?? '';
        bookingSpecialRequest = prefs.getString('booking_special_request') ?? '';
        bookingIsPreOrder = prefs.getBool('booking_is_preorder') ?? false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  children: [
                    // Success Icon
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Color(0xff1A3628),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 36),
                    ),
                    const SizedBox(height: 16),
                    
                    const Text(
                      'Reservation Confirmed',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1A3628),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your table is ready for you. We look forward to serving you!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Booking Details Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xffFAF8F5),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xffEFEBE7), width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cafe Q, Central Square',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xff1A3628),
                                      fontFamily: 'serif',
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '#CQ-P882',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xffA87B6D),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xff1A3628),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Confirmed',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Divider(color: Color(0xffEFEBE7), thickness: 1.5),
                          ),
                          
                          Row(
                            children: [
                              Expanded(
                                child: _buildDetailItem(Icons.calendar_today_outlined, 'DATE', bookingDate.isNotEmpty ? bookingDate : 'Today'),
                              ),
                              Expanded(
                                child: _buildDetailItem(Icons.access_time, 'TIME', bookingTime.isNotEmpty ? bookingTime : '10:30 AM'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDetailItem(Icons.people_outline, 'GUESTS', '$bookingGuests People'),
                              ),
                              Expanded(
                                child: _buildDetailItem(Icons.table_restaurant_outlined, 'TABLE', bookingArea.isNotEmpty ? '$bookingArea Area' : 'Indoor Area'),
                              ),
                            ],
                          ),
                          if (bookingSpecialRequest.trim().isNotEmpty) ...[
                            const SizedBox(height: 20),
                            const Text(
                              'SPECIAL REQUEST',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black38, letterSpacing: 1.2),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '"$bookingSpecialRequest"',
                              style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.black87),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Pre-ordered Items
                    if (bookingIsPreOrder && ref.watch(cartItemsProvider).isNotEmpty) ...[
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'YOUR PRE-ORDERED ITEMS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xffEFEBE7), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            ...ref.watch(cartItemsProvider).asMap().entries.map((entry) {
                              final item = entry.value;
                              final index = entry.key;

                              String resolvedImage = '${item['name']}.png';
                              final map = {
                                'English Breakfast': 'English Breakfast.jpg',
                                'Jasmine Green Tea': 'Jasmine Green Tea.jpg',
                                'Lychee Black Tea': 'Lychee Black Tea.jpg',
                                'Hibiscus Berry Tea': 'Hibiscus Berry Tea.jpg',
                                'Japanese Iced Coffee': 'Japanese Iced Coffee.jpg',
                                'Cappuccino': 'cappucino.jpg',
                                'Mocha': 'mocha.jpg',
                              };
                              if (map.containsKey(item['name'])) resolvedImage = map[item['name']]!;

                              return Column(
                                children: [
                                  _buildOrderedItem(resolvedImage, item['name'], '${item['qty']}x', item['displayPrice']),
                                  if (index < ref.watch(cartItemsProvider).length - 1)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 16),
                                      child: Divider(color: Color(0xffEFEBE7), thickness: 1),
                                    ),
                                ],
                              );
                            }).toList(),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(color: Color(0xffEFEBE7), thickness: 1),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Paid',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                                Text(
                                  'Rp ${ref.watch(cartTotalPriceProvider).toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],

                    // Replaced QR Card with Useful Info
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xffEFEBE7),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline, color: Color(0xff1A3628)),
                              SizedBox(width: 8),
                              Text(
                                'Important Policies',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xff1A3628),
                                  fontFamily: 'serif',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildPolicyRow(Icons.timer_outlined, 'Grace Period', 'We will hold your table for up to 15 minutes past your reservation time.'),
                          const SizedBox(height: 12),
                          _buildPolicyRow(Icons.cancel_outlined, 'Cancellation', 'Free cancellation up to 1 hour before your booking.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 2 Useful Buttons
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff1A3628),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.edit_calendar, size: 20),
                        onPressed: () {},
                        label: const Text(
                          'Modify Booking',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xff1A3628),
                          side: const BorderSide(color: Color(0xff1A3628), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.home_outlined, size: 20),
                        onPressed: () {
                          context.go('/app');
                        },
                        label: const Text(
                          'Back to Home',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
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
        currentIndex: 2, // Bookings is index 2
        onTap: (index) {
          if (index == 0) context.go('/app'); // Home
          if (index == 1) context.go('/queue'); // Queue
          if (index == 2) context.go('/bookings'); // Bookings
          if (index == 3) context.go('/profile'); // Profile
        },
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.black38),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black38, letterSpacing: 1.2),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderedItem(String imagePath, String title, String subtitle, String price) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xffF2EFEB),
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: AssetImage('assets/images/$imagePath'), // Use network or placeholder if not found
              fit: BoxFit.cover,
            ),
          ),
          child: imagePath.isEmpty ? const Icon(Icons.coffee, color: Colors.black26) : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
        Text(
          price,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildPolicyRow(IconData icon, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: const Color(0xff1A3628)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
