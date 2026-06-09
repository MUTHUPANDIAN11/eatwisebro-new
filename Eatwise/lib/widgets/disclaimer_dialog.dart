import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Shared utility to show a themed Ayurvedic disclaimer dialog.
/// Pass [title] and [message] to customize content.
void showAyurvedicDisclaimer(
  BuildContext context, {
  String title = 'Disclaimer',
  required String message,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.card(isDark),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          color: AppColors.text(isDark),
        ),
      ),
      content: Text(
        message,
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: AppColors.subText(isDark),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Close',
            style: GoogleFonts.poppins(color: AppColors.primary),
          ),
        ),
      ],
    ),
  );
}
