import 'package:flutter/material.dart';
import '/screens/more_screen.dart';
import '/screens/compare.dart';
import '/screens/home_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';

class BottomNavWithScanner extends StatefulWidget {
  final Widget body;
  final int initialIndex;

  const BottomNavWithScanner({
    super.key,
    required this.body,
    this.initialIndex = 0,
  });

  @override
  State<BottomNavWithScanner> createState() => _BottomNavWithScannerState();
}

class _BottomNavWithScannerState extends State<BottomNavWithScanner>
    with TickerProviderStateMixin {
  late int _selectedIndex;
  bool _showScanner = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;

    setState(() {
      _selectedIndex = index;
      _showScanner = false;
    });

    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    Widget? destination;
    switch (index) {
      case 0:
        destination = const HomeScreen();
        break;
      case 1:
        destination = const CompareProductsScreen();
        break;
      case 2:
        _showMoreScreen();
        return;
    }

    if (destination != null) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation1, animation2) => destination!,
          transitionDuration: const Duration(milliseconds: 0),
        ),
      );
    }
  }

  void _showMoreScreen() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => BottomNavWithScanner(
          initialIndex: 2,
          body: const MoreScreen(),
        ),
        transitionDuration: const Duration(milliseconds: 0),
      ),
    );
  }

  // Helper methods for theme-aware colors
  Color _getNavBarColor() {
    return Get.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
  }

  Color _getSelectedColor() {
    return AppColors.primary;
  }

  Color _getUnselectedColor() {
    return Get.isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _showScanner
          ? Center(
              child: Container(
                color: Get.isDarkMode ? const Color(0xFF121212) : Colors.white,
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Scanner Active',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    color: Get.isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : widget.body,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _getNavBarColor(),
          // Added a subtle top border for separation since corner rounding is gone
          border: Border(
            top: BorderSide(
              color: Get.isDarkMode ? Colors.grey[800]! : Colors.grey[200]!,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
          // No borderRadius here (Square top)
        ),
        child: SafeArea(
          child: Container(
            height: 70, // Slightly taller to accommodate comfortable tapping
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(Icons.home_rounded, 'Home', 0),
                _buildNavItem(Icons.compare_arrows_rounded, 'Compare', 1),
                _buildNavItem(Icons.menu_rounded, 'More', 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 20 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? _getSelectedColor().withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30), // Rounded pill shape inside
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? _getSelectedColor() : _getUnselectedColor(),
            ),
            // Only show text if selected for a clean "Pill" look
            if (isSelected) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _getSelectedColor(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}