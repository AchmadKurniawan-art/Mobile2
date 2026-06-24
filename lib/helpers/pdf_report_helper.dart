import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/project_detail_model.dart';

class PdfReportHelper {
  static Future<void> generateAndPrintRunReport({
    required RunModel run,
    required SystemModel system,
  }) async {
    final pdf = pw.Document();
    final metrics = run.metrics;
    final hp = run.hyperparameters;

    // Extract data from metrics
    final confusionMatrix = metrics['confusion_matrix'] as List?;
    final cmLabels = (metrics['cm_labels'] as List?)?.map((e) => e.toString()).toList();
    final systemSpecs = metrics['system_specs'] as Map<String, dynamic>?;
    final telemetry = metrics['training_telemetry'] as Map<String, dynamic>?;

    // Extract hyperparameters
    final arch = hp['arch'] ?? run.algorithm;
    final epochs = hp['cv_epochs'] ?? hp['epochs'] ?? hp['n_estimators'] ?? '';
    final batchSize = hp['cv_batch'] ?? hp['batch_size'] ?? '';
    final hpLr = hp['hp_lr'] ?? hp['learning_rate'] ?? '';
    final hpDropout = hp['hp_dropout'] ?? hp['dropout'] ?? '';
    final hpPooling = hp['hp_pooling'] ?? hp['pooling'] ?? '';
    final hpOptimizer = hp['hp_optimizer'] ?? hp['optimizer'] ?? '';

    // Extract system config from hyperparameters
    final problem = hp['problem'] ?? system.problemType;
    final resizeW = hp['resize_w'] ?? hp['cv_resize_w'] ?? '';
    final resizeH = hp['resize_h'] ?? hp['cv_resize_h'] ?? '';
    final colorspace = hp['colorspace'] ?? hp['cv_colorspace'] ?? '';
    final augmentation = hp['augmentation'] as Map<String, dynamic>?;
    final systemId = hp['system_id'] ?? system.id;

    // Colors
    final headerColor = PdfColor.fromHex('#2D2D2D');
    final accentGreen = PdfColor.fromHex('#4CAF50');
    final accentPurple = PdfColor.fromHex('#7C4DFF');
    final accentRed = PdfColor.fromHex('#E53935');
    final borderGray = PdfColor.fromHex('#E0E0E0');
    final textDark = PdfColor.fromHex('#333333');
    final textMuted = PdfColor.fromHex('#757575');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _buildPageHeader(run, system, headerColor, accentGreen),
        footer: (context) => _buildPageFooter(context, textMuted),
        build: (context) => [
          // ─── RUN INFO HEADER ───
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: borderGray, width: 1),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('RUN #${run.runNumber}',
                    style: pw.TextStyle(color: accentGreen, fontWeight: pw.FontWeight.bold, fontSize: 11)),
                pw.SizedBox(height: 4),
                pw.Text(run.algorithm,
                    style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: textDark)),
                pw.SizedBox(height: 16),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          _labelValue('DATASET CONTEXT', '${system.modality} - ${system.datasetName}', textMuted, textDark),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          _labelValue('TRAINING DATE', run.createdAt, textMuted, textDark),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // ─── HYPERPARAMETERS & SYSTEM CONFIG ───
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderGray, width: 1),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('MODEL HYPERPARAMETERS',
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: textMuted)),
                      pw.SizedBox(height: 12),
                      _tableRow('Arch', '$arch', textDark),
                      _tableRow('Epochs', '$epochs', textDark),
                      _tableRow('Batch Size', '$batchSize', textDark),
                      _tableRow('Hp Lr', '$hpLr', textDark),
                      _tableRow('Hp Dropout', '$hpDropout', textDark),
                      _tableRow('Hp Pooling', '$hpPooling', textDark),
                      _tableRow('Hp Optimizer', '$hpOptimizer', textDark),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderGray, width: 1),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('SYSTEM CONFIGURATION',
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: textMuted)),
                      pw.SizedBox(height: 12),
                      _tableRow('Problem', '$problem', textDark),
                      _tableRow('Resize W', '$resizeW', textDark),
                      _tableRow('Resize H', '$resizeH', textDark),
                      _tableRow('Colorspace', '$colorspace', textDark),
                      if (augmentation != null) ...[
                        pw.SizedBox(height: 8),
                        pw.Text('Augmentation', style: pw.TextStyle(fontSize: 10, color: textMuted)),
                        pw.SizedBox(height: 4),
                        ...augmentation.entries.map((e) => pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
                          child: pw.Row(
                            children: [
                              pw.Container(width: 4, height: 4, decoration: pw.BoxDecoration(
                                color: accentPurple, shape: pw.BoxShape.circle)),
                              pw.SizedBox(width: 6),
                              pw.Expanded(child: pw.Text(e.key, style: pw.TextStyle(fontSize: 9, color: textDark))),
                              pw.Text('${e.value}',
                                  style: pw.TextStyle(fontSize: 9, color: e.value == true ? accentGreen : textMuted,
                                      fontWeight: pw.FontWeight.bold)),
                            ],
                          ),
                        )),
                      ],
                      pw.SizedBox(height: 8),
                      _tableRow('System Id', '$systemId', textDark),
                    ],
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),

          // ─── CONFUSION MATRIX ───
          if (confusionMatrix != null && cmLabels != null) ...[
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderGray, width: 1),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  pw.Text('CONFUSION MATRIX',
                      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: textMuted)),
                  pw.SizedBox(height: 16),
                  _buildConfusionMatrix(confusionMatrix, cmLabels, textDark, accentGreen, accentRed, textMuted, borderGray),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
          ],

          // ─── FORMULA & CALCULATION ───
          if (metrics['accuracy'] != null || metrics['precision'] != null || metrics['recall'] != null) ...[
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderGray, width: 1),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    children: [
                      pw.Container(width: 8, height: 8, decoration: pw.BoxDecoration(
                        color: accentPurple, shape: pw.BoxShape.circle)),
                      pw.SizedBox(width: 8),
                      pw.Text('FORMULA & CALCULATION',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: textDark)),
                    ],
                  ),
                  pw.SizedBox(height: 16),
                  _buildMetricFormulas(metrics, confusionMatrix, cmLabels, accentPurple, textDark, textMuted, borderGray),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
          ],

          // ─── EVALUATION METRICS ───
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: borderGray, width: 1),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              children: [
                pw.Text('EVALUATION METRICS',
                    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: textMuted)),
                pw.SizedBox(height: 16),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    if (metrics['accuracy'] != null)
                      _buildMetricBox('${metrics['accuracy']}', 'ACCURACY', accentPurple, borderGray, textDark),
                    if (metrics['val_accuracy'] != null) ...[
                      pw.SizedBox(width: 16),
                      _buildMetricBox('${metrics['val_accuracy']}', 'VAL ACCURACY', accentPurple, borderGray, textDark),
                    ],
                    if (metrics['precision'] != null) ...[
                      pw.SizedBox(width: 16),
                      _buildMetricBox('${metrics['precision']}', 'PRECISION', accentGreen, borderGray, textDark),
                    ],
                    if (metrics['recall'] != null) ...[
                      pw.SizedBox(width: 16),
                      _buildMetricBox('${metrics['recall']}', 'RECALL', accentGreen, borderGray, textDark),
                    ],
                    // Regression metrics
                    if (metrics['mae'] != null) ...[
                      pw.SizedBox(width: 16),
                      _buildMetricBox('${metrics['mae']}', 'MAE', accentPurple, borderGray, textDark),
                    ],
                    if (metrics['mse'] != null) ...[
                      pw.SizedBox(width: 16),
                      _buildMetricBox('${metrics['mse']}', 'MSE', accentPurple, borderGray, textDark),
                    ],
                    if (metrics['r_squared'] != null) ...[
                      pw.SizedBox(width: 16),
                      _buildMetricBox('${metrics['r_squared']}', 'R²', accentGreen, borderGray, textDark),
                    ],
                    // Clustering metrics
                    if (metrics['silhouette_score'] != null) ...[
                      pw.SizedBox(width: 16),
                      _buildMetricBox('${metrics['silhouette_score']}', 'SILHOUETTE', accentPurple, borderGray, textDark),
                    ],
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // ─── TRAINING TELEMETRY ───
          if (telemetry != null) ...[
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderGray, width: 1),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  pw.Text('TRAINING TELEMETRY & PROFILING',
                      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: textMuted)),
                  pw.SizedBox(height: 16),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Container(
                          padding: const pw.EdgeInsets.all(12),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColor.fromHex('#EF9A9A'), width: 1),
                            borderRadius: pw.BorderRadius.circular(8),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('COMPUTE & STORAGE',
                                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: accentRed)),
                              pw.SizedBox(height: 10),
                              _tableRow('CPU Util', '${telemetry['avg_cpu_util'] ?? 'N/A'}', textDark),
                              _tableRow('Peak RAM', '${telemetry['peak_ram_util'] ?? 'N/A'}', textDark),
                              _tableRow('Disk Read', '${telemetry['avg_disk_read_mb_s'] ?? 'N/A'}', textDark),
                              if (telemetry['has_gpu'] == true) ...[
                                _tableRow('GPU Util', '${telemetry['avg_gpu_util'] ?? 'N/A'}', textDark),
                                _tableRow('GPU VRAM', '${telemetry['peak_gpu_vram_mb'] ?? 'N/A'}', textDark),
                              ],
                            ],
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: pw.Container(
                          padding: const pw.EdgeInsets.all(12),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColor.fromHex('#A5D6A7'), width: 1),
                            borderRadius: pw.BorderRadius.circular(8),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('TIME EFFICIENCY',
                                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: accentGreen)),
                              pw.SizedBox(height: 10),
                              _tableRow('Epoch Time', '${telemetry['epoch_time_s'] ?? 'N/A'}', textDark),
                              _tableRow('Step Time', '${telemetry['step_time_ms'] ?? 'N/A'}', textDark),
                              _tableRow('Throughput', '${telemetry['throughput_sps'] ?? 'N/A'}', textDark),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
          ],

          // ─── HARDWARE & INFERENCE ───
          if (systemSpecs != null) ...[
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderGray, width: 1),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  pw.Text('HARDWARE PROFILE & INFERENCE PERFORMANCE',
                      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: textMuted)),
                  pw.SizedBox(height: 16),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Container(
                          padding: const pw.EdgeInsets.all(12),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColor.fromHex('#90CAF9'), width: 1),
                            borderRadius: pw.BorderRadius.circular(8),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('HARDWARE DETAILS',
                                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold,
                                      color: PdfColor.fromHex('#1565C0'))),
                              pw.SizedBox(height: 10),
                              _tableRow('OS', '${systemSpecs['os'] ?? 'N/A'}', textDark),
                              _tableRow('CPU', '${systemSpecs['cpu'] ?? 'N/A'}', textDark),
                              _tableRow('RAM', '${systemSpecs['ram'] ?? 'N/A'}', textDark),
                            ],
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: pw.Container(
                          padding: const pw.EdgeInsets.all(12),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColor.fromHex('#EF9A9A'), width: 1),
                            borderRadius: pw.BorderRadius.circular(8),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('INFERENCE USAGE',
                                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: accentRed)),
                              pw.SizedBox(height: 10),
                              _tableRow('Latency', '${systemSpecs['latency'] ?? 'N/A'}', textDark),
                              _tableRow('CPU Usage', '${systemSpecs['cpu_usage'] ?? 'N/A'}', textDark),
                              _tableRow('RAM Usage', '${systemSpecs['ram_usage'] ?? 'N/A'}', textDark),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Run_${run.runNumber}_${run.algorithm}_Report',
    );
  }

  // ─── Helper Widgets ───

  static pw.Widget _buildPageHeader(RunModel run, SystemModel system, PdfColor headerColor, PdfColor accentGreen) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      padding: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Intelligence Creation',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: headerColor)),
              pw.SizedBox(height: 2),
              pw.Text('Training Report — ${system.name}',
                  style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
            ],
          ),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: pw.BoxDecoration(
              color: accentGreen,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text('Run #${run.runNumber}',
                style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9)),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPageFooter(pw.Context context, PdfColor textMuted) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Generated by Intelligence Creation', style: pw.TextStyle(fontSize: 8, color: textMuted)),
          pw.Text('Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(fontSize: 8, color: textMuted)),
        ],
      ),
    );
  }

  static pw.Widget _labelValue(String label, String value, PdfColor labelColor, PdfColor valueColor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: labelColor)),
        pw.SizedBox(height: 4),
        pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: valueColor)),
      ],
    );
  }

  static pw.Widget _tableRow(String label, String value, PdfColor textColor) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        children: [
          pw.Expanded(flex: 2, child: pw.Text(label, style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700))),
          pw.Expanded(flex: 3, child: pw.Text(value,
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: textColor))),
        ],
      ),
    );
  }

  static pw.Widget _buildMetricBox(String value, String label, PdfColor accentColor, PdfColor borderColor, PdfColor textColor) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: borderColor, width: 1),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: accentColor)),
          pw.SizedBox(height: 4),
          pw.Text(label, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
        ],
      ),
    );
  }

  static pw.Widget _buildConfusionMatrix(
      List confusionMatrix, List<String> labels,
      PdfColor textDark, PdfColor accentGreen, PdfColor accentRed, PdfColor textMuted, PdfColor borderColor) {
    final int size = labels.length;

    // Build confusion matrix labels
    List<String> cellTypes = [];
    if (size == 2) {
      cellTypes = ['TRUE NEGATIVE (TN)', 'FALSE POSITIVE (FP)', 'FALSE NEGATIVE (FN)', 'TRUE POSITIVE (TP)'];
    }

    return pw.Column(
      children: [
        // Header row with "PREDICTED" labels
        pw.Row(
          children: [
            pw.SizedBox(width: 80), // Empty corner for ACTUAL label area
            pw.SizedBox(width: 40), // Spacer for actual labels
            ...labels.map((label) => pw.Expanded(
              child: pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 6),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#2D2D2D'),
                ),
                child: pw.Center(
                  child: pw.Text(label,
                      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: accentGreen)),
                ),
              ),
            )),
          ],
        ),
        // "PREDICTED" label above columns
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          child: pw.Row(
            children: [
              pw.SizedBox(width: 120),
              pw.Expanded(
                child: pw.Center(
                  child: pw.Text('PREDICTED',
                      style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: textDark)),
                ),
              ),
            ],
          ),
        ),
        // Data rows
        ...List.generate(size, (rowIdx) {
          return pw.Row(
            children: [
              // ACTUAL label column
              if (rowIdx == 0)
                pw.Container(
                  width: 80,
                  height: 50.0 * size,
                  alignment: pw.Alignment.center,
                  child: pw.Transform.rotateBox(
                    angle: -1.5708, // -90 degrees
                    child: pw.Text('ACTUAL',
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: textDark)),
                  ),
                )
              else
                pw.SizedBox(width: 80),
              // Row label
              pw.Container(
                width: 40,
                height: 50,
                alignment: pw.Alignment.center,
                child: pw.Text(labels[rowIdx],
                    style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: accentGreen)),
              ),
              // Cell values
              ...List.generate(size, (colIdx) {
                final value = confusionMatrix[rowIdx][colIdx];
                String cellLabel = '';
                if (size == 2) {
                  cellLabel = cellTypes[rowIdx * 2 + colIdx];
                }
                return pw.Expanded(
                  child: pw.Container(
                    height: 50,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: borderColor, width: 0.5),
                    ),
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      children: [
                        if (cellLabel.isNotEmpty)
                          pw.Text(cellLabel,
                              style: pw.TextStyle(fontSize: 6, fontWeight: pw.FontWeight.bold, color: textMuted)),
                        pw.SizedBox(height: 2),
                        pw.Text('$value',
                            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: textDark)),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _buildMetricFormulas(
      Map<String, dynamic> metrics, List? cm, List<String>? cmLabels,
      PdfColor accentPurple, PdfColor textDark, PdfColor textMuted, PdfColor borderColor) {
    List<pw.Widget> formulaCards = [];

    // For binary classification with confusion matrix
    if (cm != null && cm.length == 2) {
      final tn = cm[0][0];
      final fp = cm[0][1];
      final fn = cm[1][0];
      final tp = cm[1][1];
      final total = tn + fp + fn + tp;

      if (metrics['accuracy'] != null) {
        formulaCards.add(_formulaCard(
          'Accuracy', '(TP + TN) / Total Data',
          '($tp + $tn) / $total', '= ${metrics['accuracy']}',
          accentPurple, textDark, textMuted, borderColor,
        ));
      }
      if (metrics['precision'] != null) {
        formulaCards.add(_formulaCard(
          'Precision', 'TP / (TP + FP)',
          '$tp / ($tp + $fp)', '= ${metrics['precision']}',
          accentPurple, textDark, textMuted, borderColor,
        ));
      }
      if (metrics['recall'] != null) {
        formulaCards.add(_formulaCard(
          'Recall (Sensitivity)', 'TP / (TP + FN)',
          '$tp / ($tp + $fn)', '= ${metrics['recall']}',
          accentPurple, textDark, textMuted, borderColor,
        ));
      }
    } else {
      // Non-binary: just show the metric values without formula breakdowns
      if (metrics['accuracy'] != null) {
        formulaCards.add(_formulaCard(
          'Accuracy', '(Correct Predictions) / Total',
          '', '= ${metrics['accuracy']}',
          accentPurple, textDark, textMuted, borderColor,
        ));
      }
      if (metrics['precision'] != null) {
        formulaCards.add(_formulaCard(
          'Precision', 'Weighted Average',
          '', '= ${metrics['precision']}',
          accentPurple, textDark, textMuted, borderColor,
        ));
      }
      if (metrics['recall'] != null) {
        formulaCards.add(_formulaCard(
          'Recall', 'Weighted Average',
          '', '= ${metrics['recall']}',
          accentPurple, textDark, textMuted, borderColor,
        ));
      }
    }

    // Regression metrics
    if (metrics['mae'] != null) {
      formulaCards.add(_formulaCard(
        'Mean Absolute Error', 'Σ|yᵢ - ŷᵢ| / n',
        '', '= ${metrics['mae']}',
        accentPurple, textDark, textMuted, borderColor,
      ));
    }
    if (metrics['r_squared'] != null) {
      formulaCards.add(_formulaCard(
        'R² Score', '1 - (SS_res / SS_tot)',
        '', '= ${metrics['r_squared']}',
        accentPurple, textDark, textMuted, borderColor,
      ));
    }

    if (formulaCards.isEmpty) return pw.SizedBox();

    // Layout in pairs
    List<pw.Widget> rows = [];
    for (int i = 0; i < formulaCards.length; i += 2) {
      if (i + 1 < formulaCards.length) {
        rows.add(pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: formulaCards[i]),
            pw.SizedBox(width: 12),
            pw.Expanded(child: formulaCards[i + 1]),
          ],
        ));
      } else {
        rows.add(pw.Row(
          children: [
            pw.Expanded(child: formulaCards[i]),
            pw.SizedBox(width: 12),
            pw.Expanded(child: pw.SizedBox()),
          ],
        ));
      }
      if (i + 2 < formulaCards.length) rows.add(pw.SizedBox(height: 8));
    }

    return pw.Column(children: rows);
  }

  static pw.Widget _formulaCard(
      String title, String formula, String calculation, String result,
      PdfColor accentColor, PdfColor textDark, PdfColor textMuted, PdfColor borderColor) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: borderColor, width: 1),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: textDark)),
          pw.SizedBox(height: 2),
          pw.Text(formula, style: pw.TextStyle(fontSize: 9, color: textMuted)),
          if (calculation.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Container(height: 1, color: borderColor),
            pw.SizedBox(height: 4),
            pw.Text(calculation, style: pw.TextStyle(fontSize: 9, color: textMuted)),
          ],
          pw.SizedBox(height: 4),
          pw.Text(result, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: accentColor)),
        ],
      ),
    );
  }
}
