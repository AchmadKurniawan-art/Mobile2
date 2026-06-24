import 'package:flutter/material.dart';

class Step4Preprocessing extends StatelessWidget {
  final TextEditingController resizeWController;
  final TextEditingController resizeHController;
  final String selectedColorspace;
  final ValueChanged<String?> onColorspaceChanged;
  final bool augFlipH;
  final ValueChanged<bool> onFlipHChanged;
  final bool augFlipV;
  final ValueChanged<bool> onFlipVChanged;
  final bool augRotate;
  final ValueChanged<bool> onRotateChanged;
  final bool augJitter;
  final ValueChanged<bool> onJitterChanged;
  final bool augShift;
  final ValueChanged<bool> onShiftChanged;
  final bool augCrop;
  final ValueChanged<bool> onCropChanged;
  final bool augNoise;
  final ValueChanged<bool> onNoiseChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const Step4Preprocessing({
    super.key,
    required this.resizeWController,
    required this.resizeHController,
    required this.selectedColorspace,
    required this.onColorspaceChanged,
    required this.augFlipH,
    required this.onFlipHChanged,
    required this.augFlipV,
    required this.onFlipVChanged,
    required this.augRotate,
    required this.onRotateChanged,
    required this.augJitter,
    required this.onJitterChanged,
    required this.augShift,
    required this.onShiftChanged,
    required this.augCrop,
    required this.onCropChanged,
    required this.augNoise,
    required this.onNoiseChanged,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.sizeOf(context).width > 800;

    Widget resizeAndColorBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('RESIZE DIMENSIONS'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('WIDTH', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38)),
                  const SizedBox(height: 4),
                  _buildNumberField(resizeWController),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('×', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('HEIGHT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38)),
                  const SizedBox(height: 4),
                  _buildNumberField(resizeHController),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildLabel('COLOR SPACE'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black87, width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedColorspace,
              isExpanded: true,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14),
              items: const [
                DropdownMenuItem(value: 'rgb', child: Text('RGB (Full Color)')),
                DropdownMenuItem(value: 'grayscale', child: Text('Grayscale (B&W)')),
              ],
              onChanged: onColorspaceChanged,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'RGB is better for color-sensitive features. Grayscale reduces compute load.',
          style: TextStyle(fontSize: 10, color: Colors.black38, fontWeight: FontWeight.bold),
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
            _buildSectionHeader('04', 'VISION PREPROCESSING'),
            const SizedBox(height: 32),

            isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: resizeAndColorBlock),
                      const SizedBox(width: 32),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.black87, width: 1.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF333333),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'PREPROCESSING INFO',
                                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Images will be resized to the specified dimensions before training. All pixel values are normalized to [0, 1] range.',
                                style: TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.bold, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : resizeAndColorBlock,

            const SizedBox(height: 32),
            _buildLabel('DATA AUGMENTATION'),
            const SizedBox(height: 12),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildAugToggle('Horizontal Flip', 'Mirrors images horizontally', augFlipH, onFlipHChanged),
                _buildAugToggle('Vertical Flip', 'Mirrors images vertically', augFlipV, onFlipVChanged),
                _buildAugToggle('Random Rotation', 'Randomly rotates images', augRotate, onRotateChanged),
                _buildAugToggle('Color Jitter', 'Varies brightness/contrast', augJitter, onJitterChanged),
                _buildAugToggle('Shift Hue', 'Alters the color palette', augShift, onShiftChanged),
                _buildAugToggle('Random Crop', 'Randomly zooms and crops', augCrop, onCropChanged),
                _buildAugToggle('Noise Injection', 'Adds random pixel noise', augNoise, onNoiseChanged),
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
                  child: _buildNeoButton(text: '← Previous', color: Colors.white, textColor: Colors.black, onPressed: onPrev),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNeoButton(text: 'Proceed →', color: const Color(0xFF4DB6AC), textColor: Colors.white, onPressed: onNext),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAugToggle(String title, String desc, bool value, ValueChanged<bool> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 170,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: value ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: value ? const Color(0xFF4DB6AC) : Colors.black54, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: value ? const Color(0xFF333333) : Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.black87, width: 2),
              ),
              alignment: Alignment.center,
              child: value ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                  Text(desc, style: const TextStyle(fontSize: 8, color: Colors.black38, fontWeight: FontWeight.bold)),
                ],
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
      keyboardType: TextInputType.number,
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
