import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DocumentationPage extends StatelessWidget {
  const DocumentationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EAE2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset('assets/logo.png', width: 24, height: 24),
            const SizedBox(width: 8),
            Text(
              'API Documentation',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Dotted Background
          Positioned.fill(
            child: CustomPaint(painter: DottedBackgroundPainter()),
          ),

          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                _buildEndpointSection(
                  method: 'POST',
                  endpoint: '/api/dataset-requests/',
                  methodColor: const Color(0xFF48C9B0),
                  endpointColor: const Color(0xFFFADBD8),
                  triggeredWhen:
                      'The user completes the Dataset Definition phase and proceeds to processing.',
                  direction: 'Intelligence Creation -> External Application',
                  description:
                      'We will send a request to your application requesting a dataset based on the user\'s framing and feature requirements.',
                  payloadTitle: 'Payload Format (JSON)',
                  payload: '''{
  "project_id": "85669",
  "problem_framing": "Customer Churn Predictor",
  "required_feature": [
    "user_id",
    "last_transaction_date",
    "total_spending",
    "churn"
  ],
  "jumlah data": 2000,
  "callback_url": "http://our-server.com/api/dataset-receive/"
}''',
                ),

                const SizedBox(height: 32),

                _buildEndpointSection(
                  method: 'POST',
                  endpoint: '/api/dataset-receive/',
                  methodColor: const Color(0xFF48C9B0),
                  endpointColor: const Color(0xFFFADBD8),
                  triggeredWhen:
                      'Your application has finished preparing the requested dataset.',
                  direction: 'External Application -> Intelligence Creation',
                  description:
                      'You must call this endpoint to notify us that the dataset is ready and provide the download link. This endpoint resolves the loading screen on the user\'s client.',
                  payloadTitle: 'Expected Payload Format (JSON)',
                  payload: '''{
  "project_id": "85669",
  "status": "success",
  "download_url": "http://your-server.com/datasets/export_123.csv",
  "file_name": "export_123.csv"
}''',
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEndpointSection({
    required String method,
    required String endpoint,
    required Color methodColor,
    required Color endpointColor,
    required String triggeredWhen,
    required String direction,
    required String description,
    required String payloadTitle,
    required String payload,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF333A3F), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0xFF333A3F), offset: Offset(6, 6)),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: methodColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  method,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: endpointColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  endpoint,
                  style: GoogleFonts.firaCode(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE74C3C),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildInfoRow('Triggered When: ', triggeredWhen),
          const SizedBox(height: 12),
          _buildInfoRow('Direction: ', direction),
          const SizedBox(height: 12),
          _buildInfoRow('Description: ', description),
          const SizedBox(height: 24),
          Text(
            payloadTitle,
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF333A3F),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2C3236), // Dark background for code
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              payload,
              style: GoogleFonts.firaCode(
                fontSize: 13,
                color: const Color(0xFFE6E6E6),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.montserrat(
          fontSize: 14,
          color: const Color(0xFF5A5A5A),
          height: 1.5,
        ),
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF333A3F),
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}

class DottedBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF8A8A8A).withOpacity(0.2)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const spacing = 30.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawPoints(PointMode.points, [Offset(x, y)], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
