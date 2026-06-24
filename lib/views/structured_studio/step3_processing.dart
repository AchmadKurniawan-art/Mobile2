import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';

class Step3Processing extends StatelessWidget {
  final String? uploadedFileName;
  final bool isUploading;
  final VoidCallback onUploadPressed;
  final bool datasetLoaded;
  final List<String> columns;
  final List<Map<String, dynamic>> headRows;
  final int numRows;
  final int numCols;
  final String? selectedTarget;
  final ValueChanged<String?> onTargetChanged;
  final Set<String> selectedFeatures;
  final ValueChanged<String> onFeatureToggled;
  final String missingValueStrategy;
  final ValueChanged<String?> onMissingValueStrategyChanged;
  final bool encodingEnabled;
  final ValueChanged<bool?> onEncodingChanged;
  final bool standardizationEnabled;
  final ValueChanged<bool?> onStandardizationChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step3Processing({
    super.key,
    required this.uploadedFileName,
    required this.isUploading,
    required this.onUploadPressed,
    required this.datasetLoaded,
    required this.columns,
    required this.headRows,
    required this.numRows,
    required this.numCols,
    required this.selectedTarget,
    required this.onTargetChanged,
    required this.selectedFeatures,
    required this.onFeatureToggled,
    required this.missingValueStrategy,
    required this.onMissingValueStrategyChanged,
    required this.encodingEnabled,
    required this.onEncodingChanged,
    required this.standardizationEnabled,
    required this.onStandardizationChanged,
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
            _buildSectionHeader('03', 'PROCESSING'),
            const SizedBox(height: 32),

            _buildLabel('UPLOAD DATASET'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onUploadPressed,
              child: DottedBorder(
                color: uploadedFileName != null ? Colors.green : Colors.black54,
                strokeWidth: 2,
                dashPattern: const [6, 4],
                borderType: BorderType.RRect,
                radius: const Radius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: isUploading
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: [
                            Icon(
                              uploadedFileName != null ? Icons.check_circle : Icons.upload_file,
                              size: 40,
                              color: uploadedFileName != null ? Colors.green : Colors.black87,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              uploadedFileName != null ? uploadedFileName! : 'Click to upload CSV dataset',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: uploadedFileName != null ? Colors.green : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            if (datasetLoaded) ...[
              const SizedBox(height: 48),
              _buildLabel('DATA PREVIEW'),
              _buildDataPreviewTable(),
              const SizedBox(height: 48),
              
              _buildLabel('TARGET COLUMN (VALUE TO PREDICT)'),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black87, width: 1.5),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedTarget,
                    hint: const Text('Select target column', style: TextStyle(fontWeight: FontWeight.bold)),
                    items: columns.map((col) => DropdownMenuItem(value: col, child: Text(col, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
                    onChanged: onTargetChanged,
                  ),
                ),
              ),

              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(child: _buildLabel('FEATURE SELECTION (INPUT VARIABLES)')),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFB2DFDB), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.black, width: 1.5)),
                    child: Text('$numRows Rows', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFB2DFDB), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.black, width: 1.5)),
                    child: Text('$numCols Columns', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: columns.where((c) => c != selectedTarget).map((col) {
                  final isSelected = selectedFeatures.contains(col);
                  return GestureDetector(
                    onTap: () => onFeatureToggled(col),
                    child: Container(
                      width: 250,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFB2DFDB) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black87, width: 1.5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(col.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          Icon(
                            isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                            color: isSelected ? Colors.black87 : Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 48),
              Container(
                width: double.infinity,
                height: 1,
                color: Colors.black12,
                margin: const EdgeInsets.only(bottom: 24),
              ),
              
              _buildLabel('PROCESSING DECISIONS'),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('MISSING VALUES'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black87, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: missingValueStrategy,
                              items: const [
                                DropdownMenuItem(value: 'drop', child: Text('Drop blank rows', style: TextStyle(fontWeight: FontWeight.bold))),
                                DropdownMenuItem(value: 'mean', child: Text('Fill with Mean', style: TextStyle(fontWeight: FontWeight.bold))),
                                DropdownMenuItem(value: 'median', child: Text('Fill with Median', style: TextStyle(fontWeight: FontWeight.bold))),
                              ],
                              onChanged: onMissingValueStrategyChanged,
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: _buildLabel('DUPLICATE STRATEGY')),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.black, width: 1)),
                              child: const Text('0 Duplicates', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black26, width: 1.5),
                          ),
                          child: const Text('Keep Duplicates', style: TextStyle(color: Colors.black38, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildCheckboxOption(
                title: 'Categorical Encoding',
                subtitle: 'Convert text to numerical vectors',
                value: encodingEnabled,
                onChanged: onEncodingChanged,
              ),
              const SizedBox(height: 16),
              _buildCheckboxOption(
                title: 'Apply Standardization',
                subtitle: 'Recommended for distance-based models',
                value: standardizationEnabled,
                onChanged: onStandardizationChanged,
              ),
            ],

            const SizedBox(height: 48),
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
                  onPressed: () {
                    if (uploadedFileName == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please upload a dataset first.'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    onNext();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataPreviewTable() {
    if (headRows.isEmpty || columns.isEmpty) return const SizedBox();
    
    final displayCols = columns.take(3).toList(); // Show max 3 columns to fit mobile width nicely

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black87, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black87, width: 1.5)),
              color: Color(0xFFF9F9F9),
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Row(
              children: displayCols.map((c) => Expanded(child: Text(c, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))).toList(),
            ),
          ),
          // Rows
          ...headRows.map((row) => Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black12)),
            ),
            child: Row(
              children: displayCols.map((c) => Expanded(
                child: Text(
                  '${row[c]}', 
                  style: const TextStyle(color: Colors.black54, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              )).toList(),
            ),
          )),
          // Tail Indicator
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black12)),
            ),
            child: const Text('... TAIL ...', style: TextStyle(color: Colors.black54, fontSize: 10, letterSpacing: 2)),
          ),
          // Since we only get 'head' from backend currently, we'll just show the tail indicator without actual tail data for now.
        ],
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

  Widget _buildCheckboxOption({required String title, required String subtitle, required bool value, required ValueChanged<bool?> onChanged}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black87, width: 1.5),
      ),
      child: CheckboxListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        value: value,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        activeColor: Colors.black87,
      ),
    );
  }
}
