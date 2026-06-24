import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();

    // Controller durasi 3 detik, jalan dari 0.0 → 1.0
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // Pakai CurvedAnimation agar terasa natural
    _progressAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    // Rebuild setiap frame animasi
    _controller.addListener(() {
      setState(() {});
    });

    // Setelah selesai 100%, tunggu sebentar lalu pindah halaman
    _controller.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double progress = _progressAnim.value;    // 0.0 → 1.0
    final int percent = (progress * 100).round();   // 0 → 100

    return Scaffold(
      backgroundColor: const Color(0xFFE8DDD4), // beige warm
      body: Center(
        child: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row: "LOADING..." di kiri, "XX%" di kanan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'LOADING...',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2B2B2B),
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2B2B2B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Progress bar: border hitam + gradient teal→pink di dalam
              Container(
                height: 16,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF2B2B2B),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double barWidth =
                          constraints.maxWidth * progress;

                      return Stack(
                        children: [
                          // Background dalam bar
                          Container(
                            color: const Color(0xFFF0EBE7),
                          ),
                          // Gradient fill yang bergerak dari kiri ke kanan
                          Container(
                            width: barWidth,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF7ECEC4), // teal/cyan
                                  Color(0xFFF08080), // salmon/pink
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
