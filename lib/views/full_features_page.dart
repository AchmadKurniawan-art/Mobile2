import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';

class FullFeaturesPage extends StatelessWidget {
  const FullFeaturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 768;

    return Scaffold(
      backgroundColor: const Color(0xFFF2EAE2),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset('assets/logo.png', width: 32, height: 32, errorBuilder: (context, error, stackTrace) => Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPink.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome, color: AppColors.primaryPink, size: 18),
                    )),
                    const SizedBox(width: 8),
                    Text(
                      'Intelligence Creation',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/projects'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA5D6A7), // Bright green
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    elevation: 0,
                    side: const BorderSide(color: Colors.black, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    'Start Now →',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 24.0 : 48.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile)
                Column(
                  children: [
                    _buildFeatureCol(
                      'PROBLEM FRAMING',
                      'Strategic Challenge Drilling',
                      'Possessing the core competency to effectively bucket pain points and drill down into strategic challenges with automated framing engines.',
                    ),
                    const SizedBox(height: 32),
                    _buildFeatureCol(
                      'DATA PROCESSING',
                      'Real-time Actionable Insights',
                      'Leveraging the bandwidth to facilitate real-time data ingestion and processing to drive actionable insights across your entire development stack.',
                    ),
                    const SizedBox(height: 32),
                    _buildFeatureCol(
                      'PERFORMANCE AGILITY',
                      'Ideate, Stress-test, & Benchmark',
                      'Leveraging the bandwidth to ideate, stress-test, and benchmark value propositions with real-time agility and precision evaluation.',
                    ),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildFeatureCol(
                        'PROBLEM FRAMING',
                        'Strategic Challenge Drilling',
                        'Possessing the core competency to effectively bucket pain points and drill down into strategic challenges with automated framing engines.',
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: _buildFeatureCol(
                        'DATA PROCESSING',
                        'Real-time Actionable Insights',
                        'Leveraging the bandwidth to facilitate real-time data ingestion and processing to drive actionable insights across your entire development stack.',
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: _buildFeatureCol(
                        'PERFORMANCE AGILITY',
                        'Ideate, Stress-test, & Benchmark',
                        'Leveraging the bandwidth to ideate, stress-test, and benchmark value propositions with real-time agility and precision evaluation.',
                      ),
                    ),
                  ],
                ),
              SizedBox(height: isMobile ? 60 : 120),
              SizedBox(
                width: isMobile ? double.infinity : 400,
                child: Text(
                  'AI that will work with you, not replace you',
                  style: GoogleFonts.montserrat(
                    fontSize: isMobile ? 32 : 48,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1A1A1A),
                    height: 1.1,
                    letterSpacing: -1,
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCol(String subtitle, String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subtitle,
          style: GoogleFonts.montserrat(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: const Color(0xFF6B7A8C),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          description,
          style: GoogleFonts.montserrat(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF5A5A5A),
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
