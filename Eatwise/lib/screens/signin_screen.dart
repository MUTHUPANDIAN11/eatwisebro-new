import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Controller/unified_auth_controller.dart';
import 'terms_and_conditions_screen.dart';
import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../constants/app_strings.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurepassword = true;

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;

  // Animations
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
  }

  void _startAnimations() {
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _slideController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // --- PRO COLOR PALETTE ---
    // Background: Pure White (Light) or Deep Black (Dark)
    final bgColor = AppColors.bg(isDark);
    // Text: White (Dark) or Absolute Black (Light)
    final textColor = isDark ? Colors.white : Colors.black;
    // Inputs: Transparent fill with border
    final inputFill = AppColors.surface(isDark);
    // Borders: Subtle Grey (Inactive) -> High Contrast (Active)
    final borderColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final focusedBorderColor = isDark ? Colors.white : Colors.black;

    // Primary Button: High Contrast Inverse
    final primaryButtonColor = isDark ? Colors.white : Colors.black;
    final primaryButtonText = isDark ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SizedBox(
          width: screenWidth,
          height: screenHeight,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 28), // Slightly more padding
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // --- 1. LOGO (No Circle, Full Visibility) ---
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SizedBox(
                      height: 120, // Generous height for visibility
                      width: 180,
                      child: Image.asset(
                        AppImages.logo,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.restaurant_menu,
                          size: 60,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  // --- 2. MAIN CONTENT ---
                  SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          AppStrings.welcomeBack,
                          style: GoogleFonts.poppins(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                            height: 1.2,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.loginSubtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // --- INPUT FIELDS ---
                        _buildProfessionalInput(
                          controller: _emailController,
                          hint: AppStrings.emailHint,
                          icon: Icons.email_outlined,
                          isDark: isDark,
                          bgColor: inputFill,
                          borderColor: borderColor,
                          focusedColor: focusedBorderColor,
                          textColor: textColor,
                        ),

                        const SizedBox(height: 20),

                        _buildProfessionalInput(
                          controller: _passwordController,
                          hint: AppStrings.passwordHint,
                          icon: Icons.lock_outline,
                          isDark: isDark,
                          bgColor: inputFill,
                          borderColor: borderColor,
                          focusedColor: focusedBorderColor,
                          textColor: textColor,
                          isPassword: true,
                          isObscure: _obscurepassword,
                          onToggleVisibility: () {
                            setState(() {
                              _obscurepassword = !_obscurepassword;
                            });
                          },
                        ),

                        const SizedBox(height: 16),

                        // Forgot Password
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: _handleForgotPassword,
                            child: Text(
                              AppStrings.forgotPassword,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary, // Keeping branding here
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // --- PRIMARY BUTTON (Solid High Contrast) ---
                        SizedBox(
                          width: double.infinity,
                          height: 60, // Taller, more tappable
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleSignIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryButtonColor,
                              foregroundColor: primaryButtonText,
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: primaryButtonText,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Text(
                                    'Log In',
                                    style: GoogleFonts.poppins(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // --- 5. SECONDARY BUTTON (Guest) ---
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _handleGuestSignIn,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              side: BorderSide(
                                color: borderColor, // Subtle border
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            icon: Icon(
                              Icons.person_outline_rounded,
                              color: textColor,
                              size: 22,
                            ),
                            label: Text(
                              'Continue as Guest',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Footer
                        Center(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppStrings.noAccount,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Get.toNamed('/signup');
                                    },
                                    child: Text(
                                      AppStrings.signUp,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TermsAndConditionsScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  AppStrings.termsPrivacy,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? Colors.grey[600]
                                        : Colors.grey[400],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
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

  // --- Reusable Professional Input Field ---
  Widget _buildProfessionalInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    required Color bgColor,
    required Color borderColor,
    required Color focusedColor,
    required Color textColor,
    bool isPassword = false,
    bool isObscure = false,
    VoidCallback? onToggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          obscureText: isObscure,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: bgColor,
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 15,
              color: isDark ? Colors.grey[600] : Colors.grey[500],
              fontWeight: FontWeight.w400,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Icon(
                icon,
                color: isDark ? Colors.grey[500] : Colors.grey[500],
                size: 24,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 40),
            suffixIcon: isPassword
                ? Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: IconButton(
                      onPressed: onToggleVisibility,
                      icon: Icon(
                        isObscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: isDark ? Colors.grey[500] : Colors.grey[500],
                        size: 22,
                      ),
                    ),
                  )
                : null,
            // Default Border
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: borderColor,
                width: 1.2,
              ),
            ),
            // Focused Border (High Contrast)
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: focusedColor, // Black in light mode, White in dark
                width: 2.0,
              ),
            ),
            // Error Border
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: Colors.redAccent,
                width: 1.2,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: Colors.redAccent,
                width: 2.0,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleForgotPassword() async {
    if (_emailController.text.trim().isEmpty) {
      _showSnackBar(AppStrings.enterEmailFirst, Colors.orange);
      return;
    }

    try {
      final authController = Get.find<UnifiedAuthController>();
      await authController.sendPasswordResetEmail(_emailController.text.trim());
      _showSnackBar(AppStrings.resetEmailSent, Colors.green);
    } catch (e) {
      _showSnackBar('${AppStrings.resetEmailFailed}$e', Colors.red);
    }
  }

  void _handleSignIn() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar(AppStrings.fillAllFields, Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authController = Get.find<UnifiedAuthController>();
      final result = await authController.signInWithEmailPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        _showSnackBar(AppStrings.welcomeBackMsg, Colors.green);
        Get.offAllNamed('/home');
      } else {
        _showSnackBar(result['message'] ?? AppStrings.signInFailed, Colors.red);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('${AppStrings.signInFailedWith}$e', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _handleGuestSignIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authController = Get.find<UnifiedAuthController>();
      final result = await authController.signInAnonymously();

      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        _showSnackBar(AppStrings.welcomeGuest, Colors.green);
        Get.offAllNamed('/home');
      } else {
        _showSnackBar(result['message'] ?? 'Guest sign in failed', Colors.red);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Guest sign in failed: $e', Colors.red);
    }
  }
}
