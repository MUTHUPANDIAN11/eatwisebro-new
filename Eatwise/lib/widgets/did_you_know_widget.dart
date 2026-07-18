import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/food_facts_service.dart';
import '../utils/app_logger.dart';
import 'skeleton_loader.dart';

class DidYouKnowWidget extends StatefulWidget {
  final VoidCallback? onRefresh;

  const DidYouKnowWidget({super.key, this.onRefresh});

  @override
  State<DidYouKnowWidget> createState() => _DidYouKnowWidgetState();
}

class _DidYouKnowWidgetState extends State<DidYouKnowWidget>
    with SingleTickerProviderStateMixin {
  String? _foodFact;
  bool _isLoading = true;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadFoodFact();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadFoodFact() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      AppLogger.debug('💡 Loading food fact...');
      final response = await FoodFactsService.getRandomFoodFact(forceRefresh: true);

      AppLogger.debug('💡 Food fact response keys: ${response.keys.toList()}');
      AppLogger.debug('💡 Food fact response: $response');

      if (!mounted) return;

      if (response.containsKey('error')) {
        AppLogger.warning('❌ Food fact error: ${response['error']}');
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _foodFact =
              'Did you know? Honey never spoils and can last thousands of years!';
        });
        return;
      }

      final fact = response['fact'] as String?;
      AppLogger.debug('💡 Extracted fact: "$fact"');

      if (fact == null || fact.isEmpty) {
        AppLogger.warning('⚠️ Fact is null or empty, using fallback');
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _foodFact = 'Did you know? Apples float in water because they are 25% air!';
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _foodFact = fact;
        _isLoading = false;
      });

      // Start fade animation
      _fadeController.forward(from: 0.0);

      AppLogger.info('✅ Food fact loaded successfully');
    } catch (e) {
      AppLogger.error('❌ Error loading food fact: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _foodFact =
            'Did you know? Apples float in water because they are 25% air!';
      });
    }
  }

  Widget _buildFactContent() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white : Colors.black,
            width: 2,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with bulb icon (centered)
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.lightbulb,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Did You Know?',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16),

              // Food fact text (centered)
              Center(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Text(
                    _foodFact ?? 'Loading...',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.9)
                          : Colors.black87,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 16),

              Center(
                child: Text(
                  '',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.5)
                        : Colors.black45,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _foodFact == null) {
      return const DidYouKnowSkeleton();
    }

    return _buildFactContent();
  }
}
