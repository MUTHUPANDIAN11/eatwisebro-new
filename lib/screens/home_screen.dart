import 'package:flutter/material.dart';
import '/widgets/bottom_nav.dart';
import '/screens/profile_screen.dart';
import '/screens/food_category_detail_screen.dart';
import '../Controller/unified_auth_controller.dart';
import '../Controller/home_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../widgets/did_you_know_widget.dart';
import '../constants/app_colors.dart';
import '../models/ayurvedic_food_data.dart';
import '../widgets/disclaimer_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UnifiedAuthController get _authController =>
      Get.find<UnifiedAuthController>();
  HomeController get _homeController => Get.find<HomeController>();
  Map<String, dynamic>? _currentUser;

  @override
  void initState() {
    super.initState();
    _getcurrentUser();
  }

  void _getcurrentUser() {
    setState(() {
      _currentUser = _authController.currentUserInfo;
    });
  }

  // --- UI Helpers ---

  String _getFirstName(String? fullName) {
    if (fullName == null || fullName.isEmpty) {
      String? email = _currentUser?['email'];
      if (email != null && email.contains('@')) {
        String emailName = email.split('@').first;
        return emailName.substring(0, 1).toUpperCase() +
            emailName.substring(1).toLowerCase();
      }
      return 'Guest';
    }
    String name = fullName.split(' ').first;
    if (name.contains(RegExp(r'[0-9]')) ||
        name.length < 2 ||
        name.toLowerCase().contains('oauth')) {
      String? email = _currentUser?['email'];
      if (email != null && email.contains('@')) {
        String emailName = email.split('@').first;
        return emailName.substring(0, 1).toUpperCase() +
            emailName.substring(1).toLowerCase();
      }
      return 'Guest';
    }
    return name.substring(0, 1).toUpperCase() + name.substring(1).toLowerCase();
  }

  void _showProfileMenu() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [Colors.grey[850]!, Colors.grey[900]!]
                : [Colors.white, Colors.grey[50]!],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 12),
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[600] : Colors.grey[300],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(20),
              margin: EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 5))
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primaryDark
                        ],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        _currentUser?['displayName']?.isNotEmpty == true
                            ? _currentUser!['displayName'][0].toUpperCase()
                            : 'U',
                        style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentUser?['displayName']?.isNotEmpty == true
                              ? _currentUser!['displayName']
                              : 'Guest User',
                          style: GoogleFonts.poppins(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        if (_currentUser?['email']?.isNotEmpty == true)
                          Text(_currentUser!['email'],
                              style: GoogleFonts.poppins(
                                  fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 25),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildMenuOption(
                    icon: Icons.person_rounded,
                    title: 'View Profile',
                    subtitle: 'Manage your account settings',
                    color: AppColors.primary,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ProfileScreen()));
                    },
                  ),
                  SizedBox(height: 12),
                  if (_currentUser != null)
                    _buildMenuOption(
                      icon: Icons.logout_rounded,
                      title: 'Sign Out',
                      subtitle: 'Logout from your account',
                      color: Colors.red,
                      isDark: isDark,
                      isDestructive: true,
                      onTap: () {
                        Navigator.pop(context);
                        _showLogoutDialog();
                      },
                    ),
                ],
              ),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: isDestructive
                    ? Colors.red
                    : (isDark ? Colors.white : Colors.black87))),
        subtitle: Text(subtitle, style: GoogleFonts.poppins(fontSize: 12)),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Sign Out"),
          content: Text("Are you sure?"),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text("Cancel")),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _authController.signOut();
                Get.offAllNamed('/');
              },
              child: Text("Sign Out", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showDisclaimer() => showAyurvedicDisclaimer(
        context,
        message: AyurvedicFoodData.getCategoryDisclaimer(),
      );

  Widget _buildCategoryCard(String category) {
    final icon = AyurvedicFoodData.getCategoryIcon(category);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodCategoryDetailScreen(
              category: category,
              dosha: _homeController.primaryDosha.value,
            ),
          ),
        );
      },
      child: Container(
        width: 100,
        margin: EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: TextStyle(fontSize: 32)),
            SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                category,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernDoshaVisuals(bool isDark) {
    Map<String, double> scores =
        Map<String, double>.from(_homeController.prakriti);
    double vata = scores['vata'] ?? 0;
    double pitta = scores['pitta'] ?? 0;
    double kapha = scores['kapha'] ?? 0;
    double total = vata + pitta + kapha;
    if (total == 0) total = 1;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your Dosha Type",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.subText(isDark),
                      ),
                    ),
                    Text(
                      _homeController.primaryDosha.value != 'balanced'
                          ? '${_homeController.primaryDosha.value.toUpperCase()} Dominant'
                          : 'Balanced Constitution',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text(isDark),
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_awesome,
                    color: AppColors.primary),
              ),
            ],
          ),

          SizedBox(height: 30),

          // --- FIXED CHART SECTION ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildElementalBar(
                    "Vata", vata / total, Colors.blueAccent, "💨", isDark),
                _buildElementalBar("Pitta", pitta / total, Colors.orangeAccent,
                    "🔥", isDark),
                _buildElementalBar(
                    "Kapha", kapha / total, Colors.green, "🌱", isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildElementalBar(
      String label, double percentage, Color color, String icon, bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // 1. Percentage Text
        Text(
          "${(percentage * 100).toInt()}%",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        SizedBox(height: 8),

        // 2. The Bar Track (Clipped to prevent bleeding)
        // ClipRRect ensures the child (filled bar) never draws outside the track
        ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Container(
            width: 50,
            height: 120,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[700] : Colors.grey[100],
              borderRadius: BorderRadius.circular(25),
            ),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // The Filled Part
                AnimatedContainer(
                  duration: Duration(milliseconds: 1000),
                  curve: Curves.easeOutCubic,
                  width: 50,
                  height: 120 * percentage, // Dynamic Height
                  decoration: BoxDecoration(
                    color: color, // Removed shadow to fix "bleeding" issue
                    // Gradient makes it look premium without shadow bleed
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.7), color],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 12),

        // 3. Icon (Outside the bar)
        Text(icon, style: TextStyle(fontSize: 24)),

        SizedBox(height: 4),

        // 4. Label
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BottomNavWithScanner(
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
        },
        child: Scaffold(
          backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
          body: SafeArea(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 80.0),
              child: Column(
                children: [
                  // --- HEADER ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello,',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: AppColors.subText(isDark),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _currentUser?['isAnonymous'] == true
                                ? 'Guest'
                                : _getFirstName(_currentUser?['displayName']),
                            style: GoogleFonts.poppins(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text(isDark),
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: _showProfileMenu,
                        child: Container(
                          padding: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.primary, width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              _currentUser?['displayName']?.isNotEmpty == true
                                  ? _currentUser!['displayName'][0]
                                      .toUpperCase()
                                  : 'U',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 32),

                  // --- DOSHA SECTION ---
                  Obx(() {
                    // Read observable first to ensure GetX registers the listener
                    final hasCompleted = _homeController.hasCompletedAssessment.value;
                    final isGuest = _currentUser?['isAnonymous'] == true;
                    if (isGuest || !hasCompleted) {
                      return _buildAssessmentCard(isDark);
                    }
                    return _buildModernDoshaVisuals(isDark);
                  }),

                  SizedBox(height: 32),

                  // --- CATEGORIES SECTION (CENTERED) ---
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Food Categories',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text(isDark),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Explore ayurvedic foods',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.subText(isDark),
                          ),
                        ),
                        SizedBox(height: 8),
                        TextButton(
                          onPressed: _showDisclaimer,
                          child: Text(
                            'Read Disclaimer',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.subText(isDark),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Category List (Centered padding added)
                  SizedBox(
                    height: 140,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: BouncingScrollPhysics(),
                      // Added padding to start list nicely from edge but allow centering feel
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      itemCount: AyurvedicFoodData.categoriesList.length,
                      itemBuilder: (context, index) {
                        return _buildCategoryCard(
                            AyurvedicFoodData.categoriesList[index]);
                      },
                    ),
                  ),

                  SizedBox(height: 32),

                  // --- DID YOU KNOW ---
                  DidYouKnowWidget(
                  ),

                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssessmentCard(bool isDark) {
    final isGuest = _currentUser?['isAnonymous'] == true;
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card(isDark),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.spa_outlined, size: 48, color: AppColors.primary),
          SizedBox(height: 16),
          Text(
            isGuest ? 'Unlock Your Dosha Profile' : 'Discover Your Dosha',
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text(isDark)),
          ),
          SizedBox(height: 8),
          Text(
            isGuest
                ? 'Sign up to take the Dosha assessment and get personalized Ayurvedic recommendations.'
                : 'Take a quick assessment to get personalized food recommendations based on Ayurveda.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.subText(isDark),
                height: 1.5),
          ),
          SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => isGuest ? Get.toNamed('/signup') : Get.toNamed('/basic-info'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(isGuest ? 'Sign Up to Start' : 'Start Assessment',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}