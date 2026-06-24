import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:provider/provider.dart';
import '../viewmodels/project_viewmodel.dart';
import '../models/project_detail_model.dart';
import '../helpers/api_config.dart';

import 'structured_studio/step1_problem_framing.dart';
import 'structured_studio/step2_dataset_definition.dart';
import 'structured_studio/step3_processing.dart';
import 'structured_studio/step4_model_planning.dart';
import 'structured_studio/step5_engine_execution.dart';

class StructuredStudioPage extends StatefulWidget {
  final String projectId;
  final String projectName;

  const StructuredStudioPage({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  State<StructuredStudioPage> createState() => _StructuredStudioPageState();
}

class _StructuredStudioPageState extends State<StructuredStudioPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Step 1 State
  String _selectedProblemType = 'Classification';
  final TextEditingController _systemNameController = TextEditingController();
  final TextEditingController _inputDescController = TextEditingController();
  final TextEditingController _outcomeController = TextEditingController();

  // Step 2 State
  final TextEditingController _datasetNameController = TextEditingController();
  final TextEditingController _targetColumnController = TextEditingController();
  final TextEditingController _featuresController = TextEditingController();
  String _datasetSource = 'manual';

  // Step 3 State
  String? _uploadedFileName;
  String? _uploadedFilePath;
  bool _isUploading = false;
  List<String> _columns = [];
  List<String> _numericColumns = [];
  int _numRows = 0;
  int _numCols = 0;
  Map<String, dynamic> _columnTypes = {};
  List<Map<String, dynamic>> _headRows = [];
  bool _datasetLoaded = false;
  String? _selectedTarget;
  Set<String> _selectedFeatures = {};
  String _missingValueStrategy = 'drop';
  bool _encodingEnabled = false;
  bool _standardizationEnabled = false;
  
  String? _scatterX;
  String? _scatterY;
  List<Map<String, dynamic>> _scatterData = [];
  bool _loadingScatter = false;

  String? _distColA;
  List<double> _distDataA = [];
  String? _distColB;
  List<double> _distDataB = [];

  // Step 4 State
  String _selectedAlgorithm = 'Logistic Regression';
  final TextEditingController _regCController = TextEditingController(text: '1');
  final TextEditingController _maxIterController = TextEditingController(text: '100');
  String _penalty = 'l2';
  String _solver = 'lbfgs';

  // Step 5 State
  double _testSize = 25;

  @override
  void dispose() {
    _systemNameController.dispose();
    _inputDescController.dispose();
    _outcomeController.dispose();
    _datasetNameController.dispose();
    _targetColumnController.dispose();
    _featuresController.dispose();
    _regCController.dispose();
    _maxIterController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_systemNameController.text.trim().isEmpty || _inputDescController.text.trim().isEmpty || _outcomeController.text.trim().isEmpty) {
        _showError('Please fill all fields in Phase 1 before proceeding.');
        return;
      }
    } else if (_currentStep == 1) {
      if (_datasetNameController.text.trim().isEmpty || _featuresController.text.trim().isEmpty || _targetColumnController.text.trim().isEmpty) {
        _showError('Please fill all fields in Phase 2 before proceeding.');
        return;
      }
    } else if (_currentStep == 2) {
      if (_selectedTarget == null) {
        _showError('Please select a target column in Phase 3.');
        return;
      }
      if (_selectedFeatures.isEmpty) {
        _showError('Please select at least one feature in Phase 3.');
        return;
      }
    }

    if (_currentStep < 4) {
      _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      setState(() => _currentStep--);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  // --- API Methods ---

  Future<void> _uploadDataset() async {
    FilePickerResult? result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['csv']);
    if (result == null) return;

    final file = result.files.single;
    
    setState(() {
      _isUploading = true;
      _uploadedFileName = file.name;
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse('${ApiConfig.mlBaseUrl}/upload/'));
      if (file.bytes != null) {
        request.files.add(http.MultipartFile.fromBytes('dataset', file.bytes!, filename: file.name));
      } else if (file.path != null) {
        request.files.add(await http.MultipartFile.fromPath('dataset', file.path!));
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = json.decode(responseData);

      if (data['status'] == 'success') {
        setState(() {
          _columns = List<String>.from(data['columns']);
          _numericColumns = List<String>.from(data['numeric_columns']);
          _numRows = data['insights']['num_rows'];
          _numCols = data['insights']['num_cols'];
          _columnTypes = data['insights']['column_types'];
          _headRows = List<Map<String, dynamic>>.from(data['insights']['head']);
          _datasetLoaded = true;
          
          if (_numericColumns.length >= 2) {
            _scatterX = _numericColumns[0];
            _scatterY = _numericColumns[1];
            _fetchScatterData();
          }
          if (_numericColumns.isNotEmpty) {
            _distColA = _numericColumns[0];
            _fetchDistributionData(_distColA!, true);
          }
          if (_numericColumns.length > 1) {
            _distColB = _numericColumns[1];
            _fetchDistributionData(_distColB!, false);
          }
        });
        _showSuccess('Dataset uploaded successfully!');
      } else {
        _showError('Upload failed: ${data['message']}');
      }
    } catch (e) {
      _showError('Upload error: $e');
    } finally {
      setState(() { _isUploading = false; });
    }
  }

  Future<void> _fetchScatterData() async {
    if (_scatterX == null || _scatterY == null) return;
    setState(() { _loadingScatter = true; });
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.mlBaseUrl}/scatter/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'x': _scatterX, 'y': _scatterY})
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        setState(() { _scatterData = List<Map<String, dynamic>>.from(data['data']); });
      }
    } catch (e) {
      print('Scatter error: $e');
    } finally {
      setState(() { _loadingScatter = false; });
    }
  }

  Future<void> _fetchDistributionData(String col, bool isA) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.mlBaseUrl}/distribution/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'column': col})
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success' && data['type'] == 'numeric') {
        List<double> parsedData = List<double>.from(data['data'].map((e) => double.tryParse(e.toString()) ?? 0.0));
        setState(() {
          if (isA) _distDataA = parsedData;
          else _distDataB = parsedData;
        });
      }
    } catch (e) {
      print('Distribution error: $e');
    }
  }

  void _executeEngine() {
    _startTrainingProcess(context);
  }

  void _startTrainingProcess(BuildContext context) async {
    int currentProgress = 0;
    String currentStatusText = "Initializing training engine...";
    Timer? pollTimer;
    Timer? fakeProgressTimer;
    bool requestSent = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            
            // This function handles the actual API request and polling setup
            // We run it exactly once when the dialog builds, avoiding multiple triggers
            if (!requestSent) {
              requestSent = true;
              // 1. Start a fake progress timer just to show UI movement
              fakeProgressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
                if (currentProgress < 90) {
                  setDialogState(() {
                    currentProgress += 5;
                    if (currentProgress > 30) currentStatusText = "Extracting Features...";
                    if (currentProgress > 60) currentStatusText = "Optimizing Hyperparameters...";
                  });
                }
              });

              // 2. Call train API
              _sendTrainRequest(context, (taskId) {
                // 3. Once started, poll for real completion
                pollTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
                  try {
                    final response = await http.get(Uri.parse('${ApiConfig.mlBaseUrl}/status/$taskId/'));
                    if (response.statusCode == 200) {
                      final data = json.decode(response.body);
                      
                      // Django backend returns 'finished' or 'working'
                      if (data['status'] == 'finished') {
                        timer.cancel();
                        fakeProgressTimer?.cancel();
                        
                        // Check if it was a success or failure
                        bool isSuccess = false;
                        String errorMsg = 'Training Failed on server.';
                        
                        if (data['data'] is Map) {
                          isSuccess = data['data']['status'] == 'success';
                          if (!isSuccess && data['data']['message'] != null) {
                            errorMsg = data['data']['message'];
                          }
                        } else if (data['data'] != null) {
                          String dataStr = data['data'].toString().toLowerCase();
                          isSuccess = dataStr.contains('success');
                          if (!isSuccess) {
                            errorMsg = data['data'].toString(); // raw error
                          }
                        }
                        
                        setDialogState(() {
                          currentProgress = 100;
                          currentStatusText = isSuccess ? "Training Complete!" : "Training Failed!";
                        });
                        
                        await Future.delayed(const Duration(milliseconds: 800));
                        if (mounted && Navigator.canPop(context)) {
                          Navigator.pop(context); // Close dialog
                        }
                        
                        if (isSuccess) {
                          _showSuccess('Model Trained Successfully! 🚀');
                          Provider.of<ProjectViewModel>(context, listen: false).fetchProjectDetail(widget.projectId);
                          if (mounted && Navigator.canPop(context)) {
                            Navigator.popUntil(context, (route) => route.isFirst || route.settings.name == '/project-detail');
                          }
                        } else {
                          _showError('Error: $errorMsg');
                        }
                      } else if (data['status'] == 'working') {
                        // Still working, let the fake progress continue up to 90%
                      }
                    }
                  } catch (e) {
                    print('Polling error: $e');
                  }
                });
              }, (errorMsg) {
                // API failed to start
                fakeProgressTimer?.cancel();
                if (mounted && Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                _showError(errorMsg);
              });
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.black, width: 2),
              ),
              title: const Text("Training in Progress", style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: currentProgress > 0 ? currentProgress / 100 : null,
                          strokeWidth: 8,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4DB6AC)),
                        ),
                      ),
                      Text("$currentProgress%", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(currentStatusText, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text("The web server is currently processing this task. Please wait.", 
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: Colors.black38)
                  ),
                ],
              ),
            );
          },
        );
      },
    ).then((_) {
      // Cleanup if dialog is dismissed
      pollTimer?.cancel();
      fakeProgressTimer?.cancel();
    });
  }

  void _sendTrainRequest(BuildContext context, Function(String taskId) onSuccess, Function(String error) onError) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('${ApiConfig.mlBaseUrl}/train/'));
      request.fields.addAll({
        'project_id': widget.projectId,
        'system_name': _systemNameController.text,
        'problem_type': _selectedProblemType.toLowerCase(),
        'target_col': _targetColumnController.text.trim(),
        'model_selection': _selectedAlgorithm.toLowerCase().replaceAll(' ', '_'),
        'missing_values': _missingValueStrategy,
        'encoding_enabled': _encodingEnabled ? 'on' : 'off',
        'scaling': _standardizationEnabled ? 'standardization' : 'none',
        'test_size': _testSize.toString(),
        'hp_C': _regCController.text,
        'hp_max_iter': _maxIterController.text,
        'hp_penalty': _penalty,
        'hp_solver': _solver,
      });

      List<String> features = _featuresController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      for (var feat in features) {
        request.fields['feature_cols[]'] = feat;
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = json.decode(responseData);

      if (data['status'] == 'success') {
        onSuccess(data['task_id']);
      } else {
        onError('Failed to start training: ${data['message']}');
      }
    } catch (e) {
      onError('Error connecting to server: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.sizeOf(context).width > 800;

    Widget pageViewContent = PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Step1ProblemFraming(
          systemNameController: _systemNameController,
          inputDescController: _inputDescController,
          outcomeController: _outcomeController,
          selectedProblemType: _selectedProblemType,
          onProblemTypeSelected: (val) {
            setState(() {
              _selectedProblemType = val;
              if (val.toLowerCase() == 'classification') {
                _selectedAlgorithm = 'Logistic Regression';
              } else if (val.toLowerCase() == 'regression') {
                _selectedAlgorithm = 'Linear Regression';
              } else if (val.toLowerCase() == 'clustering') {
                _selectedAlgorithm = 'K-Means';
              }
            });
          },
          onNext: _nextStep,
        ),
        Step2DatasetDefinition(
          datasetNameController: _datasetNameController,
          targetColumnController: _targetColumnController,
          featuresController: _featuresController,
          datasetSource: _datasetSource,
          onDatasetSourceChanged: (val) {
            setState(() {
              _datasetSource = val;
            });
          },
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step3Processing(
          uploadedFileName: _uploadedFileName,
          isUploading: _isUploading,
          onUploadPressed: _uploadDataset,
          datasetLoaded: _datasetLoaded,
          columns: _columns,
          headRows: _headRows,
          numRows: _numRows,
          numCols: _numCols,
          selectedTarget: _selectedTarget,
          onTargetChanged: (val) {
            setState(() {
              _selectedTarget = val;
              _targetColumnController.text = val ?? '';
            });
          },
          selectedFeatures: _selectedFeatures,
          onFeatureToggled: (col) {
            setState(() {
              if (_selectedFeatures.contains(col)) {
                _selectedFeatures.remove(col);
              } else {
                _selectedFeatures.add(col);
              }
              _featuresController.text = _selectedFeatures.join(', ');
            });
          },
          missingValueStrategy: _missingValueStrategy,
          onMissingValueStrategyChanged: (val) {
            setState(() {
              _missingValueStrategy = val ?? 'drop';
            });
          },
          encodingEnabled: _encodingEnabled,
          onEncodingChanged: (val) {
            setState(() {
              _encodingEnabled = val ?? false;
            });
          },
          standardizationEnabled: _standardizationEnabled,
          onStandardizationChanged: (val) {
            setState(() {
              _standardizationEnabled = val ?? false;
            });
          },
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step4ModelPlanning(
          problemType: _selectedProblemType,
          selectedAlgorithm: _selectedAlgorithm,
          onAlgorithmSelected: (val) => setState(() => _selectedAlgorithm = val),
          regCController: _regCController,
          maxIterController: _maxIterController,
          penalty: _penalty,
          onPenaltySelected: (val) => setState(() => _penalty = val),
          solver: _solver,
          onSolverSelected: (val) => setState(() => _solver = val),
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step5EngineExecution(
          testSize: _testSize,
          onTestSizeChanged: (val) => setState(() => _testSize = val),
          onPrev: _prevStep,
          onExecute: _executeEngine,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFDFCEB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset('assets/logo.png', width: 24, height: 24),
            const SizedBox(width: 8),
            const Text('Intelligence Creation', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
            const Spacer(),
            if (isDesktop) const Text('Structured Data', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
      body: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 250,
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSidebarStep(0, 'PROBLEM FRAMING', 'Phase 01'),
                      _buildSidebarLine(),
                      _buildSidebarStep(1, 'DATASET DEFINITION', 'Phase 02'),
                      _buildSidebarLine(),
                      _buildSidebarStep(2, 'PROCESSING', 'Phase 03'),
                      _buildSidebarLine(),
                      _buildSidebarStep(3, 'MODEL PLANNING', 'Phase 04'),
                      _buildSidebarLine(),
                      _buildSidebarStep(4, 'ENGINE EXECUTION', 'Phase 05'),
                    ],
                  ),
                ),
                Expanded(child: pageViewContent),
              ],
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildHorizontalStep(0, 'Phase 1'),
                        _buildHorizontalLine(),
                        _buildHorizontalStep(1, 'Phase 2'),
                        _buildHorizontalLine(),
                        _buildHorizontalStep(2, 'Phase 3'),
                        _buildHorizontalLine(),
                        _buildHorizontalStep(3, 'Phase 4'),
                        _buildHorizontalLine(),
                        _buildHorizontalStep(4, 'Phase 5'),
                      ],
                    ),
                  ),
                ),
                Expanded(child: pageViewContent),
              ],
            ),
    );
  }

  Widget _buildSidebarStep(int stepIndex, String title, String subtitle) {
    bool isActive = _currentStep == stepIndex;
    bool isCompleted = _currentStep > stepIndex;
    Color color = isActive ? const Color(0xFF333333) : (isCompleted ? const Color(0xFFB2DFDB) : Colors.transparent);
    Color textColor = isActive ? Colors.white : Colors.black87;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black87, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '${stepIndex + 1}',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
              Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 9, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSidebarLine() {
    return Container(
      width: 2,
      height: 40,
      margin: const EdgeInsets.only(left: 15, top: 4, bottom: 4),
      color: Colors.black26,
    );
  }

  Widget _buildHorizontalStep(int stepIndex, String label) {
    bool isActive = _currentStep >= stepIndex;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF333333) : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black87, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '${stepIndex + 1}',
            style: TextStyle(
              color: isActive ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.black87 : Colors.black45,
          ),
        )
      ],
    );
  }

  Widget _buildHorizontalLine() {
    return Container(
      width: 20,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16, left: 8, right: 8),
      color: Colors.black26,
    );
  }
}
