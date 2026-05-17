import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../shared/widgets/custom_bottom_navbar.dart';
import '../../../../shared/widgets/custom_header.dart';
import '../../../queue/providers/queue_provider.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  String userName = 'Guest';
  
  DateTime? _selectedDate;
  String? _selectedTime;
  int _guests = 2;
  String? _selectedArea;
  bool _isPreOrder = false;
  final TextEditingController _specialRequestController = TextEditingController();

  final List<String> _availableTimes = [
    '09:00', '10:00', '11:30',
    '13:00', '14:30', '16:00',
    '17:30', '19:00'
  ];

  @override
  void initState() {
    super.initState();
    _loadUserName();
    // Default select tomorrow (H-1)
    _selectedDate = DateTime.now().add(const Duration(days: 1));
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        userName = prefs.getString('userName') ?? 'Guest';
      });
    }
  }

  @override
  void dispose() {
    _specialRequestController.dispose();
    super.dispose();
  }

  void _togglePreOrder(bool val) {
    if (val) {
      if (_selectedDate == null || _selectedTime == null || _selectedArea == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select Date, Time, and Area before adding a Pre-order Menu.'),
            backgroundColor: Color(0xff78281F),
          ),
        );
        return;
      }
    }
    setState(() {
      _isPreOrder = val;
    });
  }

  void _handleContinue() async {
    if (_selectedDate == null || _selectedTime == null || _selectedArea == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete your booking details first.'),
          backgroundColor: Color(0xff78281F),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('booking_date', DateFormat('MMM dd, yyyy').format(_selectedDate!));
    await prefs.setString('booking_time', _selectedTime!);
    await prefs.setInt('booking_guests', _guests);
    await prefs.setString('booking_area', _selectedArea!);
    await prefs.setString('booking_special_request', _specialRequestController.text);
    await prefs.setBool('booking_is_preorder', _isPreOrder);

    final activeBranch = ref.read(queueProvider).branch;
    final userId = prefs.getString('userId');

    // Save to server database
    try {
      await http.post(
        Uri.parse('http://10.0.2.2:3000/api/reservations'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'people': _guests,
          'date': _selectedDate!.toIso8601String(),
          'area': _selectedArea,
          'branch': activeBranch,
          'userId': userId,
        }),
      );
    } catch (e) {
      debugPrint('Failed to save reservation: $e');
    }

    if (_isPreOrder) {
      // Go to Menu for pre-order
      context.push('/menu'); 
    } else {
      // Just confirm the reservation
      context.push('/booking-success');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Safeguard: Ensure selected date is strictly tomorrow (H-1) or later
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final tomorrow = todayMidnight.add(const Duration(days: 1));
    if (_selectedDate == null || _selectedDate!.isBefore(tomorrow)) {
      _selectedDate = tomorrow;
    }

    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: CustomHeader(userName: userName),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    const Text(
                      'Reserve a Table',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1A3628),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Find your perfect spot and skip the wait.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 1. Select Date
                    const Text(
                      'Select Date',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 75,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 7,
                        itemBuilder: (context, index) {
                          // Restrict selection from tomorrow (H-1) up to tomorrow + 6 days (H-7)
                          final now = DateTime.now();
                          final todayMidnight = DateTime(now.year, now.month, now.day);
                          final date = todayMidnight.add(Duration(days: index + 1));
                          final isSelected = _selectedDate?.day == date.day && _selectedDate?.month == date.month;
                          
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDate = date;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 12),
                              width: 60,
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xff1A3628) : const Color(0xffF2EFEB),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? const Color(0xff1A3628) : Colors.transparent,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    DateFormat('MMM').format(date).toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white70 : Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    date.day.toString(),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormat('EEE').format(date).toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white70 : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 2. Available Times
                    const Text(
                      'Available Times',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _availableTimes.map((time) {
                        final isSelected = _selectedTime == time;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedTime = time;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: (MediaQuery.of(context).size.width - 48 - 24) / 3, // 3 columns
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xff1A3628) : const Color(0xffF2EFEB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                time,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  color: isSelected ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // 3. Number of Guests
                    const Text(
                      'Number of Guests',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xffFAF8F5),
                        border: Border.all(color: const Color(0xffEFEBE7), width: 1.5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (_guests > 1) setState(() => _guests--);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xffEAE6E1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.remove, size: 20, color: Colors.black87),
                            ),
                          ),
                          Text(
                            '$_guests People',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'serif',
                              color: Colors.black87,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() => _guests++);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xffEAE6E1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.add, size: 20, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 4. Preferred Area
                    const Text(
                      'Preferred Area',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    _buildAreaOption('Indoor', Icons.chair_alt_outlined),
                    _buildAreaOption('Outdoor', Icons.park_outlined),
                    _buildAreaOption('Smoking', Icons.smoking_rooms_outlined),
                    const SizedBox(height: 12),

                    // 5. Pre-order Menu
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xffEFE7DF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.restaurant_menu, color: Color(0xffA87B6D), size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Add Pre-order Menu',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Browse menu & pay now to skip service wait',
                                  style: TextStyle(color: Colors.black87.withOpacity(0.6), fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isPreOrder,
                            onChanged: _togglePreOrder,
                            activeColor: Colors.white,
                            activeTrackColor: const Color(0xff1A3628),
                            inactiveTrackColor: Colors.white70,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 6. Special Request
                    const Text(
                      'Special Request (Optional)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _specialRequestController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Anniversary, window seat, high chair, etc.',
                        hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
                        filled: true,
                        fillColor: const Color(0xffFAF8F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xffEFEBE7)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xffEFEBE7)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xff1A3628)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 7. Button
                    SizedBox(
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
                        onPressed: _handleContinue,
                        child: Text(
                          _isPreOrder ? 'Continue to Pre-order Menu' : 'Confirm Reservation',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 8. Footer Image Card
                    Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        color: const Color(0xff1A3628),
                        borderRadius: BorderRadius.circular(20),
                        image: const DecorationImage(
                          image: AssetImage('assets/images/booking_banner.png'), // placeholder, use network or remove if not available
                          fit: BoxFit.cover,
                          opacity: 0.6,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.8),
                                  Colors.transparent,
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                          ),
                          const Positioned(
                            bottom: 20,
                            left: 20,
                            right: 20,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Enjoy the Atmosphere',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'serif',
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Quiet corners and communal tables await you at CafeQ.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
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
    );
  }

  Widget _buildAreaOption(String title, IconData icon) {
    final isSelected = _selectedArea == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedArea = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xffD5E8D4) : const Color(0xffFAF8F5), // Light green for active
          border: Border.all(
            color: isSelected ? const Color(0xff1A3628) : const Color(0xffEFEBE7),
            width: isSelected ? 1.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xffA87B6D), size: 22),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
