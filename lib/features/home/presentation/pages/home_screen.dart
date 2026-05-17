import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_header.dart';

import '../../../menu/providers/menu_provider.dart';
import '../../providers/branch_provider.dart';

import '../widgets/area_card.dart';
import '../widgets/branch_card.dart';
import '../widgets/popular_brew_card.dart';
import '../widgets/promo_card.dart';
import '../widgets/queue_status_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  Timer? _branchPollTimer;

  List<dynamic> filteredMenus = [];
  String userName = 'Guest';

  @override
  void initState() {
    super.initState();
    _loadUserName();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(menuProvider.notifier).fetchMenus();
      await ref.read(branchProvider.notifier).fetchBranches();

      setState(() {
        filteredMenus = ref.read(menuProvider);
      });
    });

    _branchPollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        ref.read(branchProvider.notifier).fetchBranches();
      }
    });
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? 'Guest';
    });
  }

  void searchMenu(String value) {
    final menus = ref.read(menuProvider);

    final results = menus.where((menu) {
      final name = menu.name.toLowerCase();
      final category = menu.category.toLowerCase();

      return name.contains(value.toLowerCase()) ||
          category.contains(value.toLowerCase()) ||
          'cafeq'.contains(value.toLowerCase());
    }).toList();

    setState(() {
      filteredMenus = results;
    });
  }

  String _resolveMenuImage(dynamic menu) {
    if (menu.image != null && menu.image!.isNotEmpty) {
      return 'assets/images/${menu.image}';
    }

    final name = menu.name;
    String resolved = '$name.png';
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

    if (map.containsKey(name)) {
      resolved = map[name]!;
    }

    return 'assets/images/$resolved';
  }

  String _formatPrice(int price) {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}';
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuProvider);
    final displayedItems = searchController.text.isEmpty ? menuState : filteredMenus;

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              /// HEADER
              CustomHeader(userName: userName),

              const SizedBox(height: 30),

              /// WELCOME
              Text('Welcome back, $userName!', style: AppTextStyles.heading),

              const SizedBox(height: 6),

              Text(
                'The aroma of fresh beans is waiting for you.',
                style: AppTextStyles.body,
              ),

              const SizedBox(height: 26),

              /// SEARCH
              TextField(
                controller: searchController,
                onChanged: searchMenu,

                decoration: InputDecoration(
                  hintText: 'Search for coffee, treats, or tables...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            searchController.clear();
                            searchMenu('');
                          },
                        )
                      : null,

                  filled: true,
                  fillColor: Colors.white,

                  contentPadding: const EdgeInsets.symmetric(vertical: 18),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              /// PROMO
              const PromoCard(),

              const SizedBox(height: 28),

              /// QUEUE STATUS
              const QueueStatusCard(),

              const SizedBox(height: 34),

              /// POPULAR BREWS TITLE (DYNAMIC BASED ON SEARCH STATE)
              Text(
                searchController.text.isEmpty ? 'Popular Brews' : 'Search Results',
                style: AppTextStyles.headingMobile,
              ),

              const SizedBox(height: 18),

              /// POPULAR BREWS LIST
              if (menuState.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (searchController.text.isNotEmpty && displayedItems.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'No matches found',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try searching for another brew or treat',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 255,

                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),

                    itemCount: searchController.text.isEmpty
                        ? (displayedItems.length > 3 ? 3 : displayedItems.length)
                        : displayedItems.length,

                    separatorBuilder: (_, __) => const SizedBox(width: 16),

                    itemBuilder: (context, index) {
                      final menu = displayedItems[index];

                      return PopularBrewCard(
                        image: _resolveMenuImage(menu),
                        title: menu.name,
                        price: _formatPrice(menu.price),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 40),

              /// AREA TITLE
              Text('Select Your Area', style: AppTextStyles.headingMobile),

              const SizedBox(height: 18),

              /// AREA LIST
              SizedBox(
                height: 230,

                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),

                  children: const [
                    AreaCard(
                      title: 'Indoor',
                      image: 'assets/images/indoor.png',
                    ),

                    SizedBox(width: 16),

                    AreaCard(
                      title: 'Outdoor',
                      image: 'assets/images/outdoor.png',
                    ),

                    SizedBox(width: 16),

                    AreaCard(
                      title: 'Smoking Area',
                      image: 'assets/images/smoking.png',
                    ),

                    SizedBox(width: 20),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              /// BRANCH TITLE
              Text('Nearby Branches', style: AppTextStyles.headingMobile),

              const SizedBox(height: 20),

              /// BRANCH CARD
              if (ref.watch(branchProvider).isEmpty)
                const Center(child: CircularProgressIndicator())
              else
                SizedBox(
                  height: 480,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: ref.watch(branchProvider).length,
                    separatorBuilder: (_, __) => const SizedBox(width: 20),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: MediaQuery.of(context).size.width * 0.85,
                        child: BranchCard(branch: ref.watch(branchProvider)[index]),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _branchPollTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }
}
