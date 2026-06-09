import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../Controller/unified_auth_controller.dart';
import 'terms_and_conditions_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with TickerProviderStateMixin {
  UnifiedAuthController get _authController =>
      Get.find<UnifiedAuthController>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;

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
    // Fade animation for main content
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

    // Slide animation for form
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

    // Keeping original additional controllers initialized to prevent errors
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar(AppStrings.enterName, Colors.red.shade100, Colors.red.shade900);
      return;
    }
    if (_emailController.text.trim().isEmpty) {
      _showSnackBar(AppStrings.enterEmail, Colors.red.shade100, Colors.red.shade900);
      return;
    }
    if (!_emailController.text.contains('@') ||
        !_emailController.text.contains('.')) {
      _showSnackBar(AppStrings.enterValidEmail, Colors.red.shade100,
          Colors.red.shade900);
      return;
    }
    if (_passwordController.text.length < 6) {
      _showSnackBar(AppStrings.passwordMinLength,
          Colors.red.shade100, Colors.red.shade900);
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar(AppStrings.passwordsNoMatch, Colors.red.shade100, Colors.red.shade900);
      return;
    }
    if (!_agreeToTerms) {
      _showSnackBar(AppStrings.agreeToTermsRequired,
          Colors.red.shade100, Colors.red.shade900);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _authController.signUpWithEmailPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
      );

      if (result['success']) {
        Get.offAllNamed('/basic-info');
      } else {
        _showSnackBar('Signup Failed', Colors.red.shade100, Colors.red.shade900,
            messageText:
                result['message'] ?? 'An error occurred during signup');
      }
    } catch (e) {
      _showSnackBar('Error', Colors.red.shade100, Colors.red.shade900,
          messageText: 'Signup failed: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGuestSignUp() async {
    setState(() => _isLoading = true);

    try {
      final result = await _authController.signInAnonymously();

      if (result['success']) {
        _showSnackBar(
            'Welcome Guest!', Colors.green.shade100, Colors.green.shade900,
            messageText: 'You can explore EatWisely Bro as a guest');
        Get.offAllNamed('/home');
      } else {
        _showSnackBar(
            'Guest Access Failed', Colors.red.shade100, Colors.red.shade900,
            messageText: result['message'] ?? 'An error occurred');
      }
    } catch (e) {
      _showSnackBar('Error', Colors.red.shade100, Colors.red.shade900,
          messageText: 'Guest access failed: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String title, Color bgColor, Color textColor,
      {String? messageText}) {
    Get.snackbar(
      title,
      messageText ?? title,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: bgColor,
      colorText: textColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // --- PRO COLOR PALETTE (Matching SignInScreen) ---
    final bgColor = AppColors.bg(isDark);
    final textColor = isDark ? Colors.white : Colors.black;
    final inputFill = AppColors.surface(isDark);
    final borderColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final focusedBorderColor = isDark ? Colors.white : Colors.black;
    final primaryButtonColor = isDark ? Colors.white : Colors.black;
    final primaryButtonText = isDark ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 32),

                      // --- HEADER ---
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            Text(
                              AppStrings.createAccount,
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings.signUpSubtitle,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // --- 2. FORM FIELDS ---
                      SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name
                            _buildProfessionalInput(
                              controller: _nameController,
                              hint: AppStrings.fullNameHint,
                              icon: Icons.person_outline_rounded,
                              isDark: isDark,
                              bgColor: inputFill,
                              borderColor: borderColor,
                              focusedColor: focusedBorderColor,
                              textColor: textColor,
                            ),
                            const SizedBox(height: 16),

                            // Email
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
                            const SizedBox(height: 16),

                            // Password
                            _buildProfessionalInput(
                              controller: _passwordController,
                              hint: 'Password',
                              icon: Icons.lock_outline_rounded,
                              isDark: isDark,
                              bgColor: inputFill,
                              borderColor: borderColor,
                              focusedColor: focusedBorderColor,
                              textColor: textColor,
                              isPassword: true,
                              isObscure: _obscurePassword,
                              onToggleVisibility: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            // Confirm Password
                            _buildProfessionalInput(
                              controller: _confirmPasswordController,
                              hint: AppStrings.confirmPasswordHint,
                              icon: Icons.lock_outline_rounded,
                              isDark: isDark,
                              bgColor: inputFill,
                              borderColor: borderColor,
                              focusedColor: focusedBorderColor,
                              textColor: textColor,
                              isPassword: true,
                              isObscure: _obscureConfirmPassword,
                              onToggleVisibility: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),
                            const SizedBox(height: 20),

                            // Terms Checkbox
                            Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Checkbox(
                                    value: _agreeToTerms,
                                    onChanged: (value) {
                                      setState(() {
                                        _agreeToTerms = value ?? false;
                                      });
                                    },
                                    activeColor: AppColors.primary,
                                    checkColor: Colors.white,
                                    side: BorderSide(
                                      color: isDark
                                          ? Colors.grey[600]!
                                          : Colors.grey[400]!,
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const TermsAndConditionsScreen(),
                                        ),
                                      );
                                    },
                                    child: RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: AppStrings.agreeToTermsPart1,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: isDark
                                                  ? Colors.grey[400]
                                                  : Colors.grey[700],
                                            ),
                                          ),
                                          TextSpan(
                                            text: AppStrings.termsAndConditions,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 30),

                            // Sign Up Button
                            SizedBox(
                              width: double.infinity,
                              height: 60,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handleSignUp,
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
                                        'Sign Up',
                                        style: GoogleFonts.poppins(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Guest Button
                            SizedBox(
                              width: double.infinity,
                              height: 60,
                              child: OutlinedButton.icon(
                                onPressed:
                                    _isLoading ? null : _handleGuestSignUp,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  side: BorderSide(
                                    color: borderColor,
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

                            const SizedBox(height: 30),

                            // Footer (Sign In Link)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  AppStrings.alreadyHaveAccount,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(context, '/signin');
                                  },
                                  child: Text(
                                    AppStrings.signIn,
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

                            // Terms Footer Text
                            Text(
                              AppStrings.privacyNotice,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey[600]
                                    : Colors.grey[400],
                              ),
                            ),

                            const SizedBox(height: 20),

                            // --- DESIGNED BY FOOTER ---
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    'Designed and developed by',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: isDark
                                          ? Colors.grey[500]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Alagu Tech Solutions',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // --- Reusable Professional Input Field (Matches SignIn Screen) ---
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
                color: focusedColor,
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
}
