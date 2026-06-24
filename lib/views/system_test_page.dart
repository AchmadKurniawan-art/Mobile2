import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import '../models/project_detail_model.dart';
import '../helpers/api_config.dart';
import '../helpers/pdf_report_helper.dart';
import 'refine_system_page.dart';
import 'package:provider/provider.dart';
import '../viewmodels/project_viewmodel.dart';

class SystemTestPage extends StatefulWidget {
  final SystemModel system;
  final String projectId;

  const SystemTestPage({
    super.key,
    required this.system,
    required this.projectId,
  });

  @override
  State<SystemTestPage> createState() => _SystemTestPageState();
}

class _SystemTestPageState extends State<SystemTestPage> {
  // Input controllers for each feature column
  final Map<String, TextEditingController> _controllers = {};
  // Selected dropdown values for categorical features
  final Map<String, String> _dropdownValues = {};

  // Prediction state
  bool _isLoading = false;
  String? _predictionResult;
  String? _predictionLabel;
  String? _confidenceResult;
  bool _showResult = false;

  // Active run number for testing
  int _activeRunNumber = 1;

  // Image picking for Vision
  File? _selectedImage;
  Uint8List? _webImageBytes;
  String? _selectedImageName;
  final ImagePicker _picker = ImagePicker();

  // NLP testing
  final TextEditingController _nlpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeInputs();
    // Set active run to latest (first run in the list, since sorted desc)
    if (widget.system.runs.isNotEmpty) {
      _activeRunNumber = widget.system.runs.first.runNumber;
    }
  }

  void _initializeInputs() {
    final features = widget.system.requiredFeatures;
    final encMappings = widget.system.encMappings;

    for (final col in features) {
      if (encMappings.containsKey(col) && encMappings[col] is List && (encMappings[col] as List).isNotEmpty) {
        // Categorical — set default to first value
        final options = (encMappings[col] as List).map((e) => e.toString()).toList();
        _dropdownValues[col] = options.first;
      } else {
        // Numeric — create text controller
        _controllers[col] = TextEditingController();
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _nlpController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _selectedImageName = pickedFile.name;
          _showResult = false;
          _predictionResult = null;
          _confidenceResult = null;
        });
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webImageBytes = bytes;
          });
        } else {
          setState(() {
            _selectedImage = File(pickedFile.path);
          });
        }
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  Future<void> _executeInference() async {
    setState(() {
      _isLoading = true;
      _showResult = false;
    });

    try {
      final modality = widget.system.modality.toLowerCase();
      String endpoint;
      final Map<String, String> body = {};

      body['system_id'] = widget.system.id.toString();
      body['run_number'] = _activeRunNumber.toString();

      if (modality == 'structured' || modality == 'tabular') {
        endpoint = '${ApiConfig.mlBaseUrl}/predict/';
        for (final col in widget.system.requiredFeatures) {
          if (_dropdownValues.containsKey(col)) {
            body['feature_$col'] = _dropdownValues[col]!;
          } else if (_controllers.containsKey(col)) {
            body['feature_$col'] = _controllers[col]!.text.isEmpty ? '0' : _controllers[col]!.text;
          }
        }
      } else if (modality == 'nlp' || modality == 'unstructured') {
        endpoint = '${ApiConfig.mlBaseUrl}/predict/';
        body['nlp_text'] = _nlpController.text.trim();
      } else {
        // Vision Inference using MultipartRequest
        if (_selectedImage == null && _webImageBytes == null) {
          _showError('Please select an image first');
          setState(() { _isLoading = false; });
          return;
        }

        endpoint = '${ApiConfig.mlBaseUrl}/predict_vision/';
        var request = http.MultipartRequest('POST', Uri.parse(endpoint));
        request.fields['system_id'] = widget.system.id.toString();
        request.fields['run_number'] = _activeRunNumber.toString();
        request.fields['cv_problem'] = widget.system.problemType;

        if (kIsWeb && _webImageBytes != null) {
          request.files.add(http.MultipartFile.fromBytes('test_image', _webImageBytes!, filename: _selectedImageName ?? 'image.jpg'));
        } else if (_selectedImage != null) {
          request.files.add(await http.MultipartFile.fromPath('test_image', _selectedImage!.path));
        }

        final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
        final response = await http.Response.fromStream(streamedResponse);
        final res = json.decode(response.body);

        if (res['status'] == 'success') {
          setState(() {
            _predictionResult = res['prediction']?.toString() ?? 'N/A';
            _predictionLabel = 'Predicted ${widget.system.targetColumn.isNotEmpty ? widget.system.targetColumn : 'Label'}';
            if (res['confidence'] != null) {
               _confidenceResult = res['confidence'].toString();
            }
            _showResult = true;
          });
        } else {
          _showError(res['message'] ?? 'Inference failed');
        }
        setState(() { _isLoading = false; });
        return;
      }

      final response = await http.post(
        Uri.parse(endpoint),
        body: body,
      ).timeout(const Duration(seconds: 30));

      final res = json.decode(response.body);

      if (res['status'] == 'success') {
        setState(() {
          _predictionResult = res['prediction']?.toString() ?? 'N/A';
          _predictionLabel = 'Predicted ${res['target_col'] ?? 'Outcome'}';
          _confidenceResult = res['confidence']?.toString();
          _showResult = true;
        });
      } else {
        _showError(res['message'] ?? 'Inference failed');
      }
    } catch (e) {
      _showError('Network error: Could not connect to the Intelligence Engine.\n$e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _resetTest() {
    setState(() {
      _showResult = false;
      _predictionResult = null;
      _predictionLabel = null;
      _confidenceResult = null;
      _nlpController.clear();
      for (final c in _controllers.values) {
        c.clear();
      }
      for (final col in _dropdownValues.keys) {
        final options = (widget.system.encMappings[col] as List).map((e) => e.toString()).toList();
        _dropdownValues[col] = options.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFFF0ED), Color(0xFFFDFCEB)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Row(
                  children: [
                    Image.asset('assets/logo.png', width: 28, height: 28, errorBuilder: (context, error, stackTrace) => const Icon(Icons.hub, color: Color(0xFFE91E63), size: 28)),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Intelligence Creation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    _buildNeoButton(
                      text: '← Back to Project',
                      color: Colors.white,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Section
                      Text(
                        widget.system.name,
                        style: GoogleFonts.montserrat(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF333333),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.system.modality.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () async {
                              bool confirm = await showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete System', style: TextStyle(fontWeight: FontWeight.bold)),
                                  content: const Text('Are you sure you want to delete this system? This action cannot be undone.'),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: const BorderSide(color: Colors.black, width: 2),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ) ?? false;

                              if (confirm && context.mounted) {
                                final vm = Provider.of<ProjectViewModel>(context, listen: false);
                                bool success = await vm.deleteSystem(widget.system.id);
                                if (success && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('System deleted successfully')));
                                  Navigator.pop(context); // Go back to project detail
                                } else if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                    content: Text('Gagal menghapus system. Pastikan server terhubung dan coba lagi.'),
                                    backgroundColor: Colors.red,
                                  ));
                                }
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B6B),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.black, width: 1.2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.delete_outline, color: Colors.white, size: 16),
                                  SizedBox(width: 6),
                                  Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // Responsive Layout for Cards
                      LayoutBuilder(
                        builder: (context, constraints) {
                          bool isWide = constraints.maxWidth > 800;
                          if (isWide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    children: [
                                      _buildConfigurationCard(),
                                      const SizedBox(height: 24),
                                      _buildTrainingHistoryCard(context),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  flex: 1,
                                  child: _buildLiveTestingCard(),
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildConfigurationCard(),
                                const SizedBox(height: 24),
                                _buildTrainingHistoryCard(context),
                                const SizedBox(height: 24),
                                _buildLiveTestingCard(),
                              ],
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfigurationCard() {
    return _buildNeoCard(
      title: 'SYSTEM CONFIGURATION',
      icon: Icons.settings_input_component,
      accentColor: const Color(0xFF9070E0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildConfigItem('PROBLEM TYPE', widget.system.problemType.isNotEmpty ? widget.system.problemType : 'N/A')),
              const SizedBox(width: 16),
              Expanded(child: _buildConfigItem('DATASET', widget.system.datasetName.isNotEmpty ? widget.system.datasetName : 'N/A')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildConfigItem('TARGET', widget.system.targetColumn.isNotEmpty ? widget.system.targetColumn : 'N/A')),
              const SizedBox(width: 16),
              Expanded(child: _buildConfigItem('ACTIVE ALGORITHM', widget.system.algorithm)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrainingHistoryCard(BuildContext context) {
    final runs = widget.system.runs;
    return _buildNeoCard(
      title: 'TRAINING HISTORY',
      icon: Icons.history,
      accentColor: const Color(0xFF20C997),
      extra: _buildNeoButton(
        text: 'Refine Parameters',
        color: const Color(0xFF1976D2),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RefineSystemPage(
                system: widget.system,
                projectId: widget.projectId,
              ),
            ),
          );
        },
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Click a run to view details. Use Activate for Testing to select a specific version.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 24),
          if (runs.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(Icons.grid_view, size: 40, color: Colors.black26),
                    SizedBox(height: 12),
                    Text('No Training History Yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    SizedBox(height: 4),
                    Text('Initialize the training engine to see results here.', style: TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 600),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          SizedBox(width: 80, child: _TableHeader('RUN')),
                          SizedBox(width: 140, child: _TableHeader('ALGORITHM')),
                          SizedBox(width: 90, child: _TableHeader('CORE METRIC')),
                          SizedBox(width: 130, child: _TableHeader('TRAINING TIME')),
                          SizedBox(width: 140, child: _TableHeader('STATUS')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...runs.asMap().entries.map((entry) {
                      final i = entry.key;
                      final run = entry.value;
                      final isLatest = i == 0;
                      final isActive = run.runNumber == _activeRunNumber;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _activeRunNumber = run.runNumber;
                            });
                            _showRunDetailBottomSheet(context, run);
                          },
                          child: _buildRunRow(
                            id: '#${run.runNumber}',
                            isActive: isActive,
                            algorithm: run.algorithm,
                            metric: run.coreMetric,
                            date: run.createdAt,
                            statusWidget: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                if (isLatest)
                                  _buildStatusBadge('LATEST RUN', const Color(0xFF9070E0), Colors.white),
                                if (run.isBest)
                                  _buildStatusBadge('BEST RESULT', const Color(0xFFA5D6A7), Colors.black87),
                                if (!isLatest && !run.isBest)
                                  const Text('Archived', style: TextStyle(fontSize: 10, color: Colors.black54, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showRunDetailBottomSheet(BuildContext context, RunModel run) {
    final metrics = run.metrics;
    final hp = run.hyperparameters;
    final systemSpecs = metrics['system_specs'] as Map<String, dynamic>?;
    final telemetry = metrics['training_telemetry'] as Map<String, dynamic>?;
    final confusionMatrix = metrics['confusion_matrix'] as List?;
    final cmLabels = (metrics['cm_labels'] as List?)?.map((e) => e.toString()).toList();
    final augmentation = hp['augmentation'] as Map<String, dynamic>?;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Drag handle
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Header with close & print
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF20C997),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'RUN #${run.runNumber}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            run.algorithm,
                            style: GoogleFonts.montserrat(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Print/Download Button
                        GestureDetector(
                          onTap: () {
                            PdfReportHelper.generateAndPrintRunReport(
                              run: run,
                              system: widget.system,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1976D2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.black, width: 1.5),
                              boxShadow: const [
                                BoxShadow(color: Colors.black, offset: Offset(2, 2)),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.print, color: Colors.white, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'Print / Save PDF',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.pop(sheetCtx),
                          child: const Icon(Icons.close, color: Colors.black54, size: 24),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Scrollable Content
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(24),
                      children: [
                        // Dataset & Training Date
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _sheetLabel('DATASET CONTEXT',
                                  '${widget.system.modality} - ${widget.system.datasetName}'),
                            ),
                            Expanded(
                              child: _sheetLabel('TRAINING DATE', run.createdAt),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Hyperparameters & System Config side by side
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _sectionCard(
                                'MODEL HYPERPARAMETERS',
                                [
                                  _detailRow('Arch', '${hp['arch'] ?? run.algorithm}'),
                                  _detailRow('Epochs', '${hp['cv_epochs'] ?? hp['epochs'] ?? hp['n_estimators'] ?? 'N/A'}'),
                                  _detailRow('Batch Size', '${hp['cv_batch'] ?? hp['batch_size'] ?? 'N/A'}'),
                                  _detailRow('Hp Lr', '${hp['hp_lr'] ?? hp['learning_rate'] ?? 'N/A'}'),
                                  _detailRow('Hp Dropout', '${hp['hp_dropout'] ?? hp['dropout'] ?? 'N/A'}'),
                                  _detailRow('Hp Pooling', '${hp['hp_pooling'] ?? hp['pooling'] ?? 'N/A'}'),
                                  _detailRow('Hp Optimizer', '${hp['hp_optimizer'] ?? hp['optimizer'] ?? 'N/A'}'),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _sectionCard(
                                'SYSTEM CONFIGURATION',
                                [
                                  _detailRow('Problem', '${hp['problem'] ?? widget.system.problemType}'),
                                  _detailRow('Resize W', '${hp['resize_w'] ?? hp['cv_resize_w'] ?? 'N/A'}'),
                                  _detailRow('Resize H', '${hp['resize_h'] ?? hp['cv_resize_h'] ?? 'N/A'}'),
                                  _detailRow('Colorspace', '${hp['colorspace'] ?? hp['cv_colorspace'] ?? 'N/A'}'),
                                  if (augmentation != null) ..._buildAugmentationRows(augmentation),
                                  const SizedBox(height: 8),
                                  _detailRow('System Id', '${hp['system_id'] ?? widget.system.id}'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Confusion Matrix
                        if (confusionMatrix != null && cmLabels != null) ...[
                          _buildConfusionMatrixWidget(confusionMatrix, cmLabels),
                          const SizedBox(height: 24),
                        ],

                        // Formula & Calculation
                        if (metrics['accuracy'] != null || metrics['precision'] != null || metrics['recall'] != null) ...[
                          _buildFormulaSection(metrics, confusionMatrix),
                          const SizedBox(height: 24),
                        ],

                        // Evaluation Metrics
                        _buildEvaluationMetrics(metrics),
                        const SizedBox(height: 24),

                        // Training Telemetry
                        if (telemetry != null) ...[
                          _buildTelemetrySection(telemetry),
                          const SizedBox(height: 24),
                        ],

                        // Hardware & Inference
                        if (systemSpecs != null) ...[
                          _buildHardwareSection(systemSpecs),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ─── Bottom Sheet Helper Widgets ───

  Widget _sheetLabel(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38, letterSpacing: 1.0)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
      ],
    );
  }

  Widget _sectionCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38, letterSpacing: 1.0)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54))),
          Expanded(flex: 3, child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87))),
        ],
      ),
    );
  }

  List<Widget> _buildAugmentationRows(Map<String, dynamic> aug) {
    return [
      const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 4),
        child: Text('Augmentation', style: TextStyle(fontSize: 11, color: Colors.black54)),
      ),
      ...aug.entries.map((e) => Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 2),
        child: Row(
          children: [
            Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFF9070E0), shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Expanded(child: Text(e.key, style: const TextStyle(fontSize: 10, color: Colors.black54))),
            Text('${e.value}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: e.value == true ? const Color(0xFF20C997) : Colors.black38,
                )),
          ],
        ),
      )),
    ];
  }

  Widget _buildConfusionMatrixWidget(List cm, List<String> labels) {
    final size = labels.length;
    List<String> cellTypes = [];
    if (size == 2) {
      cellTypes = ['TRUE NEGATIVE (TN)', 'FALSE POSITIVE (FP)', 'FALSE NEGATIVE (FN)', 'TRUE POSITIVE (TP)'];
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text('CONFUSION MATRIX',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38, letterSpacing: 1.0)),
          const SizedBox(height: 16),
          // Header row
          Row(
            children: [
              const SizedBox(width: 80),
              ...labels.map((l) => Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D2D2D),
                    border: Border.all(color: Colors.black26, width: 0.5),
                  ),
                  child: Center(
                    child: Text(l, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF20C997))),
                  ),
                ),
              )),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const SizedBox(width: 80),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('PREDICTED', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ),
                ),
              ),
            ],
          ),
          // Data rows
          ...List.generate(size, (rowIdx) {
            return Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 60,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (rowIdx == 0)
                        const Text('ACTUAL', style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold, color: Colors.black54)),
                      Text(labels[rowIdx],
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF20C997))),
                    ],
                  ),
                ),
                ...List.generate(size, (colIdx) {
                  final value = cm[rowIdx][colIdx];
                  String cellLabel = '';
                  if (size == 2) cellLabel = cellTypes[rowIdx * 2 + colIdx];
                  return Expanded(
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black12, width: 0.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (cellLabel.isNotEmpty)
                            Text(cellLabel,
                                style: const TextStyle(fontSize: 7, fontWeight: FontWeight.bold, color: Colors.black38)),
                          const SizedBox(height: 2),
                          Text('$value',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFormulaSection(Map<String, dynamic> metrics, List? cm) {
    List<Widget> cards = [];
    if (cm != null && cm.length == 2) {
      final tn = cm[0][0]; final fp = cm[0][1];
      final fn = cm[1][0]; final tp = cm[1][1];
      final total = tn + fp + fn + tp;

      if (metrics['accuracy'] != null) {
        cards.add(_formulaCard('Accuracy', '(TP + TN) / Total Data', '($tp + $tn) / $total', '= ${metrics['accuracy']}'));
      }
      if (metrics['precision'] != null) {
        cards.add(_formulaCard('Precision', 'TP / (TP + FP)', '$tp / ($tp + $fp)', '= ${metrics['precision']}'));
      }
      if (metrics['recall'] != null) {
        cards.add(_formulaCard('Recall (Sensitivity)', 'TP / (TP + FN)', '$tp / ($tp + $fn)', '= ${metrics['recall']}'));
      }
    } else {
      if (metrics['accuracy'] != null) cards.add(_formulaCard('Accuracy', '', '', '= ${metrics['accuracy']}'));
      if (metrics['precision'] != null) cards.add(_formulaCard('Precision', '', '', '= ${metrics['precision']}'));
      if (metrics['recall'] != null) cards.add(_formulaCard('Recall', '', '', '= ${metrics['recall']}'));
    }

    if (cards.isEmpty) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF9070E0), shape: BoxShape.circle)),
              const SizedBox(width: 8),
              const Text('FORMULA & CALCULATION',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: cards,
          ),
        ],
      ),
    );
  }

  Widget _formulaCard(String title, String formula, String calculation, String result) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
          if (formula.isNotEmpty) ...[const SizedBox(height: 2), Text(formula, style: const TextStyle(fontSize: 9, color: Colors.black38))],
          if (calculation.isNotEmpty) ...[const SizedBox(height: 4), Container(height: 1, color: Colors.black12), const SizedBox(height: 4), Text(calculation, style: const TextStyle(fontSize: 9, color: Colors.black38))],
          const SizedBox(height: 4),
          Text(result, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF7C4DFF))),
        ],
      ),
    );
  }

  Widget _buildEvaluationMetrics(Map<String, dynamic> metrics) {
    List<Widget> boxes = [];
    if (metrics['accuracy'] != null) boxes.add(_metricChip('${metrics['accuracy']}', 'ACCURACY'));
    if (metrics['val_accuracy'] != null) boxes.add(_metricChip('${metrics['val_accuracy']}', 'VAL ACCURACY'));
    if (metrics['precision'] != null) boxes.add(_metricChip('${metrics['precision']}', 'PRECISION'));
    if (metrics['recall'] != null) boxes.add(_metricChip('${metrics['recall']}', 'RECALL'));
    if (metrics['mae'] != null) boxes.add(_metricChip('${metrics['mae']}', 'MAE'));
    if (metrics['mse'] != null) boxes.add(_metricChip('${metrics['mse']}', 'MSE'));
    if (metrics['r_squared'] != null) boxes.add(_metricChip('${metrics['r_squared']}', 'R²'));
    if (metrics['silhouette_score'] != null) boxes.add(_metricChip('${metrics['silhouette_score']}', 'SILHOUETTE'));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text('EVALUATION METRICS',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38, letterSpacing: 1.0)),
          const SizedBox(height: 16),
          Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: boxes),
        ],
      ),
    );
  }

  Widget _metricChip(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF7C4DFF))),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black38)),
        ],
      ),
    );
  }

  Widget _buildTelemetrySection(Map<String, dynamic> t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text('TRAINING TELEMETRY & PROFILING',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38, letterSpacing: 1.0)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('COMPUTE & STORAGE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.red.shade600)),
                      const SizedBox(height: 10),
                      _detailRow('CPU Util', '${t['avg_cpu_util'] ?? 'N/A'}'),
                      _detailRow('Peak RAM', '${t['peak_ram_util'] ?? 'N/A'}'),
                      _detailRow('Disk Read', '${t['avg_disk_read_mb_s'] ?? 'N/A'}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green.shade200),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TIME EFFICIENCY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green.shade600)),
                      const SizedBox(height: 10),
                      _detailRow('Epoch Time', '${t['epoch_time_s'] ?? 'N/A'}'),
                      _detailRow('Step Time', '${t['step_time_ms'] ?? 'N/A'}'),
                      _detailRow('Throughput', '${t['throughput_sps'] ?? 'N/A'}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHardwareSection(Map<String, dynamic> specs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text('HARDWARE PROFILE & INFERENCE PERFORMANCE',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black38, letterSpacing: 1.0)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue.shade200),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HARDWARE DETAILS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                      const SizedBox(height: 10),
                      _detailRow('OS', '${specs['os'] ?? 'N/A'}'),
                      _detailRow('CPU', '${specs['cpu'] ?? 'N/A'}'),
                      _detailRow('RAM', '${specs['ram'] ?? 'N/A'}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INFERENCE USAGE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.red.shade600)),
                      const SizedBox(height: 10),
                      _detailRow('Latency', '${specs['latency'] ?? 'N/A'}'),
                      _detailRow('CPU Usage', '${specs['cpu_usage'] ?? 'N/A'}'),
                      _detailRow('RAM Usage', '${specs['ram_usage'] ?? 'N/A'}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRunRow({
    required String id,
    required bool isActive,
    required String algorithm,
    required String metric,
    required String date,
    required Widget statusWidget,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? const Color(0xFF9070E0) : Colors.black87,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 80,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF9070E0).withOpacity(0.1) : Colors.transparent,
                border: isActive ? const Border(right: BorderSide(color: Color(0xFF9070E0), width: 1)) : null,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(id, style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (isActive) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFF9070E0), borderRadius: BorderRadius.circular(4)),
                      child: const Text('ACTIVE', style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  SizedBox(width: 140, child: Padding(padding: const EdgeInsets.only(left: 16), child: Text(algorithm, style: const TextStyle(fontWeight: FontWeight.w600)))),
                  SizedBox(width: 90, child: Text(metric, style: const TextStyle(color: Color(0xFF9070E0), fontWeight: FontWeight.bold))),
                  SizedBox(width: 130, child: Text(date.replaceAll(',', '\n'), style: const TextStyle(fontSize: 10, color: Colors.black54, height: 1.3))),
                  SizedBox(width: 140, child: statusWidget),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveTestingCard() {
    Widget content;
    String modality = widget.system.modality.toLowerCase();

    if (modality == 'vision' || modality == 'image' || modality == 'cv') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Currently testing: Run #$_activeRunNumber', style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 24),
          const Text('UPLOAD TEST IMAGE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black45)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickImage,
            child: DottedBorder(
              color: Colors.black87,
              strokeWidth: 1.5,
              dashPattern: const [6, 4],
              borderType: BorderType.RRect,
              radius: const Radius.circular(12),
              child: Container(
                height: 140,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _selectedImageName == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined, size: 40, color: Colors.black45),
                          SizedBox(height: 8),
                          Text('Select Image File', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.image, size: 40, color: Colors.black87),
                          const SizedBox(height: 8),
                          Text(_selectedImageName!, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
                        ],
                      ),
              ),
            ),
          ),
          if (_selectedImage != null || _webImageBytes != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _webImageBytes != null
                  ? Image.memory(_webImageBytes!, height: 250, width: double.infinity, fit: BoxFit.cover)
                  : Image.file(_selectedImage!, height: 250, width: double.infinity, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(height: 24),
          _buildNeoButton(
            text: _isLoading ? 'Analyzing...' : 'Analyze Intelligence',
            color: const Color(0xFFA5D6A7),
            onPressed: _isLoading ? () {} : _executeInference,
            padding: const EdgeInsets.symmetric(vertical: 16),
            isFullWidth: true,
          ),
          if (_showResult) ...[
            const SizedBox(height: 24),
            _buildResultCard(),
          ],
        ],
      );
    } else if (modality == 'structured' || modality == 'tabular') {
      content = _buildStructuredTestContent();
    } else if (modality == 'nlp' || modality == 'unstructured') {
      content = _buildNlpTestContent();
    } else {
      content = _buildVisionTestContent();
    }

    return _buildNeoCard(
      title: 'LIVE MODEL TESTING',
      icon: Icons.bolt,
      accentColor: const Color(0xFF333333),
      child: content,
    );
  }

  Widget _buildStructuredTestContent() {
    final features = widget.system.requiredFeatures;
    final encMappings = widget.system.encMappings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Currently testing: Run #$_activeRunNumber', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 24),

        // Dynamic input fields
        if (features.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No feature columns found. Train a model first.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ),
          )
        else
          ...features.map((col) {
            if (encMappings.containsKey(col) && encMappings[col] is List && (encMappings[col] as List).isNotEmpty) {
              // Dropdown for categorical
              final options = (encMappings[col] as List).map((e) => e.toString()).toList();
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(col.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black45)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black87, width: 1.5),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _dropdownValues[col],
                          isExpanded: true,
                          items: options.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                          onChanged: _showResult ? null : (val) {
                            setState(() {
                              _dropdownValues[col] = val!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              // Text field for numeric
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(col.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black45)),
                    const SizedBox(height: 8),
                    _buildInputField('Enter value', controller: _controllers[col]!, enabled: !_showResult),
                  ],
                ),
              );
            }
          }),

        const SizedBox(height: 8),

        // Execute Inference / Loading Button
        if (!_showResult)
          _buildNeoButton(
            text: _isLoading ? 'Analyzing...' : 'Execute Inference',
            color: const Color(0xFFA5D6A7),
            onPressed: _isLoading ? () {} : _executeInference,
            padding: const EdgeInsets.symmetric(vertical: 16),
            isFullWidth: true,
          ),

        // Loading indicator
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Center(
              child: Column(
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Color(0xFF9070E0),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text('Running inference...', style: TextStyle(color: Colors.black54, fontSize: 12)),
                ],
              ),
            ),
          ),

        // Prediction Result
        if (_showResult && _predictionResult != null)
          _buildResultCard(),
      ],
    );
  }

  Widget _buildResultCard() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black12, offset: Offset(0, 4), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          if (_predictionLabel != null)
            Text(
              _predictionLabel!.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.black45,
                letterSpacing: 1.5,
              ),
            ),
          const SizedBox(height: 12),
          Text(
            _predictionResult!,
            style: GoogleFonts.montserrat(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          if (_confidenceResult != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF9070E0).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Confidence: $_confidenceResult',
                style: const TextStyle(color: Color(0xFF9070E0), fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Divider(height: 1, color: Colors.black12),
          const SizedBox(height: 16),
          _buildNeoButton(
            text: 'Run New Intelligence Test',
            color: const Color(0xFFA5D6A7),
            onPressed: _resetTest,
            padding: const EdgeInsets.symmetric(vertical: 14),
            isFullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(String hint, {int maxLines = 1, TextEditingController? controller, bool enabled = true}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      enabled: enabled,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
        filled: true,
        fillColor: enabled ? Colors.white : Colors.grey.shade100,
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
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.black26, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildNeoCard({
    required String title,
    required IconData icon,
    required Color accentColor,
    required Widget child,
    Widget? extra,
  }) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(8, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(2)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (extra != null) ...[
                const SizedBox(width: 8),
                extra,
              ]
            ],
          ),
          const SizedBox(height: 32),
          child,
        ],
      ),
    );
  }

  Widget _buildConfigItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black38, fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildNlpTestContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Currently testing: Run #$_activeRunNumber', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 24),
        
        const Text('INPUT TEXT CORPUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black45)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF9070E0), width: 1.5),
          ),
          child: TextField(
            controller: _nlpController,
            maxLines: 5,
            enabled: !_showResult,
            decoration: const InputDecoration(
              hintText: 'Enter text to analyze...',
              hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        if (!_showResult)
          _buildNeoButton(
            text: _isLoading ? 'Analyzing...' : 'Execute Inference',
            color: const Color(0xFFA5D6A7),
            onPressed: _isLoading ? () {} : _executeInference,
            padding: const EdgeInsets.symmetric(vertical: 16),
            isFullWidth: true,
          ),
          
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator(color: Colors.black)),
          ),
          
        if (_showResult)
          _buildResultCard(),
      ],
    );
  }

  Widget _buildVisionTestContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Currently testing: Run #$_activeRunNumber', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 24),
        if (_selectedImage != null || _webImageBytes != null) ...[
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: kIsWeb && _webImageBytes != null
                ? Image.memory(_webImageBytes!, fit: BoxFit.cover)
                : (_selectedImage != null ? Image.file(_selectedImage!, fit: BoxFit.cover) : const SizedBox()),
          ),
          const SizedBox(height: 16),
        ],
        _buildNeoButton(
          text: 'Select Image from Gallery',
          color: const Color(0xFFE0E0E0),
          onPressed: _pickImage,
          padding: const EdgeInsets.symmetric(vertical: 12),
          isFullWidth: true,
        ),
        const SizedBox(height: 16),
        if (!_showResult)
          _buildNeoButton(
            text: _isLoading ? 'Analyzing Image...' : 'Execute Vision Inference',
            color: const Color(0xFFA5D6A7),
            onPressed: _isLoading ? () {} : _executeInference,
            padding: const EdgeInsets.symmetric(vertical: 16),
            isFullWidth: true,
          ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator(color: Colors.black)),
          ),
        if (_showResult) ...[
          const SizedBox(height: 24),
          _buildResultCard(),
        ],
      ],
    );
  }

  Widget _buildNeoButton({
    required String text,
    required Color color,
    required VoidCallback onPressed,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    bool isFullWidth = false,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(4, 4),
            ),
          ],
        ),
        alignment: isFullWidth ? Alignment.center : null,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String text;
  const _TableHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: Colors.black38, fontSize: 9, fontWeight: FontWeight.bold),
    );
  }
}
