import 'package:flutter/material.dart';

class Step3DataIngestion extends StatelessWidget {
  final String? uploadedFileName;
  final bool isUploading;
  final VoidCallback onUploadPressed;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step3DataIngestion({
    super.key,
    required this.uploadedFileName,
    required this.isUploading,
    required this.onUploadPressed,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.sizeOf(context).width > 800;

    Widget formContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('UPLOAD IMAGE ARCHIVE (.ZIP)'),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: isUploading ? null : onUploadPressed,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
            decoration: BoxDecoration(
              color: uploadedFileName != null ? const Color(0xFFE8F5E9) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: uploadedFileName != null ? const Color(0xFF4DB6AC) : Colors.black54,
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                if (isUploading)
                  const CircularProgressIndicator(color: Colors.black)
                else if (uploadedFileName != null) ...[
                  const Icon(Icons.check_circle, size: 40, color: Color(0xFF4DB6AC)),
                  const SizedBox(height: 12),
                  Text(
                    uploadedFileName!,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.black87),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap to replace',
                    style: TextStyle(color: Colors.black38, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ] else ...[
                  const Icon(Icons.image_outlined, size: 40, color: Colors.black54),
                  const SizedBox(height: 12),
                  const Text(
                    'Click to Upload ZIP',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Upload a ZIP archive containing subfolders for each class',
                    style: TextStyle(color: Colors.black38, fontSize: 11, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),

        if (uploadedFileName != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F6F3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black45, width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Color(0xFF4DB6AC), shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Archive Verified: Ready for processing',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    Widget instructionContent = const SizedBox.shrink();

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
            _buildSectionHeader('03', 'DATA INGESTION'),
            const SizedBox(height: 32),

            isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: formContent),
                      const SizedBox(width: 32),
                      Expanded(child: instructionContent),
                    ],
                  )
                : Column(
                    children: [
                      formContent,
                      const SizedBox(height: 24),
                      instructionContent,
                    ],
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
