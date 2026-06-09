import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../models/dosha_assessment_model.dart';
import '../widgets/disclaimer_dialog.dart';
import '../services/dosha_assessment_service.dart';
import 'basic_info_screen.dart';
import '../models/ayurvedic_food_data.dart';

/// Screen to view current dosha profile and retake assessment
/// Now matches Home/Results screen UI style with full details.
class DoshaProfileScreen extends StatefulWidget {
  const DoshaProfileScreen({super.key});

  @override
  State<DoshaProfileScreen> createState() => _DoshaProfileScreenState();
}

class _DoshaProfileScreenState extends State<DoshaProfileScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  DoshaAssessment? _assessment;
  DoshaRecommendations? _recommendations;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _loadDoshaData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadDoshaData() async {
    try {
      // Load the saved assessment
      final assessment = await DoshaAssessmentService.loadAssessment();
      
      DoshaRecommendations? recommendations;
      if (assessment != null) {
        recommendations = DoshaAssessmentService.getRecommendations(
          assessment.primaryDosha,
        );
      }

      if (mounted) {
        setState(() {
          _assessment = assessment;
          _recommendations = recommendations;
          _isLoading = false;
        });
        _animationController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _retakeAssessment() {
    Get.to(() => const BasicInfoScreen());
  }

  void _showDisclaimer() => showAyurvedicDisclaimer(
        context,
        message: AyurvedicFoodData.getDoshaResultDisclaimer(),
      );

  // --- Main Build ---

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = AppColors.bg(isDark);
    final appBarColor = AppColors.card(isDark);
    final textColor = AppColors.text(isDark);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Dosha Profile',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : _assessment == null
              ? _buildNoAssessmentView(isDark)
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Header Card with Gradient
                        _buildHeaderCard(_assessment!),

                        const SizedBox(height: 24),

                        // 2. Disclaimer Button
                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: _showDisclaimer,
                            child: Text(
                              'Read Disclaimer',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: isDark ? Colors.grey[300] : Colors.grey[700],
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 3. Bar Chart Analysis (Replaces Pie Chart)
                        _buildDoshaBarChartCard(_assessment!, isDark),

                        const SizedBox(height: 24),

                        // 4. Dosha Type Description
                        _buildDoshaTypeDescriptionCard(_assessment!, isDark),

                        const SizedBox(height: 24),

                        // 4. Recommendations
                        if (_recommendations != null)
                          _buildRecommendationsCard(_recommendations!, isDark),

                        const SizedBox(height: 24),

                        // 5. Educational Content
                        _buildDoshaDescriptionsCard(isDark),

                        const SizedBox(height: 30),

                        // 6. Retake Button
                        _buildRetakeButton(isDark),
                        
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
    );
  }

  // --- Widgets ---

  Widget _buildHeaderCard(DoshaAssessment assessment) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.spa_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your Constitution',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _getDoshaTypeDisplayText(assessment),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoshaBarChartCard(DoshaAssessment assessment, bool isDark) {
    final cardColor = isDark ? Colors.grey[800] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    // Extract scores
    final scores = assessment.prakriti;
    double vata = scores['vata'] ?? 0;
    double pitta = scores['pitta'] ?? 0;
    double kapha = scores['kapha'] ?? 0;
    double total = vata + pitta + kapha;
    if (total == 0) total = 1;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Distribution',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.bar_chart_rounded, 
                  color: AppColors.primary, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildElementalBar("Vata", vata / total, 
                    Colors.blueAccent, "💨", isDark),
                _buildElementalBar("Pitta", pitta / total, 
                    Colors.orangeAccent, "🔥", isDark),
                _buildElementalBar("Kapha", kapha / total, 
                    Colors.green, "🌱", isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildElementalBar(String label, double percentage, Color color,
      String icon, bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          "${(percentage * 100).toInt()}%",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isDark ? Colors.white70 : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 40,
              height: 120,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              width: 40,
              height: 120 * percentage,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.7), color],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildDoshaTypeDescriptionCard(DoshaAssessment assessment, bool isDark) {
    final cardColor = isDark ? Colors.grey[800] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: AppColors.primary),
              const SizedBox(width: 12),
              Text(
                'Analysis Detail',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _getDoshaTypeDescription(assessment),
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDark ? Colors.grey[300] : Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsCard(
      DoshaRecommendations recommendations, bool isDark) {
    final cardColor = isDark ? Colors.grey[800] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, 
                  color: Colors.orangeAccent),
              const SizedBox(width: 12),
              Text(
                'Recommendations',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildRecommendationSection(
            'Dietary',
            Icons.restaurant_rounded,
            recommendations.dietary,
            Colors.orange,
            isDark,
          ),
          const SizedBox(height: 24),
          _buildRecommendationSection(
            'Lifestyle',
            Icons.self_improvement_rounded,
            recommendations.lifestyle,
            Colors.purple,
            isDark,
          ),
          const SizedBox(height: 24),
          _buildRecommendationSection(
            'Exercise',
            Icons.fitness_center_rounded,
            recommendations.exercise,
            Colors.blue,
            isDark,
          ),
          const SizedBox(height: 24),
          _buildRecommendationSection(
            'Seasonal Tips',
            Icons.wb_sunny_rounded,
            recommendations.seasonalTips,
            Colors.amber,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationSection(
    String title,
    IconData icon,
    List<String> items,
    Color color,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(left: 36, bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildDoshaDescriptionsCard(bool isDark) {
    final cardColor = isDark ? Colors.grey[800] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About the Doshas',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),
          _buildDoshaInfoRow(
            'Vata',
            'Air + Space',
            '🌬️',
            'Governs movement. Creative & energetic when balanced.',
            Colors.blueAccent,
            isDark,
          ),
          const SizedBox(height: 16),
          _buildDoshaInfoRow(
            'Pitta',
            'Fire + Water',
            '🔥',
            'Governs digestion. Intelligent & focused when balanced.',
            Colors.orangeAccent,
            isDark,
          ),
          const SizedBox(height: 16),
          _buildDoshaInfoRow(
            'Kapha',
            'Earth + Water',
            '🌱',
            'Governs structure. Calm & loving when balanced.',
            Colors.green,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildDoshaInfoRow(
    String name,
    String elements,
    String emoji,
    String desc,
    Color color,
    bool isDark,
  ) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '($elements)',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: isDark ? Colors.grey[500] : Colors.grey[500],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRetakeButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _retakeAssessment,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: AppColors.primary.withValues(alpha: 0.4),
        ),
        icon: const Icon(Icons.refresh_rounded),
        label: Text(
          'Retake Assessment',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildNoAssessmentView(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.spa_outlined,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Profile Found',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Take the assessment to discover your unique Ayurvedic constitution and get personalized advice.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _retakeAssessment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Start Assessment',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Methods (Same as Results Screen) ---
  
  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }

  String _getDoshaTypeDisplayText(DoshaAssessment assessment) {
    switch (assessment.doshaType) {
      case 'single':
        final dosha = assessment.primaryDosha;
        final emoji = dosha == 'vata' ? '🌀' : dosha == 'pitta' ? '🔥' : '🌿';
        return '$emoji ${_capitalizeFirst(dosha)} Dominant';
      case 'dual':
        final primary = assessment.primaryDosha;
        final secondary = assessment.secondaryDosha;
        final primaryEmoji = primary == 'vata' ? '🌀' : primary == 'pitta' ? '🔥' : '🌿';
        return '$primaryEmoji ${_capitalizeFirst(primary)} – ${_capitalizeFirst(secondary)}';
      default:
        return '⚖️ Tri-Dosha Balanced';
    }
  }

  String _getDoshaTypeDescription(DoshaAssessment assessment) {
    // This replicates the detailed description logic from DoshaResultsScreen
    // Simplified for brevity here, but you should paste the full switch case logic 
    // from your previous DoshaResultsScreen code block to ensure complete data accuracy.
     switch (assessment.doshaType) {
      case 'single':
        final dosha = assessment.primaryDosha;
        switch (dosha) {
          case 'vata':
            return '🌀 Your Dosha Type: Vata Dominant\n\nWhat this means:\nYour body and mind are naturally quick, light, and changeable.\nYou may notice:\n● Irregular energy and appetite\n● Light sleep or restless thoughts\n● Feeling cold easily or dry skin\n\nHelpful focus for you:\nWarm, regular meals, grounding routines, and enough rest help keep Vata balanced.';
          case 'pitta':
            return '🔥 Your Dosha Type: Pitta Dominant\n\nWhat this means:\nYour system is driven by heat, focus, and strong digestion.\nYou may notice:\n● Strong hunger and thirst\n● Good focus but quick irritation under stress\n● Feeling hot or uncomfortable in heat\n\nHelpful focus for you:\nCooling foods, balanced routines, and slowing down during stress help calm Pitta.';
          case 'kapha':
            return '🌿 Your Dosha Type: Kapha Dominant\n\nWhat this means:\nYour body is naturally stable, calm, and enduring.\nYou may notice:\n● Steady energy but slow starts\n● Deep sleep and strong immunity\n● Tendency to feel heavy or sluggish\n\nHelpful focus for you:\nLight meals, regular movement, and variety in routine help keep Kapha active.';
          default:
            return 'Your dosha constitution shows a strong single dosha dominance.';
        }

      case 'dual':
        final primary = assessment.primaryDosha;
        final secondary = assessment.secondaryDosha;
        final combo = '$primary-$secondary';
        switch (combo) {
          case 'vata-pitta':
            return '⚡ Your Dosha Type: Vata–Pitta\n\nWhat this means:\nYou have Vata\'s quickness and Pitta\'s intensity.\nYou may notice:\n● High mental activity with strong ambition\n● Energy swings between overdrive and burnout\n● Stress shows as anxiety or irritability\n\nHelpful focus for you:\nRegular meals, cooling foods, and calming routines help balance both speed and heat.';
          case 'pitta-kapha':
            return '🔥🌿 Your Dosha Type: Pitta–Kapha\n\nWhat this means:\nYou combine Pitta\'s drive with Kapha\'s stability.\nYou may notice:\n● Strong stamina and determination\n● Good digestion but weight gain if inactive\n● Calm nature with moments of intensity\n\nHelpful focus for you:\nBalanced exercise, light meals, and stress management keep both doshas in harmony.';
          case 'kapha-vata':
            return '🌬️🌿 Your Dosha Type: Kapha–Vata\n\nWhat this means:\nYou carry opposite qualities: movement and stillness.\nYou may notice:\n● Periods of high activity followed by lethargy\n● Irregular appetite with heaviness after meals\n● Emotional sensitivity with calm phases\n\nHelpful focus for you:\nWarm, light foods and a steady routine help stabilize both extremes.';
          default:
            return 'Your dosha constitution shows dual dosha characteristics with ${_capitalizeFirst(primary)} as primary and ${_capitalizeFirst(secondary)} as secondary.';
        }

      case 'tri-dosha':
      default:
        return '⚖️ Your Dosha Type: Tri-Dosha (Balanced Constitution)\n\nWhat this means:\nYour body shows a relatively balanced expression of all three doshas.\nYou may notice:\n● Adaptability to different environments\n● Balanced digestion and energy\n● Symptoms appear mainly due to lifestyle, not constitution\n\nHelpful focus for you:\nMaintain balance through varied diet, exercise, and lifestyle practices that address each dosha appropriately.';
    }
  }
}