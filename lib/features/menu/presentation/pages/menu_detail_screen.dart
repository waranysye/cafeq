import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/custom_bottom_navbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Very basic cart provider to hold total items and price
final cartItemCountProvider = StateProvider<int>((ref) => 0);
final cartTotalPriceProvider = StateProvider<double>((ref) => 0.0);
final cartItemsProvider = StateProvider<List<Map<String, dynamic>>>((ref) => []);

class MenuDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> item;

  const MenuDetailScreen({super.key, required this.item});

  @override
  ConsumerState<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends ConsumerState<MenuDetailScreen> {
  int _quantity = 1;
  String _selectedMilk = 'Oat Milk';
  String _selectedSweetness = 'Normal';
  String _selectedTemperature = 'Hot';

  @override
  Widget build(BuildContext context) {
    // Determine if it's a drink to show options
    final isDrink = widget.item['category'] == 'COFFEE' || widget.item['category'] == 'TEA';
    
    // Parse price
    final priceStr = widget.item['price'] as String;
    final priceDouble = double.tryParse(priceStr.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Image
                Stack(
                  children: [
                    Image.asset(
                      'assets/images/${widget.item['image']}',
                      width: double.infinity,
                      height: 300,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: double.infinity,
                        height: 300,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image, size: 80, color: Colors.grey),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back, color: Color(0xff1A3628)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title & Price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.item['name'],
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff1A3628),
                                fontFamily: 'serif',
                                height: 1.1,
                              ),
                            ),
                          ),
                          Text(
                            widget.item['price'],
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xff8D5E50),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Description
                      Text(
                        widget.item['desc'].isEmpty ? 'A delicious ${widget.item['name']} prepared with artisanal precision.' : widget.item['desc'],
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Wait Time Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xffD5E8D4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.timer_outlined, size: 14, color: Color(0xff1A3628)),
                            SizedBox(width: 6),
                            Text(
                              '8 - 10 mins wait',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xff1A3628)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Options
                      if (isDrink) ...[
                        if (widget.item['name'].toString().contains('Latte') ||
                            widget.item['name'].toString().contains('Cappuccino') ||
                            widget.item['name'].toString().contains('Mocha') ||
                            widget.item['name'].toString().contains('Macchiato')) ...[
                          _buildSectionTitle('MILK OPTIONS'),
                          _buildOptionsGrid(
                            options: ['Oat Milk', 'Almond Milk', 'Soy Milk', 'Whole Milk'],
                            selected: _selectedMilk,
                            onSelect: (val) => setState(() => _selectedMilk = val),
                          ),
                          const SizedBox(height: 24),
                        ],
                        
                        _buildSectionTitle('SWEETNESS LEVEL'),
                        _buildOptionsRow(
                          options: ['Normal', 'Less Sugar', 'No Sugar'],
                          selected: _selectedSweetness,
                          onSelect: (val) => setState(() => _selectedSweetness = val),
                        ),
                        const SizedBox(height: 24),
                        
                        _buildSectionTitle('TEMPERATURE'),
                        _buildOptionsRow(
                          options: ['Hot', 'Iced'],
                          selected: _selectedTemperature,
                          onSelect: (val) => setState(() => _selectedTemperature = val),
                          icons: [Icons.thermostat, Icons.ac_unit],
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Quantity
                      _buildSectionTitle('QUANTITY'),
                      Container(
                        width: 140,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xffF6F4F0),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_quantity > 1) setState(() => _quantity--);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                child: const Icon(Icons.remove, size: 20),
                              ),
                            ),
                            Text(
                              '$_quantity',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _quantity++),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(color: Color(0xff1A3628), shape: BoxShape.circle),
                                child: const Icon(Icons.add, size: 20, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Add to Order Bottom Sheet / Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32), // padding bottom for safe area
              decoration: BoxDecoration(
                color: const Color(0xffFDFBF7),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -10),
                    blurRadius: 20,
                  )
                ],
              ),
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1A3628),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    // Update Provider
                    ref.read(cartItemCountProvider.notifier).state += _quantity;
                    ref.read(cartTotalPriceProvider.notifier).state += (priceDouble * _quantity);
                    
                    final newItem = {
                      'name': widget.item['name'],
                      'qty': _quantity,
                      'totalPrice': priceDouble * _quantity,
                      'displayPrice': 'Rp ${(priceDouble * _quantity).toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                    };
                    
                    ref.read(cartItemsProvider.notifier).update((state) => [...state, newItem]);
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${widget.item['name']} added to order!'),
                        backgroundColor: const Color(0xff1A3628),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                    context.pop();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Add to Order', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text('|', style: TextStyle(color: Colors.white54, fontSize: 16)),
                      ),
                      Text(
                        'Rp ${(priceDouble * _quantity).toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _buildOptionsGrid({required List<String> options, required String selected, required Function(String) onSelect}) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: options.map((opt) {
        final isSelected = opt == selected;
        return GestureDetector(
          onTap: () => onSelect(opt),
          child: Container(
            width: (MediaQuery.of(context).size.width - 48 - 12) / 2, // 2 columns
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xffEAF2EC) : Colors.transparent,
              border: Border.all(color: isSelected ? const Color(0xff1A3628) : const Color(0xffEFEBE7), width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  opt,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? const Color(0xff1A3628) : Colors.black87,
                  ),
                ),
                if (isSelected) const Icon(Icons.check_circle_outline, size: 18, color: Color(0xff1A3628)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOptionsRow({required List<String> options, required String selected, required Function(String) onSelect, List<IconData>? icons}) {
    return Row(
      children: options.asMap().entries.map((entry) {
        final idx = entry.key;
        final opt = entry.value;
        final isSelected = opt == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(opt),
            child: Container(
              margin: EdgeInsets.only(right: idx == options.length - 1 ? 0 : 12),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xffEAF2EC) : Colors.transparent,
                border: Border.all(color: isSelected ? const Color(0xff1A3628) : const Color(0xffEFEBE7), width: 1.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icons != null) ...[
                    Icon(icons[idx], size: 16, color: isSelected ? const Color(0xff1A3628) : Colors.black54),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    opt,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? const Color(0xff1A3628) : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
