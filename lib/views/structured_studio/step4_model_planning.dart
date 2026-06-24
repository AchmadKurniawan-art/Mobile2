import 'package:flutter/material.dart';

class Step4ModelPlanning extends StatelessWidget {
  final String problemType;
  final String selectedAlgorithm;
  final Function(String) onAlgorithmSelected;
  final TextEditingController regCController;
  final TextEditingController maxIterController;
  final String penalty;
  final Function(String) onPenaltySelected;
  final String solver;
  final Function(String) onSolverSelected;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step4ModelPlanning({
    super.key,
    required this.problemType,
    required this.selectedAlgorithm,
    required this.onAlgorithmSelected,
    required this.regCController,
    required this.maxIterController,
    required this.penalty,
    required this.onPenaltySelected,
    required this.solver,
    required this.onSolverSelected,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.sizeOf(context).width > 600;

    List<String> getAlgorithms() {
      switch (problemType.toLowerCase()) {
        case 'regression':
          return ['Linear Regression', 'Random Forest Regressor', 'XGBoost Regressor'];
        case 'clustering':
          return ['K-Means'];
        case 'classification':
        default:
          return ['Logistic Regression', 'Decision Tree', 'Random Forest', 'XGBoost'];
      }
    }

    final algorithms = getAlgorithms();
    final currentAlgorithm = algorithms.contains(selectedAlgorithm) ? selectedAlgorithm : algorithms.first;

    Widget algorithmSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('SELECT ALGORITHM'),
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
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                if (val != null) onAlgorithmSelected(val);
              },
            ),
          ),
        ),
      ],
    );

    // Only show hyperparameter tuning for Logistic Regression to keep things clean and prevent invalid arguments
    bool showParams = currentAlgorithm == 'Logistic Regression';

    Widget paramsSection = showParams
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('CONFIGURE PARAMETERS'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
              isDesktop 
              ? Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('REGULARIZATION (C)'),
                          _buildTextField(regCController, '1'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('MAX ITERATIONS'),
                          _buildTextField(maxIterController, '100'),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('REGULARIZATION (C)'),
                        _buildTextField(regCController, '1'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('MAX ITERATIONS'),
                        _buildTextField(maxIterController, '100'),
                      ],
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              isDesktop
              ? Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('PENALTY'),
                          _buildDropdown(penalty, ['l1', 'l2', 'elasticnet', 'none'], onPenaltySelected),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('SOLVER'),
                          _buildDropdown(solver, ['lbfgs', 'liblinear', 'newton-cg', 'sag'], onSolverSelected),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('PENALTY'),
                        _buildDropdown(penalty, ['l1', 'l2', 'elasticnet', 'none'], onPenaltySelected),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('SOLVER'),
                        _buildDropdown(solver, ['lbfgs', 'liblinear', 'newton-cg', 'sag'], onSolverSelected),
                      ],
                    ),
                  ],
                ),
                  ],
                ),
              ),
            ],
          )
        : const SizedBox();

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
            _buildSectionHeader('04', 'MODEL PLANNING'),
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

  Widget _buildDropdown(String value, List<String> items, Function(String) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black87, width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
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
