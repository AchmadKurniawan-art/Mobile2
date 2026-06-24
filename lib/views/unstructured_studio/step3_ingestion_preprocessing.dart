import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';

class Step3IngestionPreprocessing extends StatelessWidget {
  final String? uploadedFileName;
  final bool isUploading;
  final VoidCallback onUploadPressed;
  final bool datasetLoaded;
  final List<String> columns;
  final String? selectedTextCol;
  final Function(String?) onTextColChanged;
  final String? selectedLabelCol;
  final Function(String?) onLabelColChanged;

  final bool cleanLower;
  final Function(bool?) onCleanLowerChanged;
  final bool cleanPunct;
  final Function(bool?) onCleanPunctChanged;
  final bool cleanHtml;
  final Function(bool?) onCleanHtmlChanged;
  final bool cleanStop;
  final Function(bool?) onCleanStopChanged;

  final String selectedEmbedding;
  final Function(String?) onEmbeddingChanged;

  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step3IngestionPreprocessing({
    super.key,
    required this.uploadedFileName,
    required this.isUploading,
    required this.onUploadPressed,
    required this.datasetLoaded,
    required this.columns,
    required this.selectedTextCol,
    required this.onTextColChanged,
    required this.selectedLabelCol,
    required this.onLabelColChanged,
    required this.cleanLower,
    required this.onCleanLowerChanged,
    required this.cleanPunct,
    required this.onCleanPunctChanged,
    required this.cleanHtml,
    required this.onCleanHtmlChanged,
    required this.cleanStop,
    required this.onCleanStopChanged,
    required this.selectedEmbedding,
    required this.onEmbeddingChanged,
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
            _buildSectionHeader('03', 'CORPUS INGESTION & PREPROCESSING'),
            const SizedBox(height: 32),

            _buildLabel('UPLOAD DATASET (.CSV, .TXT)'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: isUploading ? null : onUploadPressed,
              child: DottedBorder(
                color: uploadedFileName != null ? const Color(0xFF4EC9B0) : Colors.black54,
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
                              color: uploadedFileName != null ? const Color(0xFF4EC9B0) : Colors.black87,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              uploadedFileName != null ? uploadedFileName! : 'Click to Upload Corpus',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: uploadedFileName != null ? const Color(0xFF4EC9B0) : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            if (datasetLoaded) ...[
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('TEXT CONTENT COLUMN'),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: selectedTextCol,
                          items: columns,
                          onChanged: onTextColChanged,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('TARGET LABEL COLUMN'),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: selectedLabelCol,
                          items: columns,
                          onChanged: onLabelColChanged,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildLabel('CLEANSING PROTOCOLS'),
              const SizedBox(height: 8),
              _buildCheckboxItem('Lowercase Conversion', cleanLower, onCleanLowerChanged),
              const SizedBox(height: 8),
              _buildCheckboxItem('Strip Punctuation', cleanPunct, onCleanPunctChanged),
              const SizedBox(height: 8),
              _buildCheckboxItem('Remove HTML', cleanHtml, onCleanHtmlChanged),
              const SizedBox(height: 8),
              _buildCheckboxItem('Filter Stopwords', cleanStop, onCleanStopChanged),
              const SizedBox(height: 32),
              _buildLabel('VECTORIZATION ENGINE'),
              const SizedBox(height: 8),
              _buildEmbeddingDropdown(),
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
                    if (selectedTextCol == selectedLabelCol) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Text Content Column and Target Label Column cannot be the same.'), backgroundColor: Colors.red),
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

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    // Avoid value not in items crash
    String? currentVal = (value != null && items.contains(value)) ? value : (items.isNotEmpty ? items.first : null);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black87, width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentVal,
          isExpanded: true,
          items: items.map((col) => DropdownMenuItem(value: col, child: Text(col, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildEmbeddingDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black87, width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedEmbedding,
          isExpanded: true,
          items: const [
            DropdownMenuItem(value: 'tfidf', child: Text('TF-IDF (Statistical Frequency)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
            DropdownMenuItem(value: 'word2vec', child: Text('Neural Embeddings (Average Vector)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
          ],
          onChanged: onEmbeddingChanged,
        ),
      ),
    );
  }

  Widget _buildCheckboxItem(String label, bool value, Function(bool?) onChanged) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black87, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          Checkbox(
            value: value,
            activeColor: const Color(0xFF4DB6AC),
            onChanged: onChanged,
          ),
        ],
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
