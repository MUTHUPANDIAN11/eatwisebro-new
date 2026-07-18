import 'package:flutter/material.dart';
import '../utils/app_logger.dart';
import 'package:google_fonts/google_fonts.dart';
import '/screens/tutorial_screen.dart';
import '/screens/info_detail_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'terms_and_conditions_screen.dart';
import '../constants/app_colors.dart';
import '../Controller/unified_auth_controller.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final crossAxisCount = isTablet ? 2 : 1;
    final maxWidth = isTablet ? 800.0 : double.infinity;

    // --- PRO COLOR PALETTE ---
    final bgColor = AppColors.bg(isDark);
    final cardFill = AppColors.card(isDark);
    final borderColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "More",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. BRANDING HEADER ---
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardFill,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Image.asset(
                          'Assets/Images/Group 47414.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.spa_rounded,
                            color: AppColors.primary,
                            size: 30,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "EatWisely Bro",
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Ayurvedic Food Wisdom",
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: subTextColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // --- 2. MENU GRID/LIST ---
                if (isTablet)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 3.0,
                    children: _buildSectionItems(context, isDark),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _buildSectionItems(context, isDark).length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return _buildSectionItems(context, isDark)[index];
                    },
                  ),

                const SizedBox(height: 40),
                
                // Version Info (Optional but professional)
                Center(
                  child: Text(
                    "Version 1.0.0",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: subTextColor.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSectionItems(BuildContext context, bool isDark) {
    return [
       _buildProfessionalTile(
        icon: Icons.info_outline_rounded,
        title: "About Us",
        color: AppColors.primary,
        isDark: isDark,
        onTap: () => _showAboutUs(context, isDark),
      ),
      _buildProfessionalTile(
        icon: Icons.spa_outlined,
        title: "About Ayurveda",
        color: AppColors.primary,
        isDark: isDark,
        onTap: () => _showAyurvedaInfo(context, isDark),
      ),
      _buildProfessionalTile(
        icon: Icons.school_outlined,
        title: "App Tutorial",
        color: AppColors.primary,
        isDark: isDark,
        onTap: () => _showTutorial(context),
      ),
      _buildProfessionalTile(
        icon: Icons.help_outline_rounded,
        title: "FAQs",
        color: AppColors.primary,
        isDark: isDark,
        onTap: () => _showFAQs(context, isDark),
      ),
      _buildProfessionalTile(
        icon: Icons.contact_support_outlined,
        title: "Support",
        color: AppColors.primary,
        isDark: isDark,
        onTap: () => _showContactUs(context, isDark),
      ),
      _buildProfessionalTile(
        icon: Icons.gavel_rounded,
        title: "Terms & Conditions",
        color: AppColors.primary,
        isDark: isDark,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const TermsAndConditionsScreen())),
      ),
      _buildProfessionalTile(
        icon: Icons.delete_forever_rounded,
        title: "Delete Account",
        color: Colors.red,
        isDark: isDark,
        isDestructive: true,
        onTap: () => _showAccountDeletion(context, isDark),
      ),
    ];
  }

  // --- NEW: Professional Menu Tile Widget ---
  Widget _buildProfessionalTile({
    required IconData icon,
    required String title,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    // Pro Palette for Tile
    final tileColor = AppColors.card(isDark);
    final tileBorder = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final textColor = isDark ? Colors.white : Colors.black;
    final iconColor = isDestructive ? Colors.red : (isDark ? Colors.white : Colors.black87);

    return Container(
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tileBorder, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: iconColor,
                  size: 22,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? Colors.red : textColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LOGIC METHODS (Content preserved exactly as original)
  // ---------------------------------------------------------------------------

  void _showAyurvedaInfo(BuildContext context, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InfoDetailScreen(
          title: "About Ayurveda",
          content: """About Ayurveda

Ayurveda is a 5000-year-old life science that originated in India with the purpose of understanding life in its totality. The term Ayurveda comes from the Sanskrit words Ayu, meaning life, and Veda, meaning knowledge. It is not limited to healing illness but offers a structured way to understand how the human body, mind, digestion, and environment continuously influence one another.

At the heart of Ayurveda lies a simple yet profound idea: health is not the absence of disease, but the presence of balance. According to Ayurvedic understanding, the human body functions as a microcosm of nature. What happens within us reflects what happens outside us, whether it is food, climate, routine, or mental state. When this relationship remains aligned, the body sustains itself naturally. When it is disturbed, imbalance begins to appear.

🌿 Individual Constitution
Ayurveda recognizes that no two individuals are the same. Each person carries a unique internal composition governed by the functional principles of Vata, Pitta, and Kapha. These forces regulate movement, metabolism, structure, and mental tendencies. Rather than prescribing uniform solutions, Ayurveda emphasizes understanding one's natural constitution and making choices that support it. This individual-centered approach is one of the reasons Ayurveda remains relevant even in the modern world.

🔥 The Role of Digestion
Digestion occupies a central role in Ayurvedic thought. The digestive intelligence, known as Agni, determines how food is processed, absorbed, and transformed into energy. Ayurveda considers improper digestion to be the starting point of most disturbances. For this reason, food is treated as a daily influence on health, not merely a source of calories. The quality of food, its combinations, timing, and the awareness with which it is consumed are all seen as equally important.

📚 Classical Wisdom
Classical Ayurvedic texts such as the Charaka Samhita and Bhavaprakasha describe detailed principles of diet, food compatibility, seasonal alignment, and lifestyle discipline. These teachings were not meant to be rigid rules, but practical observations derived from long-term human experience. Their relevance lies in encouraging conscious decision-making rather than dependence on external correction.

🌍 Modern Relevance
In a fast-paced world where food choices are increasingly disconnected from bodily signals, Ayurveda offers a way to rebuild that connection. It does not ask for belief, but for observation. By understanding patterns within the body and responding with informed choices, Ayurveda supports long-term stability, resilience, and well-being.

Eat Wisely Bro draws inspiration from this foundational Ayurvedic understanding and applies it to modern eating habits. The goal is not to replace tradition or modern science, but to help individuals make everyday food choices with greater awareness, clarity, and respect for their own bodies.""",
        ),
      ),
    );
  }

  void _showTutorial(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TutorialScreen(
          onComplete: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  void _showFAQs(BuildContext context, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InfoDetailScreen(
          title: "FAQs for Eat Wisely Bro",
          content: """❓ Frequently Asked Questions

1. What is Eat Wisely Bro?
Eat Wisely Bro is an Ayurveda-based platform designed to help individuals make food and lifestyle choices aligned with their body's natural constitution. It focuses on Dosha recognition, food suitability, food compatibility, exercise guidance, and access to experienced Ayurvedic consultants for personalized support.

2. Is Eat Wisely Bro based on Ayurveda or modern nutrition?
Eat Wisely Bro is primarily rooted in Ayurvedic principles, particularly for understanding Doshas, digestion, lifestyle balance, and classical food compatibility. In the food compatibility feature, Ayurvedic principles form the foundation, while modern nutritional understanding is also applied where contemporary or processed foods are involved and direct classical references are not available. This combined approach allows us to provide guidance that is both traditionally grounded and practically relevant to today's food environment.

3. How does Eat Wisely Bro determine my Dosha?
Your Dosha is identified through a structured assessment based on Ayurvedic parameters such as physical traits, digestion patterns, energy levels, and behavioral tendencies. This helps in understanding your dominant Dosha and guiding food and lifestyle choices accordingly.

4. What kind of food recommendations does the app provide?
Based on your Dosha, the app provides guidance on suitable fruits, vegetables, grains, nuts, and everyday foods. It also highlights foods that may not be supportive for your constitution when consumed frequently.

5. What is food compatibility and why is it important?
Ayurveda explains that certain food combinations can disturb digestion when consumed together, even if the individual foods are healthy on their own. Eat Wisely Bro helps users understand which food combinations are supportive and which should be avoided to support better digestion.

6. Does Eat Wisely Bro provide exercise recommendations?
Yes. The app offers guidance on the type and intensity of physical activity suitable for your Dosha. This may include light, moderate, or more intense exercise recommendations to support balance rather than strain the body.

7. Can Eat Wisely Bro help with health conditions or diseases?
Eat Wisely Bro does not provide medical treatment or diagnoses. However, users seeking condition-specific or personalized dietary guidance can consult experienced Ayurvedic practitioners through the app for tailored support.

8. How can I consult an Ayurvedic practitioner through the app?
Users can book consultation slots directly through the app with trusted and experienced Ayurvedic consultants. These consultations allow for personalized diet and lifestyle guidance based on individual needs.

9. Are the Ayurvedic consultants verified?
Yes. Eat Wisely Bro works with experienced Ayurvedic practitioners who have strong clinical backgrounds and proven practice records.

10. Is Eat Wisely Bro a replacement for medical advice?
No. Eat Wisely Bro is designed to support awareness and informed daily choices. It does not replace medical diagnosis, treatment, or emergency care.

11. Who can use Eat Wisely Bro?
Eat Wisely Bro can be used by anyone interested in understanding their body better through Ayurveda, whether they are beginners or already familiar with Ayurvedic concepts.

12. Is my personal data safe on Eat Wisely Bro?
Yes. User privacy and data security are taken seriously. Personal information is handled responsibly and used only to improve guidance within the app.

13. How often should I follow the recommendations?
Ayurveda encourages consistency and awareness. Users are advised to follow the guidance mindfully and observe how their body responds over time rather than expecting instant results.

14. How can I contact Eat Wisely Bro for support?
For any queries or support, you can reach us at support@eatwiselybro.com""",
        ),
      ),
    );
  }

  void _showAboutUs(BuildContext context, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InfoDetailScreen(
          title: "About Eat Wisely Bro",
          content: """🌱 About Eat Wisely Bro

Eat Wisely Bro is built on the understanding that food is deeply personal. What nourishes one body may disturb another, and true well-being begins with knowing how your own body responds to food, routine, and activity. Ayurveda has recognized this individuality for thousands of years, and Eat Wisely Bro brings this understanding into everyday decision-making.

Our platform is rooted entirely in Ayurvedic principles. We help individuals recognize their dominant Dosha and understand how it influences digestion, energy levels, physical tendencies, and lifestyle needs. Based on this understanding, users receive guidance on which fruits, vegetables, grains, nuts, and everyday foods are naturally supportive for their constitution, and which foods may create imbalance when consumed regularly.

Eat Wisely Bro also emphasizes the importance of movement as described in Ayurveda. Rather than promoting generic fitness routines, we guide users toward exercise intensity that aligns with their Dosha, whether light, moderate, or more physically demanding activity. This approach helps users support their body without strain or imbalance.

Our platform also provides guidance on Ayurvedic food compatibility. Certain food combinations, though commonly consumed, can interfere with digestion when taken together. Eat Wisely Bro helps users understand which food combinations are supportive and which should be avoided, allowing them to make more conscious everyday choices.

For personalized Ayurvedic support beyond general guidance, users can consult experienced Ayurvedic practitioners through the app.

🎯 Our Mission
Our mission is to make authentic Ayurvedic food and lifestyle wisdom accessible in a clear, structured, and responsible manner. We aim to help individuals build awareness around their body, digestion, and daily habits so they can make informed choices rooted in their natural constitution.

🌟 Our Vision
We envision a future where people no longer rely on trial and error to understand what suits their body. A world where eating, movement, and lifestyle decisions are guided by self-awareness, balance, and time-tested Ayurvedic knowledge.

💎 Our Values
We remain committed to authenticity, accuracy, and responsibility in how Ayurveda is presented. Our guidance respects classical Ayurvedic texts and practitioner knowledge without exaggeration or shortcuts. We believe that true well-being comes from understanding, not trends.

📚 Our Sources
Our approach is informed by classical Ayurvedic texts such as the Charaka Samhita and Bhavaprakasha, along with insights from experienced Ayurvedic practitioners who apply this knowledge in real-world practice.

🤝 Our Promise
Eat Wisely Bro is committed to providing thoughtful, practical, and constitution-aware guidance that helps individuals eat, move, and live in alignment with their body.

Contact us: support@eatwiselybro.com""",
        ),
      ),
    );
  }

  void _showContactUs(BuildContext context, bool isDark) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InfoDetailScreen(
          title: "Contact Us",
          content: """📧 Get in Touch

We're here to support you and address any questions or concerns you may have while using Eat Wisely Bro. Your feedback and queries help us improve and serve you better.

📬 Email Us
support@eatwiselybro.com

💬 What Can You Contact Us For
- Questions related to Ayurvedic principles, Dosha understanding, or food compatibility
- Clarification or corrections regarding information provided in the app
- Suggestions or feedback to improve existing features
- Technical issues, bugs, or app-related support
- Partnership or collaboration inquiries
- Media, research, or general communication
- User feedback, reviews, or experience sharing

⏰ Response Time
We aim to respond to all queries within 24–48 business hours.

🤝 Partnerships & Collaborations
We are open to meaningful collaborations with individuals and organizations aligned with our vision, including:
- Ayurvedic practitioners and institutions
- Health and wellness professionals
- Nutrition and lifestyle experts
- Research-focused organizations

💡 Feature Suggestions
Have an idea that can improve Eat Wisely Bro? We welcome thoughtful suggestions that enhance user understanding and experience.

🔧 Technical Support
If you are experiencing technical issues, please include the following details when contacting us to help us assist you efficiently:
- Device type and operating system
- App version
- Description of the issue
- Screenshots, if available

We are committed to continuously improving Eat Wisely Bro and ensuring a reliable, meaningful experience for our users.""",
        ),
      ),
    );
  }

  void _showAccountDeletion(BuildContext context, bool isDark) {
    // Reusing the same professional color scheme for dialogs
    final bgColor = AppColors.surface(isDark);
    final textColor = isDark ? Colors.white : Colors.black87;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.delete_forever, color: Colors.red, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              "Delete Account",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "⚠️ This action cannot be undone!",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "What will be deleted:",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDeletionItem("• Your account and profile information", isDark),
                _buildDeletionItem("• All scan history and analysis results", isDark),
                _buildDeletionItem("• Saved allergen preferences", isDark),
                _buildDeletionItem("• Daily nutrition AI data", isDark),
                _buildDeletionItem("• App settings and preferences", isDark),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              "Cancel",
              style: GoogleFonts.poppins(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => _confirmAccountDeletion(context, isDark),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              "Delete",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeletionItem(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
    );
  }

  void _confirmAccountDeletion(BuildContext context, bool isDark) {
    Navigator.of(context).pop(); // Close first dialog

    final bgColor = AppColors.surface(isDark);
    final textColor = isDark ? Colors.white : Colors.black87;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Final Confirmation",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              "Are you absolutely sure?",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "This will permanently remove all your data.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              "Keep Account",
              style: GoogleFonts.poppins(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => _deleteAccount(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              "Yes, Delete",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteAccount(BuildContext context) async {
    Navigator.of(context).pop(); // Close confirmation dialog

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1A1A1A)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const CircularProgressIndicator(color: Colors.red),
          ),
        ),
      ),
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (user != null) {
        await user.delete();
      }

      if (!context.mounted) return;

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      Get.offAllNamed('/landing');
      
    } catch (e) {
      if (!context.mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      // Simple fallback if deletion fails (often requires re-auth)
      if (e.toString().contains('requires-recent-login')) {
         Get.snackbar("Security Requirement", "Please log out and log in again to delete your account.");
         await Get.find<UnifiedAuthController>().signOut();
         Get.offAllNamed('/landing');
      } else {
         Get.snackbar("Error", "Could not delete account automatically. Please contact support.");
      }
      AppLogger.info('❌ Account deletion error: $e');
    }
  }
}