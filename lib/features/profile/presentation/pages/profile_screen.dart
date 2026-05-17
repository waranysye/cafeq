import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/widgets/custom_bottom_navbar.dart';
import '../../../../core/theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = 'Julian Anderson';
  
  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        userName = prefs.getString('userName') ?? 'Julian Anderson';
      });
    }
  }

  void _showEditProfileSheet() {
    final nameController = TextEditingController(text: userName);
    final passwordController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xffFDFBF7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff1A3628),
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Stack(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundImage: AssetImage('assets/images/profile.png'),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xff1A3628),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Full Name', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              const Text('New Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Leave blank to keep current',
                  hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1A3628),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () async {
                    if (nameController.text.isNotEmpty) {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString('userName', nameController.text);
                      setState(() {
                        userName = nameController.text;
                      });
                    }
                    if (mounted) Navigator.pop(context);
                  },
                  child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  void _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userName');
    if (mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFDFBF7),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header for Profile
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Row(
                children: [
                  const Icon(Icons.coffee, color: Color(0xff1A3628), size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'CafeQ',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff1A3628),
                      letterSpacing: -0.5,
                      fontFamily: 'serif',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Color(0xff1A3628)),
                    onPressed: () => context.push('/notifications'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined, color: Color(0xff1A3628)),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Avatar and Name
                    GestureDetector(
                      onTap: _showEditProfileSheet,
                      child: Stack(
                        children: [
                          const CircleAvatar(
                            radius: 46,
                            backgroundImage: AssetImage('assets/images/profile.png'),
                            backgroundColor: Color(0xffEFEBE7),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xff1A3628),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xffFDFBF7), width: 2),
                              ),
                              child: const Icon(Icons.edit, color: Colors.white, size: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1A3628),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Member since Oct 2023',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 32),

                    // Sections
                    _buildSectionHeader('Account Settings'),
                    _buildSectionContainer([
                      _buildMenuItem(Icons.person_outline, 'Personal Info', onTap: _showEditProfileSheet),
                      _buildDivider(),
                      _buildMenuItem(Icons.security, 'Security'),
                      _buildDivider(),
                      _buildMenuItem(Icons.payment, 'Payment Methods'),
                    ]),

                    _buildSectionHeader('My Activity'),
                    _buildSectionContainer([
                      _buildMenuItem(Icons.history, 'Reservation History', onTap: () {
                        context.push('/queue-history?tab=1');
                      }),
                      _buildDivider(),
                      _buildMenuItem(Icons.receipt_long, 'Queue History', isHighlighted: true, onTap: () {
                        context.push('/queue-history?tab=0');
                      }),
                    ], isHighlighted: true),

                    _buildSectionHeader('Preferences'),
                    _buildSectionContainer([
                      _buildMenuItem(Icons.notifications_active_outlined, 'Notification Settings'),
                      _buildDivider(),
                      _buildMenuItem(Icons.palette_outlined, 'Theme', trailingText: 'Light Mode'),
                      _buildDivider(),
                      _buildMenuItem(Icons.language, 'Language'),
                    ]),

                    _buildSectionHeader('Support'),
                    _buildSectionContainer([
                      _buildMenuItem(Icons.help_outline, 'Help Center'),
                      _buildDivider(),
                      _buildMenuItem(Icons.description_outlined, 'Terms of Service'),
                    ]),

                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xffD32F2F),
                          side: const BorderSide(color: Color(0xffFFCDD2), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.logout, size: 20),
                        onPressed: _handleLogout,
                        label: const Text(
                          'Log Out',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'CafeQ v2.4.0',
                      style: TextStyle(fontSize: 12, color: Colors.black38, fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xff1A3628),
            fontFamily: 'serif',
          ),
        ),
      ),
    );
  }

  Widget _buildSectionContainer(List<Widget> children, {bool isHighlighted = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: const Color(0xffF2EFEB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {String? trailingText, VoidCallback? onTap, bool isHighlighted = false}) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: isHighlighted
            ? BoxDecoration(
                color: const Color(0xff2C4C3B),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              )
            : null,
        child: Row(
          children: [
            Icon(icon, size: 22, color: isHighlighted ? Colors.white : Colors.black87),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isHighlighted ? Colors.white : Colors.black87,
                ),
              ),
            ),
            if (trailingText != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  trailingText,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
            Icon(Icons.chevron_right, size: 20, color: isHighlighted ? Colors.white70 : Colors.black38),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(color: Color(0xffEFEBE7), height: 1, thickness: 1),
    );
  }
}
