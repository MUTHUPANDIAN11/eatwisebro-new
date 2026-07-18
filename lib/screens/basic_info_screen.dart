import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../models/dosha_assessment_model.dart';
import '../constants/app_colors.dart';
import 'dosha_questions_screen.dart';

/// First step of onboarding - collect basic user information
class BasicInfoScreen extends StatefulWidget {
  const BasicInfoScreen({super.key});

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  String _selectedGender = 'male';
  DateTime _selectedDate = DateTime.now().subtract(const Duration(days: 365 * 25));
  double _selectedHeight = 170.0; // cm
  double _selectedWeight = 70; // kg

  // --- PRO COLOR PALETTE HELPERS ---
  Color get _bgColor => AppColors.bg(Theme.of(context).brightness == Brightness.dark);
  Color get _cardFill => AppColors.surface(Theme.of(context).brightness == Brightness.dark);
  Color get _borderColor => AppColors.borderColor(Theme.of(context).brightness == Brightness.dark);
  Color get _textColor => AppColors.text(Theme.of(context).brightness == Brightness.dark);
  Color get _subTextColor => AppColors.subText(Theme.of(context).brightness == Brightness.dark);

  void _showDatePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 280,
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildPickerHeader(),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Theme.of(context).brightness,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: GoogleFonts.poppins(
                      fontSize: 18,
                      color: _textColor,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _selectedDate,
                  minimumDate: DateTime(1920),
                  maximumDate: DateTime.now(),
                  onDateTimeChanged: (date) => _selectedDate = date,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHeightPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildPickerHeader(),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(brightness: Theme.of(context).brightness),
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: ((_selectedHeight - 100) * 10).toInt(),
                  ),
                  itemExtent: 40,
                  onSelectedItemChanged: (index) {
                    _selectedHeight = 100 + (index / 10);
                  },
                  children: List.generate(1501, (index) {
                    final value = 100 + (index / 10);
                    return Center(
                      child: Text(
                        '${value.toStringAsFixed(1)} cm',
                        style: GoogleFonts.poppins(fontSize: 20, color: _textColor),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWeightPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 280,
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _buildPickerHeader(),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(brightness: Theme.of(context).brightness),
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: (_selectedWeight - 30).toInt(),
                  ),
                  itemExtent: 40,
                  onSelectedItemChanged: (index) {
                    _selectedWeight = 30 + index.toDouble();
                  },
                  children: List.generate(171, (index) {
                    final value = 30 + index;
                    return Center(
                      child: Text(
                        '$value kg',
                        style: GoogleFonts.poppins(fontSize: 20, color: _textColor),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _borderColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: _subTextColor, fontSize: 16)),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              setState(() {});
            },
            child: Text('Done',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _continue() {
    final basicInfo = UserBasicInfo(
      gender: _selectedGender,
      birthdate: _selectedDate,
      units: 'metric',
      height: _selectedHeight,
      weight: _selectedWeight,
    );
    Get.to(() => DoshaQuestionsScreen(basicInfo: basicInfo));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: _textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'About You',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _textColor,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Let\'s get to know you',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _textColor,
                        height: 1.2,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'This information helps us personalize your Ayurvedic recommendations accurately.',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: _subTextColor,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- Gender Section ---
                    Text(
                      'Identity',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _textColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildGenderOption('male', 'Male', Icons.male)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildGenderOption('female', 'Female', Icons.female)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildGenderOption('other', 'Other', Icons.people_outline)),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // --- Metrics Section ---
                    Text(
                      'Body Metrics',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _textColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildInfoCard(
                      label: 'Date of Birth',
                      value: '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      icon: Icons.calendar_today_outlined,
                      onTap: _showDatePicker,
                    ),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            label: 'Height',
                            value: '${_selectedHeight.toStringAsFixed(0)} cm',
                            icon: Icons.height,
                            onTap: _showHeightPicker,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildInfoCard(
                            label: 'Weight',
                            value: '${_selectedWeight.toInt()} kg',
                            icon: Icons.monitor_weight_outlined,
                            onTap: _showWeightPicker,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // --- Footer Button ---
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption(String value, String label, IconData icon) {
    final isSelected = _selectedGender == value;
    
    // Active Colors: Primary Brand
    final activeBorder = AppColors.primary;
    final activeBg = AppColors.primary.withValues(alpha: 0.1);
    final activeIcon = AppColors.primary;

    return GestureDetector(
      onTap: () => setState(() => _selectedGender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : _cardFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? activeBorder : _borderColor,
            width: isSelected ? 2 : 1.2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? activeIcon : _subTextColor,
              size: 28,
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? activeIcon : _subTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _cardFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _borderColor, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.grey[900] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _textColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: _subTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _textColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, color: _subTextColor),
          ],
        ),
      ),
    );
  }
}
