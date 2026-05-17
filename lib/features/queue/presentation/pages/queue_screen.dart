import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_header.dart';
import '../../providers/queue_provider.dart';

class QueuePage extends ConsumerStatefulWidget {
  const QueuePage({super.key});

  @override
  ConsumerState<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends ConsumerState<QueuePage> {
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
    final notifier = ref.read(queueProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xffF6F3EE),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(userName: userName),
              const SizedBox(height: 30),
              if (queue.tableReady)
                _buildTableReadyState(context, queue, notifier)
              else if (queue.isInQueue)
                _buildInQueueState(context, queue, notifier)
              else
                _buildJoinQueueState(context, queue, notifier),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableReadyState(BuildContext context, queue, notifier) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 120,
          height: 120,
          decoration: const BoxDecoration(
            color: Color(0xff1A3628),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(Icons.check_circle_outline, color: Colors.white, size: 60),
          ),
        ),
        const SizedBox(height: 30),
        const Text(
          'Your Table is Ready!',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
        ),
        const SizedBox(height: 16),
        if (queue.model?.tableNumber != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xffA87B6D),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xffA87B6D).withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              'ASSIGNED TABLE: ${queue.model!.tableNumber}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          queue.model?.tableNumber != null
              ? 'Please proceed directly to Table ${queue.model!.tableNumber}.\nYour host has set everything up for you!'
              : 'Please proceed to the host stand.\nYour server is waiting for you.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
        ),
        const SizedBox(height: 40),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xffF2EFEB), borderRadius: BorderRadius.circular(30)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xffA87B6D), shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    const Text('Now Serving', style: TextStyle(color: Color(0xffA87B6D), fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '#${queue.queueNumber}',
                style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Color(0xff1A3628), height: 1.0),
              ),
              const SizedBox(height: 8),
              const Text('YOUR QUEUE NUMBER', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 1.5)),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(color: Color(0xffEFEBE7), thickness: 2),
              ),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundImage: AssetImage('assets/images/marco.png'), // placeholder
                    backgroundColor: Color(0xffEFEBE7),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        queue.model?.hostName ?? 'Prema Admin',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Text('Your Host', style: TextStyle(color: Colors.black54, fontSize: 13)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(color: Color(0xffF2EFEB), shape: BoxShape.circle),
                    child: const Icon(Icons.chat_bubble_outline, color: Colors.black87),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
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
              context.push('/checkconfirm');
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text("I'm Here", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(width: 8),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black87,
                  side: const BorderSide(color: Colors.black26),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  context.push('/tablelocation');
                },
                icon: const Icon(Icons.map_outlined),
                label: const Text('View Table', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade200),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  notifier.cancelQueue();
                },
                icon: Icon(Icons.cancel_outlined, color: Colors.red.shade700),
                label: const Text('Cancel Queue', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xffEFEBE7), borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset('assets/images/Ceremonial Matcha.png', width: 64, height: 64, fit: BoxFit.cover),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Seasonal Pick', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(height: 4),
                    Text('Try our Maple Pecan Latte while you wait for your order.', style: TextStyle(color: Colors.black87, fontSize: 13, height: 1.3)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildInQueueState(BuildContext context, queue, notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xffEAF2EC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("You're in line!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xff183A2B))),
                    SizedBox(height: 4),
                    Text("We'll notify you when your table is ready.", style: TextStyle(color: Colors.black87)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Live Status', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  const Text('Live Updates', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(color: const Color(0xff1A3628), borderRadius: BorderRadius.circular(24)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Text('Your Spot', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 12),
                    Text('#${queue.queueNumber}', style: const TextStyle(fontSize: 56, color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text(queue.branch, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(color: Color(0xff2A4A3A), borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Now Serving', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Text('#${queue.currentServing}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(height: 40, width: 1, color: Colors.white24),
                    Column(
                      children: [
                        const Text('Est. Wait', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Text('${queue.estimatedWait}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.people_outline, color: AppColors.secondary),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${queue.model?.people ?? queue.guests} people ahead of you', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      const Text('Estimated seating by 14:15', style: TextStyle(color: Colors.black54, fontSize: 13)),
                    ],
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(),
              ),
              Row(
                children: [
                  const Icon(Icons.notifications_none, color: AppColors.secondary),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("We'll text you", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 4),
                      Text('Notification when your table is ready', style: TextStyle(color: Colors.black54, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 58,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black87,
              side: const BorderSide(color: Colors.black26),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: notifier.cancelQueue,
            child: const Text('Cancel Queue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildJoinQueueState(BuildContext context, queue, notifier) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Join the Queue', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xff1A3628))),
          const SizedBox(height: 36),
          const Text('SELECT BRANCH', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 13, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: queue.branch,
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
            decoration: InputDecoration(
              filled: true, fillColor: const Color(0xffEFEBE7),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w500),
            items: const [
              DropdownMenuItem(value: 'CafeQ Dago Bandung', child: Text('CafeQ Dago Bandung')),
              DropdownMenuItem(value: 'CafeQ Kemang Jakarta Selatan', child: Text('CafeQ Kemang Jakarta Selatan')),
              DropdownMenuItem(value: 'CafeQ Sudirman Jakarta Pusat', child: Text('CafeQ Sudirman Jakarta Pusat')),
            ],
            onChanged: (value) => notifier.selectBranch(value!),
          ),
          const SizedBox(height: 36),
          const Text('PREFERRED AREA', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 13, letterSpacing: 1.2)),
          const SizedBox(height: 16),
          Row(
            children: [
              buildAreaButton(title: 'Indoor', icon: Icons.weekend_outlined, selected: queue.area == 'Indoor', onTap: () => notifier.selectArea('Indoor')),
              const SizedBox(width: 12),
              buildAreaButton(title: 'Outdoor', icon: Icons.deck_outlined, selected: queue.area == 'Outdoor', onTap: () => notifier.selectArea('Outdoor')),
              const SizedBox(width: 12),
              buildAreaButton(title: 'Smoking', icon: Icons.smoking_rooms_outlined, selected: queue.area == 'Smoking', onTap: () => notifier.selectArea('Smoking')),
            ],
          ),
          const SizedBox(height: 48),
          const Center(child: Text('HOW MANY GUESTS?', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 13, letterSpacing: 1.2))),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(color: const Color(0xffEFEBE7), shape: BoxShape.circle),
                child: IconButton(onPressed: notifier.decreaseGuests, icon: const Icon(Icons.remove, color: Colors.black87), padding: const EdgeInsets.all(16)),
              ),
              const SizedBox(width: 40),
              Text(queue.guests.toString().padLeft(2, '0'), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, color: Color(0xff1A3628))),
              const SizedBox(width: 40),
              Container(
                decoration: BoxDecoration(color: const Color(0xffEFEBE7), shape: BoxShape.circle),
                child: IconButton(onPressed: notifier.increaseGuests, icon: const Icon(Icons.add, color: Colors.black87), padding: const EdgeInsets.all(16)),
              ),
            ],
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity, height: 62,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff2A4A3A), 
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 0,
              ),
              onPressed: queue.guests > 0 ? notifier.joinQueue : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('Join the Queue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(width: 12),
                  Icon(Icons.arrow_forward),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAreaButton({required String title, required IconData icon, required bool selected, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 100,
          decoration: BoxDecoration(
            color: selected ? const Color(0xff2A4A3A) : const Color(0xffEFEBE7),
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))] : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? Colors.white : Colors.black54, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: selected ? FontWeight.bold : FontWeight.w600, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
