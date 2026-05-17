import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_header.dart';
import '../../providers/queue_provider.dart';

class CheckConfirmScreen extends ConsumerStatefulWidget {
  const CheckConfirmScreen({super.key});

  @override
  ConsumerState<CheckConfirmScreen> createState() => _CheckConfirmScreenState();
}

class _CheckConfirmScreenState extends ConsumerState<CheckConfirmScreen> {
  String userName = 'Guest';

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
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(queueProvider);
    final tableNumber = queue.model?.tableNumber ?? "A-055";
    final hostName = queue.model?.hostName ?? "Prema Admin";

    return Scaffold(
      backgroundColor: const Color(0xffF6F3EE),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CustomHeader(userName: userName),
              const SizedBox(height: 40),
              
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.check_circle_outline, color: Color(0xff1A3628), size: 50),
                ),
              ),
              
              const SizedBox(height: 30),
              
              const Text(
                'Welcome to\nCafeQ!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42, 
                  fontWeight: FontWeight.w900, 
                  color: Color(0xff1A3628),
                  height: 1.1,
                ),
              ),
              
              const SizedBox(height: 20),
              
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(fontSize: 18, color: Colors.black87),
                  children: [
                    TextSpan(text: '$hostName is ready to seat you at '),
                    TextSpan(
                      text: 'Table #$tableNumber.',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Reserved Card
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/indoor.png'), // placeholder image
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(Colors.black38, BlendMode.darken),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_cafe_outlined, color: Colors.white, size: 64),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xff1A3628),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '#$tableNumber',
                            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'RESERVED FOR YOU',
                            style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.directions_walk, color: Color(0xffA87B6D)),
                  const SizedBox(width: 8),
                  Text(
                    'Follow $hostName to your seat',
                    style: const TextStyle(color: Color(0xffA87B6D), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 62,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1A3628),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: () {
                    context.push('/menu'); // Will create menu later
                  },
                  child: const Text('View Menu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              
              const SizedBox(height: 40),
              
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xffF2EFEB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: Colors.red.shade100, shape: BoxShape.circle),
                      child: const Icon(Icons.person_outline, color: Colors.redAccent),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your Host: $hostName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(
                            '$hostName will provide you with a complimentary water and take your initial drink order shortly.',
                            style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
