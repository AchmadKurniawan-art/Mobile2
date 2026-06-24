import 'package:flutter/material.dart';

class Step1ProblemFraming extends StatelessWidget {
  final TextEditingController systemNameController;
  final TextEditingController inputDescController;
  final TextEditingController outcomeController;
  final String selectedProblemType;
  final Function(String) onProblemTypeSelected;
  final VoidCallback onNext;

  const Step1ProblemFraming({
    super.key,
    required this.systemNameController,
    required this.inputDescController,
    required this.outcomeController,
    required this.selectedProblemType,
    required this.onProblemTypeSelected,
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
            _buildSectionHeader('01', 'PROBLEM FRAMING'),
            const SizedBox(height: 32),
            _buildLabel('SELECT PROBLEM TYPE'),
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                Expanded(child: _buildProblemTypeCard('Classification', 'Predict discrete classes.')),
                const SizedBox(width: 8),
                Expanded(child: _buildProblemTypeCard('Regression', 'Predict continuous numbers.')),
              ],
            ),
            ),
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                Expanded(child: _buildProblemTypeCard('Clustering', 'Group similar data.')),
                const SizedBox(width: 8),
                const Expanded(child: SizedBox()), // Empty space to align
              ],
            ),
            ),
            const SizedBox(height: 24),
            _buildLabel('SYSTEM NAME'),
            _buildTextField(systemNameController, 'e.g., Customer Churn Predictor'),
            const SizedBox(height: 16),
            _buildLabel('INPUT DATA DESCRIPTION'),
            _buildTextField(inputDescController, 'e.g., Demographic & Transactional Data'),
            const SizedBox(height: 16),
            _buildLabel('PRIMARY OUTCOME'),
            _buildTextField(outcomeController, 'e.g., Probability of customer churn'),
            
            const SizedBox(height: 48),
            Align(
              alignment: Alignment.centerRight,
              child: _buildNeoButton(
                text: 'Proceed →',
                color: const Color(0xFF4DB6AC),
                textColor: Colors.white,
                onPressed: onNext,
              ),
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

  Widget _buildProblemTypeCard(String title, String desc) {
    bool isSelected = selectedProblemType == title;
    return GestureDetector(
      onTap: () => onProblemTypeSelected(title),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB2DFDB) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black, width: 1.5),
          boxShadow: isSelected
              ? const [BoxShadow(color: Colors.black, offset: Offset(2, 2))]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
            ),
            const SizedBox(height: 4),
            Text(
              desc,
              style: const TextStyle(color: Colors.black54, fontSize: 9, fontWeight: FontWeight.bold),
            ),
          ],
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
}
