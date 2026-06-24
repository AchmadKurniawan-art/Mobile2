import 'package:flutter/material.dart';

class Step2DatasetDefinition extends StatelessWidget {
  final TextEditingController datasetNameController;
  final List<TextEditingController> classControllers;
  final String datasetSource;
  final ValueChanged<String> onDatasetSourceChanged;
  final VoidCallback onAddClass;
  final ValueChanged<int> onRemoveClass;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step2DatasetDefinition({
    super.key,
    required this.datasetNameController,
    required this.classControllers,
    required this.datasetSource,
    required this.onDatasetSourceChanged,
    required this.onAddClass,
    required this.onRemoveClass,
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
            _buildTextField(datasetNameController, 'e.g., MNIST Dataset V2'),
            const SizedBox(height: 24),

            _buildLabel('TARGET CLASSES / FEATURES'),
            const SizedBox(height: 8),
            ...List.generate(classControllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTextField(classControllers[index], 'Class Name (e.g. Cat)'),
                    ),
                    if (classControllers.length > 1) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => onRemoveClass(index),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade300, width: 1.5),
                          ),
                          child: Icon(Icons.close, size: 18, color: Colors.red.shade400),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onAddClass,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black54, width: 1.5, style: BorderStyle.solid),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 16, color: Colors.black87),
                    SizedBox(width: 8),
                    Text(
                      'Add Target Class',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 48),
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
                    text: 'Proceed →',
                    color: const Color(0xFF4DB6AC),
                    textColor: Colors.white,
                    onPressed: onNext,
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
          child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black87, letterSpacing: 1.2)),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black54, letterSpacing: 1.1)),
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
