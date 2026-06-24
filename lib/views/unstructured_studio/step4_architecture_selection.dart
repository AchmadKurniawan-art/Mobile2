import 'package:flutter/material.dart';

class Step4ArchitectureSelection extends StatelessWidget {
  final String selectedEmbedding;
  final String selectedAlgorithm;
  final Function(String) onAlgorithmSelected;

  final TextEditingController naiveBayesAlphaController;
  final TextEditingController svmCController;
  final TextEditingController logisticRegressionCController;
  final TextEditingController rfTreesController;
  final TextEditingController rfMaxDepthController;
  final TextEditingController neuralNetLayersController;

  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step4ArchitectureSelection({
    super.key,
    required this.selectedEmbedding,
    required this.selectedAlgorithm,
    required this.onAlgorithmSelected,
    required this.naiveBayesAlphaController,
    required this.svmCController,
    required this.logisticRegressionCController,
    required this.rfTreesController,
    required this.rfMaxDepthController,
    required this.neuralNetLayersController,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.sizeOf(context).width > 600;

    List<Map<String, String>> getAlgorithms() {
      if (selectedEmbedding == 'word2vec') {
        return [
          {'value': 'neural_net', 'label': 'Neural MLP Classifier'}
        ];
      } else {
        return [
          {'value': 'naive_bayes', 'label': 'Naive Bayes'},
          {'value': 'svm', 'label': 'Linear SVM'},
          {'value': 'logistic_regression', 'label': 'Logistic Regression'},
          {'value': 'random_forest', 'label': 'Random Forest'},
        ];
      }
    }

    final algorithms = getAlgorithms();
    
    // Ensure selected algorithm is valid for the current embedding
    String currentAlgorithm = selectedAlgorithm;
    if (!algorithms.any((e) => e['value'] == selectedAlgorithm)) {
      currentAlgorithm = algorithms.first['value']!;
      // Trigger update back to parent state asynchronously to prevent build-time setState warnings
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onAlgorithmSelected(currentAlgorithm);
      });
    }

    Widget algorithmSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('CLASSIFIER ARCHITECTURE'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black87, width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: currentAlgorithm,
              isExpanded: true,
              items: algorithms
                  .map((e) => DropdownMenuItem(value: e['value'], child: Text(e['label']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))))
                  .toList(),
              onChanged: (val) {
                if (val != null) onAlgorithmSelected(val);
              },
            ),
          ),
        ),
      ],
    );

    Widget paramsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('HYPERPARAMETERS'),
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black38, width: 1),
          ),
          child: _buildHyperparametersFields(currentAlgorithm),
        ),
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
            _buildSectionHeader('04', 'ARCHITECTURE SELECTION'),
            const SizedBox(height: 32),
            
            isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 1, child: algorithmSection),
                  const SizedBox(width: 32),
                  Expanded(flex: 1, child: paramsSection),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  algorithmSection,
                  const SizedBox(height: 32),
                  paramsSection,
                ],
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

  Widget _buildHyperparametersFields(String algorithm) {
    switch (algorithm) {
      case 'naive_bayes':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('ALPHA'),
            _buildTextField(naiveBayesAlphaController, 'e.g., 1.0'),
          ],
        );
      case 'svm':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('PENALTY C'),
            _buildTextField(svmCController, 'e.g., 1.0'),
          ],
        );
      case 'logistic_regression':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('INVERSE REG (C)'),
            _buildTextField(logisticRegressionCController, 'e.g., 1.0'),
          ],
        );
      case 'random_forest':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('TREES (N ESTIMATORS)'),
            _buildTextField(rfTreesController, 'e.g., 100'),
            const SizedBox(height: 12),
            _buildLabel('MAX DEPTH'),
            _buildTextField(rfMaxDepthController, 'e.g., 10'),
          ],
        );
      case 'neural_net':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('HIDDEN LAYERS'),
            _buildTextField(neuralNetLayersController, 'e.g., 100'),
          ],
        );
      default:
        return const SizedBox();
    }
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
}
