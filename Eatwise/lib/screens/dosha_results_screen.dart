import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../models/dosha_assessment_model.dart';
import '../services/dosha_assessment_service.dart';
import '../widgets/dosha_balance_chart.dart';
import '../constants/app_colors.dart';
import '../widgets/disclaimer_dialog.dart';
import '../models/ayurvedic_food_data.dart';

/// Results screen showing dosha analysis and recommendations
class DoshaResultsScreen extends StatefulWidget {
  final DoshaAssessment assessment;
  final UserBasicInfo basicInfo;
  final bool isFromProfile; // true if retaking assessment from profile

  const DoshaResultsScreen({
    super.key,
    required this.assessment,
    required this.basicInfo,
    this.isFromProfile = false,
  });

  @override
  State<DoshaResultsScreen> createState() => _DoshaResultsScreenState();
}

class _DoshaResultsScreenState extends State<DoshaResultsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isSaving = false;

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
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    setState(() => _isSaving = true);

    try {
      await DoshaAssessmentService.saveAssessment(
        assessment: widget.assessment,
      );

      if (widget.isFromProfile) {
        // If from profile, just go back
        Get.back();
        Get.snackbar(
          'Assessment Updated',
          'Your dosha profile has been updated successfully',
          backgroundColor: AppColors.primary,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.offAllNamed('/home');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save assessment: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showDisclaimer() => showAyurvedicDisclaimer(
        context,
        message: AyurvedicFoodData.getDoshaResultDisclaimer(),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recommendations = DoshaAssessmentService.getRecommendations(
      widget.assessment.primaryDosha,
    );

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F5F5),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Your Dosha Profile',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.spa_outlined,
                      size: 80,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Disclaimer Button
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
                    const SizedBox(height: 10),

                    // Constitution vs Current State
                    _buildDoshaComparisonCard(isDark),
                    const SizedBox(height: 20),

                    // Dosha Type Description
                    _buildDoshaTypeDescriptionCard(isDark),
                    const SizedBox(height: 20),
                    // Personal Recommendations
                    _buildRecommendationsCard(recommendations, isDark),
                    const SizedBox(height: 20),

                    // Dosha Descriptions
                    _buildDoshaDescriptionsCard(isDark),
                    const SizedBox(height: 100), // Space for FAB
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _isSaving
          ? const CircularProgressIndicator()
          : FloatingActionButton.extended(
              onPressed: _saveAndContinue,
              backgroundColor: AppColors.primary,
              icon: Icon(
                widget.isFromProfile ? Icons.check : Icons.arrow_forward,
                color: Colors.white,
              ),
              label: Text(
                widget.isFromProfile ? 'Update Profile' : 'Take Me to the app',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    );
  }

  Widget _buildDoshaComparisonCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Constitution Analysis',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your unique Ayurvedic profile',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),

          // Dosha Chart
          Center(
            child: SizedBox(
              width: 250,
              height: 250,
              child: DoshaBalanceChart(
                doshaScores: widget.assessment.prakriti,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Dosha Type Badge
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    _getDoshaTypeDisplayText(widget.assessment),
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Dosha Percentages
          _buildDoshaPercentageBar(
            'Vata',
            widget.assessment.prakriti['vata'] ?? 33.33,
            const Color(0xFF81C784), // Light green
          ),
          const SizedBox(height: 12),
          _buildDoshaPercentageBar(
            'Pitta',
            widget.assessment.prakriti['pitta'] ?? 33.33,
            const Color(0xFF4CAF50), // Standard green
          ),
          const SizedBox(height: 12),
          _buildDoshaPercentageBar(
            'Kapha',
            widget.assessment.prakriti['kapha'] ?? 33.33,
            const Color(0xFF2E7D32), // Dark green
          ),
        ],
      ),
    );
  }

  Widget _buildDoshaTypeDescriptionCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            'Your Constitution Type',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _getDoshaTypeDescription(widget.assessment),
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: isDark ? Colors.grey[300] : Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoshaPercentageBar(String name, double percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationsCard(
      DoshaRecommendations recommendations, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              Icon(Icons.lightbulb_outline, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Personal Recommendations',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildRecommendationSection(
            'Dietary',
            Icons.restaurant,
            recommendations.dietary,
            Colors.orange,
            isDark,
          ),
          const SizedBox(height: 16),
          _buildRecommendationSection(
            'Lifestyle',
            Icons.self_improvement,
            recommendations.lifestyle,
            Colors.purple,
            isDark,
          ),
          const SizedBox(height: 16),
          _buildRecommendationSection(
            'Exercise',
            Icons.fitness_center,
            recommendations.exercise,
            Colors.blue,
            isDark,
          ),
          const SizedBox(height: 16),
          _buildRecommendationSection(
            'Seasonal Tips',
            Icons.wb_sunny,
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
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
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
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(left: 28, bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            'Understanding Your Doshas',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          _buildDoshaDescription(
            'Vata (Air + Space)',
            '🌬️',
            'Governs movement, circulation, breathing. When balanced: creative, energetic. When imbalanced: anxiety, insomnia.',
            const Color(0xFF2196F3),
            isDark,
          ),
          const SizedBox(height: 12),
          _buildDoshaDescription(
            'Pitta (Fire + Water)',
            '🔥',
            'Governs digestion, metabolism. When balanced: intelligent, focused. When imbalanced: anger, inflammation.',
            const Color(0xFFF44336),
            isDark,
          ),
          const SizedBox(height: 12),
          _buildDoshaDescription(
            'Kapha (Earth + Water)',
            '🌿',
            'Governs structure, stability. When balanced: calm, loving. When imbalanced: sluggishness, weight gain.',
            const Color(0xFF4CAF50),
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildDoshaDescription(
    String title,
    String emoji,
    String description,
    Color color,
    bool isDark,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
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

      case 'tri-dosha':
      default:
        return '⚖️ Tri-Dosha (Balanced Constitution)';
    }
  }

  String _getDoshaTypeDescription(DoshaAssessment assessment) {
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

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }
}
