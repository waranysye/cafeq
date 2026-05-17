import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../shared/widgets/custom_bottom_navbar.dart';
import '../../../../shared/widgets/custom_header.dart';

class QueueHistoryScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const QueueHistoryScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<QueueHistoryScreen> createState() => _QueueHistoryScreenState();
}

class _QueueHistoryScreenState extends ConsumerState<QueueHistoryScreen> {
  int _activeTab = 0; // 0 for Queue History, 1 for Reservation History
  String _userId = '1';
  bool _isLoading = true;
  List<Map<String, dynamic>> _queues = [];
  List<Map<String, dynamic>> _reservations = [];

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _userId = prefs.getString('userId') ?? '1';

      // 1. Fetch queues with rich nested orders
      final qResponse = await http.get(Uri.parse('http://10.0.2.2:3000/api/queue/all?userId=$_userId'));
      final List<Map<String, dynamic>> tempQueues = [];
      
      if (qResponse.statusCode == 200) {
        final qJson = jsonDecode(qResponse.body);
        if (qJson['success'] == true && qJson['data'] != null) {
          for (var q in qJson['data']) {
            tempQueues.add({
              'type': 'Queue',
              'status': q['status'] == 'waiting' ? 'Waiting' : q['status'] == 'ready' ? 'Completed' : 'Completed',
              'title': 'Table Queue Ticket A-${q['number'].toString().padLeft(3, '0')}',
              'subtitle': 'Walk-in Queue Slot',
              'date': q['createdAt'] != null ? DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.parse(q['createdAt']).toLocal()) : 'Today',
              'info': '2 People',
              'isCancelled': q['status'] == 'cancelled',
              'orders': q['orders'] ?? [],
              'raw': q,
            });
          }
        }
      }

      // 2. Fetch reservations with rich nested orders
      final rResponse = await http.get(Uri.parse('http://10.0.2.2:3000/api/reservations?userId=$_userId'));
      final List<Map<String, dynamic>> tempReservations = [];

      if (rResponse.statusCode == 200) {
        final rJson = jsonDecode(rResponse.body);
        if (rJson['success'] == true && rJson['data'] != null) {
          for (var r in rJson['data']) {
            tempReservations.add({
              'type': 'Reservation',
              'status': r['status'] == 'upcoming' ? 'Upcoming' : r['status'] == 'arrived' ? 'Completed' : 'Completed',
              'title': 'Table Reservation #${r['cafeTable']?['number'] ?? 'Auto'}',
              'subtitle': r['cafeTable']?['area'] ?? 'Indoor Area',
              'date': r['date'] != null ? DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.parse(r['date']).toLocal()) : 'Today',
              'info': '${r['people']} People',
              'isCancelled': r['status'] == 'no_show',
              'orders': r['orders'] ?? [],
              'raw': r,
            });
          }
        }
      }

      // Sort lists by date
      tempQueues.sort((a, b) => b['date'].compareTo(a['date']));
      tempReservations.sort((a, b) => b['date'].compareTo(a['date']));

      setState(() {
        _queues = tempQueues;
        _reservations = tempReservations;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Failed to load history lists: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showDetailBottomSheet(BuildContext context, Map<String, dynamic> item) {
    final isQueue = item['type'] == 'Queue';
    final title = item['title'];
    final status = item['status'];
    final date = item['date'];
    final info = item['info'];
    final subtitle = item['subtitle'];
    
    final orders = item['orders'] as List<dynamic>? ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xffFDFBF7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pull handle
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isQueue ? 'QUEUE VISIT DETAILS' : 'RESERVATION DETAILS',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xffA87B6D),
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xff1A3628),
                            fontFamily: 'serif',
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              
              const Divider(height: 24, thickness: 1.5, color: Color(0xffF2EFEB)),

              // Details grid
              Row(
                children: [
                  Expanded(
                    child: _buildDetailGridItem('Status', status.toUpperCase(), isQueue ? Icons.tag : Icons.event_seat),
                  ),
                  Expanded(
                    child: _buildDetailGridItem('Date / Time', date, Icons.access_time),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailGridItem('Guests Count', info, Icons.people_outline),
                  ),
                  Expanded(
                    child: _buildDetailGridItem('Area / Section', subtitle, Icons.room_service_outlined),
                  ),
                ],
              ),
              
              const SizedBox(height: 28),
              
              // Order menu history section
              const Text(
                'VISIT MENU ORDERS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xffA87B6D),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 12),
              
              if (orders.isEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  decoration: BoxDecoration(
                    color: const Color(0xffF8F6F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.restaurant_menu_outlined, size: 36, color: Colors.black26),
                      SizedBox(height: 12),
                      Text(
                        'No menu orders found for this visit.',
                        style: TextStyle(color: Colors.black45, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: orders.length,
                    itemBuilder: (context, oIdx) {
                      final order = orders[oIdx];
                      final oItems = order['items'] as List<dynamic>? ?? [];
                      final total = order['totalAmount'] as num? ?? 0;
                      final payType = order['paymentType'] ?? 'QRIS';
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xffF6F4F0),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xffEFEBE7)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Order ID: #ORD-${order['id']}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xff1A3628)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffD5E8D4),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    (order['status'] ?? 'pending').toString().toUpperCase(),
                                    style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16, color: Color(0xffEFEBE7)),
                            ...oItems.map((oItem) {
                              final mName = oItem['menu']?['name'] ?? 'Menu Item';
                              final qty = oItem['quantity'] ?? 1;
                              final price = oItem['price'] as num? ?? 0;
                              
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${qty}x  $mName',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                    Text(
                                      'Rp ${(price * qty).toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            const Divider(height: 16, color: Color(0xffEFEBE7)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Paid ($payType)',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xffA87B6D)),
                                ),
                                Text(
                                  'Rp ${total.toInt().toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xff1A3628)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailGridItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xffA87B6D)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.black38, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xff1A3628))),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Column(
          children: [
            // Headbar Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xff1A3628)),
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'History Activity',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff1A3628),
                      fontFamily: 'serif',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Color(0xff1A3628)),
                    onPressed: () {
                      setState(() => _isLoading = true);
                      _loadData();
                    },
                  ),
                ],
              ),
            ),

            // Tab toggler segmented control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xffF2EFEB),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTab = 0),
                        child: Container(
                           padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _activeTab == 0 ? const Color(0xff1A3628) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              'Queue History',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _activeTab == 0 ? Colors.white : Colors.black54,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTab = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _activeTab == 1 ? const Color(0xff1A3628) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              'Reservation History',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _activeTab == 1 ? Colors.white : Colors.black54,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // List contents
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xff1A3628)),
                    )
                  : _activeTab == 0
                      ? _buildQueuesList()
                      : _buildReservationsList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: 3, // Profile tab
        onTap: (index) {
          context.go('/app');
        },
      ),
    );
  }

  Widget _buildQueuesList() {
    if (_queues.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Text(
            'No queue history yet.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xff8D5E50),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      itemCount: _queues.length,
      itemBuilder: (context, idx) {
        final item = _queues[idx];
        
        Color statusColor = const Color(0xffD5E8D4);
        Color statusTextColor = const Color(0xff1A3628);
        
        if (item['isCancelled'] == true || item['status'] == 'Cancelled') {
          statusColor = const Color(0xffFFCDD2);
          statusTextColor = const Color(0xffC62828);
        } else if (item['status'] == 'Waiting') {
          statusColor = const Color(0xffFFF2CC);
          statusTextColor = const Color(0xffD6B656);
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GestureDetector(
            onTap: () => _showDetailBottomSheet(context, item),
            child: _buildHistoryCard(
              status: item['status'],
              statusColor: statusColor,
              statusTextColor: statusTextColor,
              title: item['title'],
              subtitle: item['subtitle'],
              date: item['date'],
              info: item['info'],
              icon: Icons.tag,
            ),
          ),
        );
      },
    );
  }

  Widget _buildReservationsList() {
    if (_reservations.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Text(
            'No reservation history yet.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xff8D5E50),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      itemCount: _reservations.length,
      itemBuilder: (context, idx) {
        final item = _reservations[idx];

        Color statusColor = const Color(0xffD5E8D4);
        Color statusTextColor = const Color(0xff1A3628);
        
        if (item['isCancelled'] == true || item['status'] == 'No Show') {
          statusColor = const Color(0xffFFCDD2);
          statusTextColor = const Color(0xffC62828);
        } else if (item['status'] == 'Upcoming') {
          statusColor = const Color(0xffFFF2CC);
          statusTextColor = const Color(0xffD6B656);
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GestureDetector(
            onTap: () => _showDetailBottomSheet(context, item),
            child: _buildHistoryCard(
              status: item['status'],
              statusColor: statusColor,
              statusTextColor: statusTextColor,
              title: item['title'],
              subtitle: item['subtitle'],
              date: item['date'],
              info: item['info'],
              icon: Icons.event_seat_outlined,
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryCard({
    required String status,
    required Color statusColor,
    required Color statusTextColor,
    required String title,
    required String subtitle,
    required String date,
    required String info,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF6F4F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: const Color(0xff1A3628).withOpacity(0.08),
                ),
                child: Icon(icon, size: 28, color: const Color(0xff1A3628)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: statusTextColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1A3628),
                        fontFamily: 'serif',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(fontSize: 11, color: Colors.black45, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 13, color: Colors.black45),
                        const SizedBox(width: 4),
                        Text(
                          info,
                          style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
