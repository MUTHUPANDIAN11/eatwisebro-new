import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ayurvedic_food_data.dart';
import '../constants/app_colors.dart';

class FoodCategoryDetailScreen extends StatefulWidget {
  final String category;
  final String dosha;

  const FoodCategoryDetailScreen({
    super.key,
    required this.category,
    required this.dosha,
  });

  @override
  State<FoodCategoryDetailScreen> createState() =>
      _FoodCategoryDetailScreenState();
}

class _FoodCategoryDetailScreenState extends State<FoodCategoryDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  Map<String, List<String>>? foodData;

  @override
  void initState() {
    super.initState();
    _loadFoodData();
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut));

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
  }

  void _loadFoodData() {
    foodData = AyurvedicFoodData.getFoodRecommendations(
      widget.dosha,
      widget.category,
    );
  }

  void _startAnimations() {
    _fadeController.forward();
    Future.delayed(
        const Duration(milliseconds: 200), () => _slideController.forward());
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.grey[900] : const Color(0xFFF5F5F5);
    final appBarColor = isDark ? Colors.grey[850] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.category,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        centerTitle: true,
      ),
      body: _buildBody(isDark),
    );
  }

  Widget _buildBody(bool isDark) {
    if (foodData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.no_food_outlined,
              size: 64,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No data available',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView( // Single scroll view for the whole page
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 40),
          child: Column(
            children: [
              // 1. Header Card
              _buildHeaderCard(isDark),

              // 2. Disclaimer Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Align(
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
              ),

              // 3. Food Lists (Side by Side)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start, // Align tops
                  children: [
                    // NO (Have Not) Column
                    Expanded(
                      child: _buildFoodColumn(
                        title: "NO ▲ (Have Not)",
                        subtitle: "Aggravates ${widget.dosha}",
                        foods: foodData!['no'] ?? [],
                        baseColor: Colors.red,
                        icon: Icons.close_rounded,
                        isDark: isDark,
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // YES (Have) Column
                    Expanded(
                      child: _buildFoodColumn(
                        title: "YES ▼ (Have)",
                        subtitle: "Balances ${widget.dosha}",
                        foods: foodData!['yes'] ?? [],
                        baseColor: Colors.green,
                        icon: Icons.check_rounded,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark) {
    final icon = AyurvedicFoodData.getCategoryIcon(widget.category);
    
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                icon,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.category,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'For ${widget.dosha.toUpperCase()} Dosha',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodColumn({
    required String title,
    required String subtitle,
    required List<String> foods,
    required Color baseColor,
    required IconData icon,
    required bool isDark,
  }) {
    // Styling for the column container
    final bgColor = isDark
        ? baseColor.withValues(alpha: 0.05)
        : baseColor.withValues(alpha: 0.05); // Very light tint
    final borderColor = baseColor.withValues(alpha: 0.2);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Crucial for embedding in ScrollView
        children: [
          // Column Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: baseColor.withValues(alpha: isDark ? 0.15 : 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(19), // match parent radius
              ),
            ),
            child: Column(
              children: [
                Icon(icon, color: baseColor, size: 24),
                const SizedBox(height: 4),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: baseColor,
                  ),
                ),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Divider(height: 1, color: borderColor),

          // List Items
          if (foods.isEmpty)
             Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'No specific items listed',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: List.generate(foods.length, (index) {
                  return _buildFoodItem(
                    foods[index],
                    baseColor,
                    index,
                    isDark,
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFoodItem(
      String food, Color color, int index, bool isDark) {
    // Check if this is a note/caveat (e.g. "in moderation")
    final isNote = food.contains('*') || food.startsWith('(');
    final cardColor = isDark ? Colors.grey[850] : Colors.white;

    return AnimatedBuilder(
      animation: _slideController,
      builder: (context, child) {
        // Stagger animation slightly based on index
        final delay = (index * 0.05).clamp(0.0, 0.5); // Cap delay
        final val = (_slideController.value - delay).clamp(0.0, 1.0);
        final progress = Curves.easeOutCubic.transform(val);

        return Transform.translate(
          offset: Offset(0, 10 * (1 - progress)),
          child: Opacity(
            opacity: progress,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        width: double.infinity, // Ensure full width within column
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          // Subtle indicator strip on left
          border: Border(
            left: BorderSide(
              color: color.withValues(alpha: 0.5),
              width: 3,
            ),
          ),
        ),
        child: Text(
          food,
          style: GoogleFonts.poppins(
            fontSize: isNote ? 11 : 13,
            fontWeight: isNote ? FontWeight.w400 : FontWeight.w500,
            color: isNote
                ? (isDark ? Colors.grey[400] : Colors.grey[600])
                : (isDark ? Colors.white : Colors.black87),
            fontStyle: isNote ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ),
    );
  }

  void _showDisclaimer() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.grey[850] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.grey[300] : Colors.grey[700];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Disclaimer', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: textColor)),
        content: Text(AyurvedicFoodData.getCategoryDisclaimer(), style: GoogleFonts.poppins(fontSize: 13, color: subTextColor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}