import 'package:flutter/material.dart';

class Step5EngineExecution extends StatelessWidget {
  final TextEditingController epochsController;
  final TextEditingController batchSizeController;
  final TextEditingController lrController;
  final TextEditingController dropoutController;
  final String selectedArch;
  final String selectedPooling;
  final ValueChanged<String?> onPoolingChanged;
  final String selectedOptimizer;
  final ValueChanged<String?> onOptimizerChanged;
  final VoidCallback onPrev;
  final VoidCallback onExecute;

  const Step5EngineExecution({
    super.key,
    required this.epochsController,
    required this.batchSizeController,
    required this.lrController,
    required this.dropoutController,
    required this.selectedArch,
    required this.selectedPooling,
    required this.onPoolingChanged,
    required this.selectedOptimizer,
    required this.onOptimizerChanged,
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
            const SizedBox(height: 32),

            // Row 1: Architecture + Learning Rate + Dropout
            _buildLabel('MODEL ARCHITECTURE'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black87, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedArch,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14),
                  items: const [
                    DropdownMenuItem(value: 'custom_cnn', child: Text('Deep ConvNet (CNN)')),
                  ],
                  onChanged: (_) {},
                ),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('LEARNING RATE'),
                      const SizedBox(height: 8),
                      _buildNumberField(lrController),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('DROPOUT RATE'),
                      const SizedBox(height: 8),
                      _buildNumberField(dropoutController),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Row 2: Epochs + Batch Size + Pooling + Optimizer
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('EPOCHS'),
                      const SizedBox(height: 8),
                      _buildNumberField(epochsController),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('BATCH SIZE'),
                      const SizedBox(height: 8),
                      _buildNumberField(batchSizeController),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('POOLING TYPE'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black87, width: 1.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedPooling,
                            isExpanded: true,
                            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14),
                            items: const [
                              DropdownMenuItem(value: 'max', child: Text('Max Pooling')),
                              DropdownMenuItem(value: 'average', child: Text('Average Pooling')),
                            ],
                            onChanged: onPoolingChanged,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('OPTIMIZER'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black87, width: 1.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedOptimizer,
                            isExpanded: true,
                            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14),
                            items: const [
                              DropdownMenuItem(value: 'adam', child: Text('Adam')),
                              DropdownMenuItem(value: 'sgd', child: Text('SGD')),
                              DropdownMenuItem(value: 'rmsprop', child: Text('RMSProp')),
                            ],
                            onChanged: onOptimizerChanged,
                          ),
                        ),
                      ),
                    ],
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
                  flex: 2,
                  child: _buildNeoButton(
                    text: '← Previous',
                    color: Colors.white,
                    textColor: Colors.black,
                    onPressed: onPrev,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: _buildNeoButton(
                    text: 'Start Vision Training',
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
          decoration: const BoxDecoration(color: Color(0xFF333333), shape: BoxShape.circle),
          child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black87, letterSpacing: 1.2))),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black54, letterSpacing: 1.1));
  }

  Widget _buildNumberField(TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black87, width: 1.5)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black87, width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.black87, width: 2)),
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
          boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 3))],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, maxLines: 1, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
        ),
      ),
    );
  }
}
