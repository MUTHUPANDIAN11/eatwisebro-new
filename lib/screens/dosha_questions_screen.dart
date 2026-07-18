import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../models/dosha_assessment_model.dart';
import '../services/dosha_assessment_service.dart';
import '../constants/app_colors.dart';
import 'dosha_results_screen.dart';

/// Screen with 20 dosha assessment questions
class DoshaQuestionsScreen extends StatefulWidget {
  final UserBasicInfo basicInfo;

  const DoshaQuestionsScreen({super.key, required this.basicInfo});

  @override
  State<DoshaQuestionsScreen> createState() => _DoshaQuestionsScreenState();
}

class _DoshaQuestionsScreenState extends State<DoshaQuestionsScreen> {
  final List<DoshaQuestion> _questions = DoshaAssessmentService.getDoshaQuestions();
  final Map<int, String> _answers = {};
  int _currentQuestionIndex = 0;
  final PageController _pageController = PageController();

  // --- PRO COLOR PALETTE HELPERS ---
  Color get _bgColor => AppColors.bg(Theme.of(context).brightness == Brightness.dark);
  Color get _cardFill => AppColors.surface(Theme.of(context).brightness == Brightness.dark);
  Color get _borderColor => AppColors.borderColor(Theme.of(context).brightness == Brightness.dark);
  Color get _textColor => AppColors.text(Theme.of(context).brightness == Brightness.dark);
  Color get _subTextColor => AppColors.subText(Theme.of(context).brightness == Brightness.dark);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectOption(String dosha) {
    setState(() {
      _answers[_questions[_currentQuestionIndex].id] = dosha;
    });
    
    // Auto-advance to next question after a short delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
        });
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      // Note: Don't auto-submit on last question, keep submit button
    });
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeAssessment() {
    if (_answers.length < _questions.length) {
      _showIncompleteDialog();
      return;
    }

    // Calculate dosha scores
    final assessment = DoshaAssessmentService.calculateDoshaScores(
      _answers,
      basicInfo: widget.basicInfo,
    );

    // Navigate to results
    Get.off(() => DoshaResultsScreen(
      assessment: assessment,
      basicInfo: widget.basicInfo,
    ));
  }

  void _showIncompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.orange),
            const SizedBox(width: 8),
            Text(
              'Incomplete',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: _textColor,
              ),
            ),
          ],
        ),
        content: Text(
          'Please answer all ${_questions.length} questions to get accurate results.',
          style: GoogleFonts.poppins(fontSize: 14, color: _subTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Continue',
              style: GoogleFonts.poppins(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_currentQuestionIndex + 1) / _questions.length;
    final currentQuestion = _questions[_currentQuestionIndex];
    final hasAnswer = _answers.containsKey(currentQuestion.id);
    final selectedDosha = _answers[currentQuestion.id];

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _textColor, size: 20),
          onPressed: _currentQuestionIndex > 0 
              ? _previousQuestion 
              : () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Dosha Assessment',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _textColor,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // --- Custom Progress Bar ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: _bgColor,
              border: Border(bottom: BorderSide(color: _borderColor, width: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Step ${_currentQuestionIndex + 1}/${_questions.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _textColor,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Theme.of(context).brightness == Brightness.dark 
                        ? Colors.grey[800] : Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),

          // --- Question Page View ---
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Disable swipe to force selection
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final question = _questions[index];
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(question.category).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: _getCategoryColor(question.category).withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          _getCategoryName(question.category).toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: _getCategoryColor(question.category),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Question Text
                      Text(
                        question.question,
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _textColor,
                          height: 1.3,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Options List
                      ...question.options.map((option) {
                        final isSelected = selectedDosha == option.dosha;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildOptionCard(
                            option: option,
                            isSelected: isSelected,
                          ),
                        );
                      }),

                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
          ),

          // --- Bottom Action Area ---
          // Only show navigation/submit buttons on the last question or if needed
          if (_currentQuestionIndex == _questions.length - 1)
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
              decoration: BoxDecoration(
                color: _bgColor,
                border: Border(top: BorderSide(color: _borderColor, width: 0.5)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: hasAnswer ? _completeAssessment : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _borderColor,
                    disabledForegroundColor: _subTextColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Analyze My Dosha',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            )
          else if (_currentQuestionIndex > 0)
             // Optional: Show "Previous" button in bottom bar if preferred, 
             // currently handled by AppBar leading icon.
             const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required DoshaOption option,
    required bool isSelected,
  }) {
    // Active Colors
    final activeBorder = AppColors.primary;
    final activeBg = AppColors.primary.withValues(alpha: 0.08);
    final activeText = AppColors.primary;

    return GestureDetector(
      onTap: () => _selectOption(option.dosha),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : _cardFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? activeBorder : _borderColor,
            width: isSelected ? 2 : 1.2,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center, // Align with text center
          children: [
            // Custom Radio Circle
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? activeBorder : _subTextColor,
                  width: 2,
                ),
                color: isSelected ? activeBorder : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 16),
            // Option Text
            Expanded(
              child: Text(
                option.text,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? activeText : _textColor,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryName(String category) {
    switch (category) {
      case 'physical': return 'Physical';
      case 'digestive': return 'Digestion';
      case 'sleep': return 'Sleep & Energy';
      case 'mental': return 'Mental & Emotional';
      case 'lifestyle': return 'Lifestyle';
      default: return 'General';
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'physical': return Colors.blue;
      case 'digestive': return Colors.orange;
      case 'sleep': return Colors.purple;
      case 'mental': return Colors.teal;
      case 'lifestyle': return Colors.pink;
      default: return Colors.grey;
    }
  }
}