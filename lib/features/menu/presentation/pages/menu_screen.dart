import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_header.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/menu_provider.dart';
import '../../data/models/menu_model.dart';
import 'menu_detail_screen.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> with SingleTickerProviderStateMixin {
  String userName = 'Guest';
  int _selectedCategoryIndex = 0;
  
  final List<String> _categories = ['Coffee', 'Tea', 'Pastry'];

  @override
  void initState() {
    super.initState();
    _loadUserName();
    Future.microtask(() {
      ref.read(menuProvider.notifier).fetchMenus();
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

  String _getDisplaySubCategory(String sub) {
    switch (sub.toUpperCase()) {
      case 'SIGNATURE': return 'Signature';
      case 'ESPRESSO_BASED': return 'Espresso Based';
      case 'MANUAL_BREW': return 'Manual Brew';
      case 'CLASSIC_TEA': return 'Classic Tea';
      case 'MODERN_TEA': return 'Modern Tea';
      case 'REFRESHERS': return 'Refreshers';
      case 'SWEET_PASTRY': return 'Sweet Pastry';
      case 'DESSERT': return 'Dessert';
      default:
        return sub.split('_').map((str) => str.isNotEmpty ? str[0].toUpperCase() + str.substring(1).toLowerCase() : '').join(' ');
    }
  }

  String? _getSubCategorySubtitle(String sub) {
    switch (sub.toUpperCase()) {
      case 'SIGNATURE': return 'Crafted Daily';
      case 'MANUAL_BREW': return 'Slow Bar';
      default: return null;
    }
  }

  bool _shouldBeBig(String sub, int index) {
    if (index == 0) {
      final upperSub = sub.toUpperCase();
      return upperSub == 'SIGNATURE' || upperSub == 'MANUAL_BREW' || upperSub == 'SWEET_PASTRY';
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = ref.watch(menuProvider);
    final currentCategoryName = _categories[_selectedCategoryIndex];
    final cartItemCount = ref.watch(cartItemCountProvider);
    final cartTotalPrice = ref.watch(cartTotalPriceProvider);

    // Build dynamic items for current selected category
    final dbCat = currentCategoryName.toUpperCase();
    final catItems = menuItems.where((item) => item.category.toUpperCase() == dbCat).toList();

    // Group items by subCategory
    final Map<String, List<MenuModel>> subGroups = {};
    for (final item in catItems) {
      subGroups.putIfAbsent(item.subCategory, () => []).add(item);
    }

    final List<Map<String, dynamic>> currentCategoryData = [];
    subGroups.forEach((sub, items) {
      final displaySub = _getDisplaySubCategory(sub);
      final subtitle = _getSubCategorySubtitle(sub);

      final mappedItems = items.asMap().entries.map((entry) {
        final idx = entry.key;
        final item = entry.value;
        
        String resolvedImage = '${item.name}.png';
        final map = {
          'English Breakfast': 'English Breakfast.jpg',
          'Jasmine Green Tea': 'Jasmine Green Tea.jpg',
          'Lychee Black Tea': 'Lychee Black Tea.jpg',
          'Hibiscus Berry Tea': 'Hibiscus Berry Tea.jpg',
          'Japanese Iced Coffee': 'Japanese Iced Coffee.jpg',
          'Cappuccino': 'cappucino.jpg',
          'Mocha': 'mocha.jpg',
          'Butter Croissant': 'Almond Croissant.png',
          'Matcha Cloud Latte': 'Ceremonial Matcha.png',
          'Cold Brew Citrus': 'Cold Brew.png',
        };
        if (map.containsKey(item.name)) resolvedImage = map[item.name]!;
        if (item.image != null && item.image!.isNotEmpty) resolvedImage = item.image!;

        return {
          'category': item.category,
          'name': item.name,
          'desc': item.description ?? '',
          'price': 'Rp ${item.price.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
          'image': resolvedImage,
          'isBig': _shouldBeBig(sub, idx),
        };
      }).toList();

      currentCategoryData.add({
        'subCategory': displaySub,
        'subtitle': subtitle,
        'items': mappedItems,
      });
    });

    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (Navigator.canPop(context))
                            IconButton(
                              icon: const Icon(Icons.arrow_back, color: Color(0xff1A3628)),
                              onPressed: () => Navigator.pop(context),
                            ),
                          Expanded(
                            child: CustomHeader(userName: userName),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        'Our Menu',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff1A3628),
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Categories
                      Row(
                        children: List.generate(_categories.length, (index) {
                          final isSelected = index == _selectedCategoryIndex;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCategoryIndex = index;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xff1A3628) : const Color(0xffF2EFEB),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  _categories[index],
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : Colors.black54,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: menuItems.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xff1A3628),
                          ),
                        )
                      : AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (Widget child, Animation<double> animation) {
                            return FadeTransition(opacity: animation, child: child);
                          },
                          child: ListView.builder(
                            key: ValueKey<int>(_selectedCategoryIndex),
                            padding: const EdgeInsets.fromLTRB(24, 10, 24, 100),
                            physics: const BouncingScrollPhysics(),
                            itemCount: currentCategoryData.length,
                            itemBuilder: (context, index) {
                              final section = currentCategoryData[index];
                              return _buildSection(section);
                            },
                          ),
                        ),
                ),
              ],
            ),
            
            // View Order Floating Bar
            if (cartItemCount > 0)
              Positioned(
                bottom: 24,
                left: 24,
                right: 24,
                child: GestureDetector(
                  onTap: () {
                    context.push('/payment');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xff1A3628),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$cartItemCount',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'View Order',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                        const Spacer(),
                        Text(
                          'Rp ${cartTotalPrice.toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(Map<String, dynamic> section) {
    final List items = section['items'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              section['subCategory'],
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xff1A3628),
                fontFamily: 'serif',
              ),
            ),
            if (section['subtitle'] != null)
              Text(
                section['subtitle'],
                style: const TextStyle(
                  color: Color(0xffA87B6D),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ...items.map((item) {
          if (item['isBig'] == true) {
            return _buildBigItemCard(item);
          } else {
            return _buildSmallItemCard(item);
          }
        }).toList(),
      ],
    );
  }

  Widget _buildBigItemCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MenuDetailScreen(item: item)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: const Color(0xffF8F6F2),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Image.asset(
                'assets/images/${item['image']}',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, size: 50, color: Colors.grey),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['name'],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff1A3628),
                          fontFamily: 'serif',
                        ),
                      ),
                      Text(
                        item['price'],
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['desc'].isEmpty ? 'A delicious ${item['name']} prepared with artisanal precision.' : item['desc'],
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff1A3628),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => MenuDetailScreen(item: item)),
                        );
                      },
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Add to Order', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallItemCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MenuDetailScreen(item: item)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xffF8F6F2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/${item['image']}',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, size: 30, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff1A3628),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['desc'].isEmpty ? 'A delicious ${item['name']} prepared with artisanal precision.' : item['desc'],
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['price'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: Color(0xffA87B6D),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
