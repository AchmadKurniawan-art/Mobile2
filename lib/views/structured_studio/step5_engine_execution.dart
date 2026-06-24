import 'package:flutter/material.dart';

class Step5EngineExecution extends StatelessWidget {
  final double testSize;
  final Function(double) onTestSizeChanged;
  final VoidCallback onPrev;
  final VoidCallback onExecute;

  const Step5EngineExecution({
    super.key,
    required this.testSize,
    required this.onTestSizeChanged,
    required this.onPrev,
    required this.onExecute,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('05', 'ENGINE EXECUTION'),
            const SizedBox(height: 64),
            
            Center(
              child: SizedBox(
                width: 600,
                child: Column(
                  children: [
                    _buildLabel('TRAINING SPLIT RATIO'),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: const Color(0xFF333333),
                              inactiveTrackColor: Colors.black12,
                              thumbColor: const Color(0xFF333333),
                              trackHeight: 4.0,
                            ),
                            child: Slider(
                              value: testSize,
                              min: 10,
                              max: 50,
                              divisions: 40,
                              onChanged: onTestSizeChanged,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF333333),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Train ${(100 - testSize).toInt()}% / Test ${testSize.toInt()}%',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      child: _buildNeoButton(
                        text: 'Start Training Engine',
                        color: const Color(0xFF4DB6AC),
                        textColor: Colors.white,
                        onPressed: onExecute,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 64),
            Container(
              width: double.infinity,
              height: 1,
              color: Colors.black12,
              margin: const EdgeInsets.only(bottom: 24),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNeoButton(
                  text: '← Previous',
                  color: Colors.white,
                  textColor: Colors.black,
                  onPressed: onPrev,
                ),
                const SizedBox(), // Empty space for alignment
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String number, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFF333333),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.black87,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.black54,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildNeoButton({
    required String text, 
    required Color color, 
    required Color textColor, 
    required VoidCallback onPressed,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    double fontSize = 14,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(4, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }
}
