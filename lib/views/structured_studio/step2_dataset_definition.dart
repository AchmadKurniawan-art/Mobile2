import 'package:flutter/material.dart';

class Step2DatasetDefinition extends StatelessWidget {
  final TextEditingController datasetNameController;
  final TextEditingController targetColumnController;
  final TextEditingController featuresController;
  final String datasetSource;
  final ValueChanged<String> onDatasetSourceChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step2DatasetDefinition({
    super.key,
    required this.datasetNameController,
    required this.targetColumnController,
    required this.featuresController,
    required this.datasetSource,
    required this.onDatasetSourceChanged,
    required this.onPrev,
    required this.onNext,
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
            _buildSectionHeader('02', 'DATASET DEFINITION'),
            const SizedBox(height: 32),
            _buildDatasetSourceSelector(),
            const SizedBox(height: 32),
            _buildLabel('DATASET NAME'),
            _buildTextField(datasetNameController, 'e.g., customer_data.csv'),
            const SizedBox(height: 16),
            _buildLabel('REQUIRED FEATURES (Comma separated)'),
            _buildTextField(featuresController, 'e.g., age, balance, tenure'),
            const SizedBox(height: 16),
            _buildLabel('TARGET COLUMN'),
            _buildTextField(targetColumnController, 'e.g., churn_status'),
            
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNeoButton(
                  text: '← Previous',
                  color: Colors.white,
                  textColor: Colors.black,
                  onPressed: onPrev,
                ),
                _buildNeoButton(
                  text: 'Proceed →',
                  color: const Color(0xFF4DB6AC),
                  textColor: Colors.white,
                  onPressed: onNext,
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
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDatasetSourceSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('DATASET SOURCE'),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => onDatasetSourceChanged('api'),
                child: Container(
                  height: 80,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: datasetSource == 'api' ? const Color(0xFFB2DFDB) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black87, width: 2),
                  ),
                  child: const Center(
                    child: Text('REQUEST FROM API', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.black87)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => onDatasetSourceChanged('manual'),
                child: Container(
                  height: 80,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: datasetSource == 'manual' ? const Color(0xFFB2DFDB) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black87, width: 2),
                  ),
                  child: const Center(
                    child: Text('MANUAL UPLOAD', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.black87)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
