import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../style.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EAE2),

      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            controller: _scrollController,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  HeroSection(onFeaturesPressed: () => Navigator.pushNamed(context, '/full-features')),
                  const FooterSection(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HERO SECTION
// ─────────────────────────────────────────────
class HeroSection extends StatelessWidget {
  final VoidCallback? onFeaturesPressed;
  const HeroSection({super.key, this.onFeaturesPressed});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Background container ──────────────────
        Container(
          width: double.infinity,
          color: const Color(0xFFF2EAE2),
        ),

        // ── Teal blob – top right ─────────────────
        Positioned(
          right: -80,
          top: -80,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFB8D8D4).withOpacity(0.55),
            ),
          ),
        ),

        // ── Pink blob – bottom left ───────────────
        Positioned(
          left: -80,
          bottom: -60,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF0C4B8).withOpacity(0.50),
            ),
          ),
        ),

        // ── Teal blob – bottom right ──────────────
        Positioned(
          right: -60,
          bottom: 40,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFB8D8D4).withOpacity(0.40),
            ),
          ),
        ),

        // ── Small mint accent – center bottom ─────
        Positioned(
          left: 100,
          bottom: 120,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFA5D6A7).withOpacity(0.25),
            ),
          ),
        ),

        // ── Decorative dots ───────────────────────
        ..._buildDots(),

        // ── Main content ──────────────────────────
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nav bar row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo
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
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    ),
                    // Hamburger
                    const SizedBox(width: 26),
                  ],
                ),

                const SizedBox(height: 48),

                // ── Headlines ─────────────────────
                Text('Train.',
                    style: GoogleFonts.montserrat(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1A1A1A),
                      height: 1.1,
                    )),
                Text('Test.',
                    style: GoogleFonts.montserrat(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1A1A1A),
                      height: 1.1,
                    )),
                Text('Evaluate.',
                    style: GoogleFonts.montserrat(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1A1A1A),
                      height: 1.1,
                    )),
                Text('Effortlessly.',
                    style: GoogleFonts.montserrat(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFE85550),
                      height: 1.15,
                    )),

                const SizedBox(height: 20),

                // ── Description ───────────────────
                Text(
                  'Intelligence Creation is your all-in-one platform for structured data, '
                  'natural language processing, and computer vision. No deep coding required.',
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    color: const Color(0xFF5A5A5A),
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 32),

                // ── Buttons ───────────────────────
                Row(
                  children: [
                    // Full Features – outlined
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onFeaturesPressed,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          backgroundColor: const Color(0xFFFFE082),
                        ),
                        child: Text(
                          'Full Features',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Start Now – sage green filled
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, '/projects'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA5D6A7),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Colors.black, width: 1.5),
                          ),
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
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Full Documentation
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, '/documentation'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF333A3F),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Colors.black, width: 1.5),
                          ),
                        ),
                        child: Text(
                          'Full Documentation',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // About Us
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, '/about'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Colors.black, width: 1.5),
                          ),
                        ),
                        child: Text(
                          'About Us',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 160),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Scatter dot decoration
  List<Widget> _buildDots() {
    final positions = [
      [0.75, 0.10], [0.85, 0.22], [0.60, 0.18],
      [0.80, 0.35], [0.92, 0.50], [0.65, 0.42],
    ];
    return positions
        .map((p) => Positioned(
              left: p[0] * 390,
              top: p[1] * 700,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF8A8A8A).withOpacity(0.25),
                ),
              ),
            ))
        .toList();
  }
}

// ─────────────────────────────────────────────
// FOOTER
// ─────────────────────────────────────────────
class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Container(
      width: double.infinity,
      color: AppColors.darkText,
      padding: EdgeInsets.only(top: 30, bottom: 30 + bottomPadding, left: 20, right: 20),
      child: Center(
        child: Text(
          "© 2026 Intelligence Creation. All rights reserved.",
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }
}
