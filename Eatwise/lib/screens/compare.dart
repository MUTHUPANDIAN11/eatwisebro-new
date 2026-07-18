import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/bottom_nav.dart';
import '../models/compare_services.dart';
import '../constants/app_colors.dart';
import '../models/ayurvedic_food_data.dart';

class CompareProductsScreen extends StatefulWidget {
  const CompareProductsScreen({super.key});

  @override
  State<CompareProductsScreen> createState() => _CompareProductsScreenState();
}

class _CompareProductsScreenState extends State<CompareProductsScreen> {
  // Controllers
  final TextEditingController _customController1 = TextEditingController();
  final TextEditingController _customController2 = TextEditingController();

  // UI state
  bool _isLoading = false;
  bool _showResult = false;
  Map<String, dynamic>? _comparisonResult;

  // Autocomplete state
  List<String> _suggestions1 = [];
  List<String> _suggestions2 = [];
  bool _showSuggestions1 = false;
  bool _showSuggestions2 = false;



  // --- PRO COLOR PALETTE ---
  Color get _bgColor => AppColors.bg(Theme.of(context).brightness == Brightness.dark);
  Color get _cardFill => AppColors.card(Theme.of(context).brightness == Brightness.dark);
  Color get _borderColor => AppColors.borderColor(Theme.of(context).brightness == Brightness.dark);
  Color get _textColor => AppColors.text(Theme.of(context).brightness == Brightness.dark);
  Color get _subTextColor => AppColors.subText(Theme.of(context).brightness == Brightness.dark);

  @override
  void dispose() {
    _customController1.dispose();
    _customController2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BottomNavWithScanner(
      initialIndex: 1,
      body: Scaffold(
        backgroundColor: _bgColor,
        appBar: AppBar(
          backgroundColor: _bgColor,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Check Compatibility',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // --- 1. INTRO SECTION (New Beautiful Box, No Icon) ---
                _buildIntroSection(isDark),
                
                const SizedBox(height: 32),

                // --- 2. INPUT 1 ---
                _buildCleanInput(
                  controller: _customController1,
                  hint: 'First Item (e.g. Milk)',
                  isDark: isDark,
                  showSuggestions: _showSuggestions1,
                  suggestions: _suggestions1,
                  onChanged: (val) => _updateSuggestions1(val),
                  onTap: () => _updateSuggestions1(_customController1.text),
                  onSuggestionSelected: (val) {
                    _customController1.text = val;
                    setState(() => _showSuggestions1 = false);
                  },
                ),

                // --- VS Separator ---
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    "VS",
                    style: GoogleFonts.oswald(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _subTextColor.withValues(alpha: 0.3),
                      letterSpacing: 2.0,
                    ),
                  ),
                ),

                // --- 3. INPUT 2 ---
                _buildCleanInput(
                  controller: _customController2,
                  hint: 'Second Item (e.g. Fish)',
                  isDark: isDark,
                  showSuggestions: _showSuggestions2,
                  suggestions: _suggestions2,
                  onChanged: (val) => _updateSuggestions2(val),
                  onTap: () => _updateSuggestions2(_customController2.text),
                  onSuggestionSelected: (val) {
                    _customController2.text = val;
                    setState(() => _showSuggestions2 = false);
                  },
                ),

                const SizedBox(height: 40),

                // --- 4. COMPARE BUTTON ---
                _buildCompareButton(isDark),

                const SizedBox(height: 40),

                // --- 5. RESULTS ---
                if (_showResult && _comparisonResult != null)
                  _buildResultsCard(isDark),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- NEW: Beautiful Intro Box (Clean, No Icon) ---
  Widget _buildIntroSection(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      decoration: BoxDecoration(
        color: _cardFill,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _borderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Food Compatibility',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Analyze if the food combinations can be eaten together',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: _subTextColor,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCleanInput({
    required TextEditingController controller,
    required String hint,
    required bool isDark,
    required Function(String) onChanged,
    required VoidCallback onTap,
    required bool showSuggestions,
    required List<String> suggestions,
    required Function(String) onSuggestionSelected,
  }) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: _cardFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _borderColor, width: 1.2),
          ),
          child: Column(
            children: [
              TextField(
                controller: controller,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textColor,
                ),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 15,
                    color: _subTextColor,
                    fontWeight: FontWeight.w400,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  suffixIcon: controller.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close, size: 18, color: _subTextColor),
                          onPressed: () {
                            controller.clear();
                            onChanged(''); 
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  setState(() {
                    onChanged(value);
                  });
                },
                onTap: () {
                  setState(() {
                    onTap();
                  });
                },
              ),
              
              // Suggestions List
              if (showSuggestions && suggestions.isNotEmpty)
                Container(
                  constraints: const BoxConstraints(maxHeight: 180),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: _borderColor)),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: suggestions.length,
                   itemBuilder: (context, index) {
  return Material(
    color: Colors.transparent,
    child: ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        suggestions[index],
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(fontSize: 14, color: _textColor),
      ),
      onTap: () => onSuggestionSelected(suggestions[index]),
    ),
  );
},
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompareButton(bool isDark) {
    final canCompare = _customController1.text.trim().isNotEmpty && 
                       _customController2.text.trim().isNotEmpty;

    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: canCompare ? _compareProducts : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? Colors.white : Colors.black,
          foregroundColor: isDark ? Colors.black : Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: _cardFill,
          disabledForegroundColor: _subTextColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: _isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: isDark ? Colors.black : Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                'Analyze Compatibility',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  Widget _buildResultsCard(bool isDark) {
    final hasError = _comparisonResult == null ||
        _comparisonResult!.containsKey('error') ||
        (_comparisonResult!.containsKey('success') &&
            _comparisonResult!['success'] == false);

    final safeToConsume = hasError
        ? false
        : _comparisonResult!['safe_to_consume'] ?? true;

    final simpleStatus = hasError
        ? 'Error'
        : _comparisonResult!['simple_status'] ?? 'Unknown';

    final simpleExplanation = hasError
        ? 'Please try again. Server seems busy.'
        : _comparisonResult!['simple_explanation'] ?? 'No analysis available';

    // Status Colors
    final statusColor = safeToConsume ? const Color(0xFF4CAF50) : const Color(0xFFE57373);
    final bgStatusColor = safeToConsume 
        ? const Color(0xFF4CAF50).withValues(alpha: 0.05) 
        : const Color(0xFFE57373).withValues(alpha: 0.05);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: bgStatusColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: statusColor.withValues(alpha: 0.2), width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              safeToConsume ? Icons.check_rounded : Icons.priority_high_rounded,
              color: statusColor,
              size: 32,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            simpleStatus,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: statusColor,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            simpleExplanation,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: _textColor,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: _showFoodCombinationDisclaimer,
            child: Text(
              'Tap for a note on compatibility guidance',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _subTextColor,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- LOGIC METHODS ---

  void _updateSuggestions1(String query) {
    if (query.isEmpty) {
      _suggestions1 = [];
      _showSuggestions1 = false;
      return;
    }
    _suggestions1 = AyurvedicFoodData.compareFoodDatabase
        .where((food) => food.toLowerCase().startsWith(query.toLowerCase()))
        .toList();
    _showSuggestions1 = _suggestions1.isNotEmpty;
  }

  void _updateSuggestions2(String query) {
    if (query.isEmpty) {
      _suggestions2 = [];
      _showSuggestions2 = false;
      return;
    }
    _suggestions2 = AyurvedicFoodData.compareFoodDatabase
        .where((food) => food.toLowerCase().startsWith(query.toLowerCase()))
        .toList();
    _showSuggestions2 = _suggestions2.isNotEmpty;
  }

  void _showFoodCombinationDisclaimer() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Note on Food Combinations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _textColor)),
        content: Text(AyurvedicFoodData.getFoodCombinationDisclaimer(), style: GoogleFonts.poppins(fontSize: 13, color: _subTextColor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.poppins(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _compareProducts() async {
    setState(() {
      _isLoading = true;
      _showResult = false;
    });

    try {
      final food1 = _customController1.text;
      final food2 = _customController2.text;

      final result = await CompareService.compareFood(
        food1: food1,
        food2: food2,
      );

      setState(() {
        _comparisonResult = result;
        _showResult = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _comparisonResult = {'error': 'Failed to analyze: $e'};
        _showResult = true;
      });
    }
  }
}
