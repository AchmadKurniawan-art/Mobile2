import 'package:flutter/material.dart';

class Step5EngineExecution extends StatelessWidget {
  final TextEditingController epochsController;
  final TextEditingController batchSizeController;
  final TextEditingController lrController;
  final VoidCallback onPrev;
  final VoidCallback onExecute;

  const Step5EngineExecution({
    super.key,
    required this.epochsController,
    required this.batchSizeController,
    required this.lrController,
    required this.onPrev,
    required this.onExecute,
  });

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.sizeOf(context).width > 600;

    Widget formContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('EPOCHS / ITERATIONS'),
        _buildTextField(epochsController, 'e.g., 10'),
        const SizedBox(height: 16),
        _buildLabel('BATCH SIZE'),
        _buildTextField(batchSizeController, 'e.g., 32'),
        const SizedBox(height: 16),
        _buildLabel('LEARNING RATE'),
        _buildTextField(lrController, 'e.g., 0.001'),
      ],
    );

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
            const SizedBox(height: 32),
            
            isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: formContent),
                      const SizedBox(width: 32),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F6F3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.black45, width: 1),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ENGINE INSTRUCTIONS',
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'This will start tokenizing the corpus, extracting features using TF-IDF or Word2Vec, and training the classifier architecture with the specified hyperparameters. Results will update in real time.',
                                style: TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.bold, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      formContent,
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F6F3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black45, width: 1),
                        ),
                        child: const Text(
                          'This will start tokenizing the corpus, extracting features using TF-IDF or Word2Vec, and training the classifier architecture with the specified hyperparameters.',
                          style: TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.bold, height: 1.4),
                        ),
                      ),
                    ],
                  ),
            
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              height: 1,
              color: Colors.black12,
              margin: const EdgeInsets.only(bottom: 24),
            ),
            Row(
              children: [
                Expanded(
                  child: _buildNeoButton(
                    text: '← Previous',
                    color: Colors.white,
                    textColor: Colors.black,
                    onPressed: onPrev,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNeoButton(
                    text: 'Start NLP Training',
                    color: const Color(0xFF4DB6AC),
                    textColor: Colors.white,
                    onPressed: onExecute,
                  ),
                ),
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

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.black87, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.black87, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.black87, width: 2),
        ),
      ),
    );
  }

  Widget _buildNeoButton({required String text, required Color color, required Color textColor, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(3, 3),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
