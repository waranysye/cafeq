import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_bottom_navbar.dart';
import '../../../../shared/widgets/custom_header.dart';
import '../../providers/table_provider.dart';
import '../../../queue/providers/queue_provider.dart';
import '../../../home/providers/branch_provider.dart';

class TableMapScreen extends ConsumerStatefulWidget {
  const TableMapScreen({super.key});

  @override
  ConsumerState<TableMapScreen> createState() => _TableMapScreenState();
}

class _TableMapScreenState extends ConsumerState<TableMapScreen> {
  String userName = 'Guest';
  String selectedArea = 'Indoor';

  @override
  void initState() {
    super.initState();
    _loadUserName();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(branchProvider.notifier).fetchBranches();
      ref.read(tableProvider.notifier).fetchTables();
    });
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
    final branches = ref.watch(branchProvider);
    final tables = ref.watch(tableProvider);
    final queueState = ref.watch(queueProvider);
    
    if (branches.isEmpty || tables.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xffFDFBF7),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xff1A3628),
          ),
        ),
      );
    }

    // Get selected branch from queueState or fallback
    final branchName = queueState.branch;

    // Resolve matching branchId dynamically from branchProvider list
    int? activeBranchId;
    try {
      final match = branches.firstWhere(
        (b) => branchName.toLowerCase().contains(b.name.toLowerCase()) || 
               b.name.toLowerCase().contains(branchName.toLowerCase()),
      );
      activeBranchId = int.tryParse(match.id);
    } catch (_) {
      // Fallback to first branch in list if name match fails
      activeBranchId = int.tryParse(branches.first.id);
    }

    // Parse user's assigned table number
    final userTableStr = queueState.model?.tableNumber ?? '';
    final userTableNumber = int.tryParse(userTableStr.replaceAll(RegExp(r'[^0-9]'), '')) ?? -1;

    // Filter tables for the current selected area AND branch
    final filteredTables = tables.where((t) {
      final matchArea = t.area.toLowerCase() == selectedArea.toLowerCase();
      final matchBranch = activeBranchId == null || t.branchId == activeBranchId;
      return matchArea && matchBranch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headbar
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: CustomHeader(userName: userName),
            ),

            // Screen Header & Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Table Map',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff1A3628),
                          fontFamily: 'serif',
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xffA87B6D).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.sync, size: 14, color: Color(0xffA87B6D)),
                            SizedBox(width: 4),
                            Text(
                              'Live Map',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xffA87B6D),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    branchName,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Legend / Keterangan
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xffF2EFEB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildLegendItem('YOU', const Color(0xff1A3628), Colors.white),
                  _buildLegendItem('AVL', const Color(0xffEAF2EC), const Color(0xff183A2B)),
                  _buildLegendItem('OCC', const Color(0xffFADBD8), const Color(0xff78281F)),
                  _buildLegendItem('RES', const Color(0xffFDEBD0), const Color(0xff7E5109)),
                ],
              ),
            ),

            // Area Toggle Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  _buildAreaTab('Indoor', Icons.weekend_outlined),
                  const SizedBox(width: 8),
                  _buildAreaTab('Outdoor', Icons.deck_outlined),
                  const SizedBox(width: 8),
                  _buildAreaTab('Smoking', Icons.smoking_rooms_outlined),
                ],
              ),
            ),

            // Interactive Floor Plan Map
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xffF2EFEB), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    children: [
                      // Decorative background floor elements
                      Positioned(
                        top: 20,
                        right: 20,
                        child: Text(
                          selectedArea.toUpperCase(),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: Colors.grey.withOpacity(0.05),
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      
                      if (selectedArea == 'Indoor')
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 40,
                            color: const Color(0xffF2EFEB).withOpacity(0.5),
                            child: const Center(
                              child: Text(
                                '☕ MAIN COFFEE BAR COUNTER',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black38,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),

                      if (selectedArea == 'Outdoor')
                        Positioned(
                          top: 15,
                          left: 15,
                          child: Row(
                            children: [
                              Icon(Icons.park_outlined, color: Colors.green.withOpacity(0.15), size: 24),
                              const SizedBox(width: 4),
                              Text(
                                'GARDEN ZONE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.withOpacity(0.2),
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (selectedArea == 'Smoking')
                        Positioned(
                          top: 15,
                          left: 15,
                          child: Row(
                            children: [
                              Icon(Icons.wind_power, color: Colors.blue.withOpacity(0.15), size: 24),
                              const SizedBox(width: 4),
                              Text(
                                'VENTILATED OPEN CANOPY',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.withOpacity(0.2),
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Grid layout of tables
                      filteredTables.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : GridView.builder(
                              padding: const EdgeInsets.all(24),
                              physics: const BouncingScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 24,
                                mainAxisSpacing: 24,
                                childAspectRatio: 1.0,
                              ),
                              itemCount: filteredTables.length,
                              itemBuilder: (context, index) {
                                final table = filteredTables[index];
                                final isUserTable = ((table.number - 1) % 18) + 1 == userTableNumber;

                                // UI Table numbers start from 1 for each area
                                int uiTableNumber = index + 1;

                                return _buildVisualTable(table, isUserTable, uiTableNumber);
                              },
                            ),
                    ],
                  ),
                ),
              ),
            ),

            // Single Back Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
              child: SizedBox(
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
                    context.pop();
                  },
                  icon: const Icon(Icons.arrow_back, size: 20),
                  label: const Text(
                    'Back to Ready Screen',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: 1,
        onTap: (index) {
          context.go('/app');
        },
      ),
    );
  }

  Widget _buildLegendItem(String label, Color bgColor, Color textColor) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 24,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: label == 'YOU' ? Colors.transparent : Colors.black12,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label == 'YOU'
              ? 'Meja Kamu'
              : label == 'AVL'
                  ? 'Available'
                  : label == 'OCC'
                      ? 'Occupied'
                      : 'Reserved',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildAreaTab(String areaName, IconData icon) {
    final isSelected = selectedArea.toLowerCase() == areaName.toLowerCase();
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedArea = areaName;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xff1A3628) : const Color(0xffF2EFEB),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                areaName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisualTable(dynamic table, bool isUserTable, int uiTableNumber) {
    Color tableBg;
    Color textColor;
    String statusStr = table.status.toUpperCase();

    if (isUserTable) {
      statusStr = 'YOU';
      tableBg = const Color(0xff1A3628);
      textColor = Colors.white;
    } else if (table.status.toString().toLowerCase() == 'available') {
      statusStr = 'AVL';
      tableBg = const Color(0xffEAF2EC);
      textColor = const Color(0xff183A2B);
    } else if (table.status.toString().toLowerCase() == 'occupied') {
      statusStr = 'OCC';
      tableBg = const Color(0xffFADBD8);
      textColor = const Color(0xff78281F);
    } else {
      statusStr = 'RES';
      tableBg = const Color(0xffFDEBD0);
      textColor = const Color(0xff7E5109);
    }

    final capacity = table.capacity;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Visual Chairs surrounding the table
        ...List.generate(capacity, (index) {
          double angle = (360 / capacity) * index;
          double radius = 46.0; // Distance of chairs from center

          // Calculate chair positions relative to the center
          double x = radius * (1.0 * (angle % 360 == 0 || angle % 180 == 0 ? (angle == 0 ? 1 : -1) : 0));
          if (angle == 90) x = 0;
          if (angle == 270) x = 0;

          double y = radius * (1.0 * (angle % 180 != 0 ? (angle == 90 ? 1 : -1) : 0));

          if (capacity == 4) {
            // standard layout for 4
            if (index == 0) { x = 0; y = -radius; }
            if (index == 1) { x = radius; y = 0; }
            if (index == 2) { x = 0; y = radius; }
            if (index == 3) { x = -radius; y = 0; }
          } else if (capacity == 2) {
            // side by side
            if (index == 0) { x = -radius; y = 0; }
            if (index == 1) { x = radius; y = 0; }
          } else if (capacity == 6) {
            // hexagonal layout
            double radAngle = (angle * 3.14159) / 180;
            x = radius * 1.1 * (double.parse((radAngle).toString()) == 0 ? 0 : (radAngle == 3.14159 ? 0 : 0)); // simpler mapping
            if (index == 0) { x = 0; y = -radius; }
            if (index == 1) { x = radius; y = -radius/2; }
            if (index == 2) { x = radius; y = radius/2; }
            if (index == 3) { x = 0; y = radius; }
            if (index == 4) { x = -radius; y = radius/2; }
            if (index == 5) { x = -radius; y = -radius/2; }
          }

          return Transform.translate(
            offset: Offset(x, y),
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: isUserTable
                    ? const Color(0xffA87B6D)
                    : table.status.toString().toLowerCase() == 'occupied'
                        ? const Color(0xffEC7063)
                        : Colors.grey.shade400,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2,
                  )
                ],
              ),
            ),
          );
        }),

        // The Table itself
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: tableBg,
            shape: BoxShape.circle,
            border: Border.all(
              color: isUserTable ? const Color(0xffA87B6D) : Colors.transparent,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: isUserTable 
                    ? const Color(0xff1A3628).withOpacity(0.3) 
                    : Colors.black.withOpacity(0.08),
                blurRadius: isUserTable ? 12 : 6,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Meja $uiTableNumber',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isUserTable 
                      ? const Color(0xffA87B6D) 
                      : textColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  statusStr,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: isUserTable ? Colors.white : textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
