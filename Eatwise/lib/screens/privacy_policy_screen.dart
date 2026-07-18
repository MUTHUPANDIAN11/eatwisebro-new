import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Privacy Policy', style: GoogleFonts.poppins()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy Policy - Eat Wisely Bro', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text(
              "Quick Summary: EatWisely respects your privacy. We only collect data necessary to provide our Ayurvedic food analysis service. We do not sell your personal information.\n\n"
              "Data we collect: profile info, scan history (optional), anonymous usage metrics for model improvement, and health data you consent to share for consultations.\n\n"
              "Use of data: to deliver personalized Ayurvedic recommendations and facilitate consultations with Ayurvedic consultants.\n\n"
              "Third-party sharing: We don't sell your personal information. We may share de-identified/aggregated data for model improvement.\n\n"
              "Data retention & deletion: Users can request deletion via support@eatwiselybro.com.\n\n"
              "For full details, contact support@eatwiselybro.com.",
              style: GoogleFonts.poppins(fontSize: 14, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
