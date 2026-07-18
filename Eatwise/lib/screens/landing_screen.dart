import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../constants/app_strings.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  LandingPageState createState() => LandingPageState();
}

class LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  double _titleOpacity = 0.0;
  double _taglineOpacity = 0.0;
  double _buttonOpacity = 0.0;
  double _creditsOpacity = 0.0;
  bool _isLoading = false;

  Offset get _buttonSlideOffset =>
      _buttonOpacity > 0 ? const Offset(0, 0) : const Offset(0, 0.25);

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _handleGetStarted() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenGetStarted', true);

    await Future.delayed(const Duration(milliseconds: 1000));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      // Navigating to SignInScreen as per the new flow
      Navigator.pushReplacementNamed(context, '/signin');
    }
  }

  Future<void> _setupAnimations() async {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _titleOpacity = 1.0;
        });
      }
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _taglineOpacity = 1.0;
        });
      }
    });

    const buttonDelay = 500;
    Future.delayed(const Duration(milliseconds: buttonDelay), () {
      if (mounted) {
        setState(() {
          _buttonOpacity = 1.0;
        });
      }
    });

    Future.delayed(const Duration(milliseconds: buttonDelay + 500), () {
      if (mounted) {
        setState(() {
          _creditsOpacity = 1.0;
        });
      }
    });
  }

  // --- RESTORED ORIGINAL BUTTON STYLE ---
  Widget _buildGetStartedButton(double screenWidth) {
    const double buttonHeight = 64;
    const double pillRadius = 40;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: AnimatedOpacity(
        opacity: _buttonOpacity,
        duration: const Duration(milliseconds: 600),
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          offset: _buttonSlideOffset,
          child: GestureDetector(
            onTap: _handleGetStarted,
            child: Container(
              height: buttonHeight,
              width: screenWidth,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(pillRadius),
                border: Border.all(color: Colors.black87, width: 1.6),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        AppStrings.getStarted,
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Image.asset(
                        AppImages.arrowUpRight,
                        color: Colors.white,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.arrow_outward_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCredits(bool isDark) {
    final textColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final brandColor = isDark ? Colors.white : Colors.black;

    return AnimatedOpacity(
      opacity: _creditsOpacity,
      duration: const Duration(milliseconds: 600),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.designedBy,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.companyName,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: brandColor,
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Using professional background color from other screens
    final bgColor = AppColors.bg(isDark);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- 1. LOGO (Fully Visible & Professional) ---
                  AnimatedOpacity(
                    opacity: _titleOpacity,
                    duration: const Duration(milliseconds: 700),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      child: Image.asset(
                        AppImages.logo,
                        width: 240, // Nice and large
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.restaurant_menu,
                          size: 80,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // --- 2. TAGLINE ---
                  AnimatedOpacity(
                    opacity: _taglineOpacity,
                    duration: const Duration(milliseconds: 700),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        AppStrings.tagline,
                        style: GoogleFonts.poppins(
                          color: AppColors.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // --- 3. BUTTON (Your Original Design) ---
            _buildGetStartedButton(screenWidth),
            
            const SizedBox(height: 20),
            
            // --- 4. CREDITS (New Footer) ---
            _buildCredits(isDark),
          ],
        ),
      ),
    );
  }
}