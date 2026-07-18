import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:get/get.dart';
import '../constants/app_colors.dart';
import 'privacy_policy_screen.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('Terms & Conditions', style: GoogleFonts.poppins()),
        backgroundColor: isDark ? Colors.grey[850] : Colors.white,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last updated: December 2024', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text(
              "Eat Wisely Bro is a wellness and food-guidance platform based on Ayurvedic principles. By using the Services you agree to these Terms & Conditions.\n\n"
              "1. Nature of Ayurveda & User Understanding:\n"
              "Ayurveda is an ancient science focused on holistic balance and prevention. Results may vary from person to person.\n\n"
              "2. No Medical Advice Disclaimer:\n"
              "Eat Wisely Bro does not provide medical diagnosis or emergency services. The content is educational and not a substitute for professional medical advice.\n\n"
              "3. Limitation of Liability:\n"
              "Eat Wisely Bro, RMSSAD Private Ltd. and its consultants shall not be held liable for adverse effects resulting from following app suggestions. Use advice at your own discretion.\n\n"
              "4. Source of Information & Expert Validation:\n"
              "Recommendations are derived from classical Ayurvedic texts and reviewed by experts.\n\n"
              "5. Ayurvedic Consultants on the Platform:\n"
              "Consultants undergo verification, knowledge checks and interviews; individual results may vary.\n\n"
              "6. User Responsibilities & Consent for Health Data Usage:\n"
              "Users must supply accurate information and consent to health data processing per our Privacy Policy.\n\n"
              "7. Age & Subscriptions:\n"
              "No age restriction (parental supervision recommended for minors). Subscriptions are non-refundable unless explicitly stated.\n\n"
              "8. Intellectual Property, Prohibited Use, Termination & Updates:\n"
              "All app content is owned by RMSSAD Private Ltd. We reserve the right to suspend or terminate access for misuse.\n\n"
              "9. Governing Law & Contact:\n"
              "These Terms are governed by applicable laws; contact support@eatwiselybro.com for queries.\n\n",
              style: GoogleFonts.poppins(fontSize: 14, height: 1.45),
            ),

            // Link to Privacy Policy
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PrivacyPolicyScreen()));
              },
              child: Text('View our Privacy Policy', style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),

            const SizedBox(height: 28),
            Text('By using Eat Wisely Bro, you confirm that you have read, understood, and agreed to these Terms & Conditions.', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
