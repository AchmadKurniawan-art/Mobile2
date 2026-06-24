import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:provider/provider.dart';
import '../viewmodels/project_viewmodel.dart';
import '../models/project_detail_model.dart';
import '../helpers/api_config.dart';

import 'unstructured_studio/step1_problem_framing.dart';
import 'unstructured_studio/step2_corpus_definition.dart';
import 'unstructured_studio/step3_ingestion_preprocessing.dart';
import 'unstructured_studio/step4_architecture_selection.dart';
import 'unstructured_studio/step5_engine_execution.dart';

class UnstructuredStudioPage extends StatefulWidget {
  final String projectId;
  final String projectName;

  const UnstructuredStudioPage({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  State<UnstructuredStudioPage> createState() => _UnstructuredStudioPageState();
}

class _UnstructuredStudioPageState extends State<UnstructuredStudioPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Step 1 State
  final String _selectedProblemType = 'Text Classification';
  final TextEditingController _systemNameController = TextEditingController();
  final TextEditingController _inputDescController = TextEditingController();
  final TextEditingController _outcomeController = TextEditingController();

  // Step 2 State
  final TextEditingController _datasetNameController = TextEditingController();
  final List<TextEditingController> _featureControllers = [];
  String _datasetSource = 'manual';

  // Step 3 State
  String? _uploadedFileName;
  PlatformFile? _uploadedFile;
  bool _isUploading = false;
  List<String> _columns = [];
  bool _datasetLoaded = false;
  String? _selectedTextCol;
  String? _selectedLabelCol;

  bool _cleanLower = true;
  bool _cleanPunct = true;
  bool _cleanHtml = true;
  bool _cleanStop = true;

  String _selectedEmbedding = 'tfidf';

  // Step 4 State
  String _selectedAlgorithm = 'naive_bayes';

  final TextEditingController _naiveBayesAlphaController = TextEditingController(text: '1.0');
  final TextEditingController _svmCController = TextEditingController(text: '1.0');
  final TextEditingController _logisticRegressionCController = TextEditingController(text: '1.0');
  final TextEditingController _rfTreesController = TextEditingController(text: '100');
  final TextEditingController _rfMaxDepthController = TextEditingController(text: '10');
  final TextEditingController _neuralNetLayersController = TextEditingController(text: '100');

  // Step 5 State
  final TextEditingController _epochsController = TextEditingController(text: '10');
  final TextEditingController _batchSizeController = TextEditingController(text: '32');
  final TextEditingController _lrController = TextEditingController(text: '0.001');

  @override
  void initState() {
    super.initState();
    _featureControllers.add(TextEditingController());
  }

  @override
  void dispose() {
    _systemNameController.dispose();
    _inputDescController.dispose();
    _outcomeController.dispose();
    _datasetNameController.dispose();
    for (var controller in _featureControllers) {
      controller.dispose();
    }
    _naiveBayesAlphaController.dispose();
    _svmCController.dispose();
    _logisticRegressionCController.dispose();
    _rfTreesController.dispose();
    _rfMaxDepthController.dispose();
    _neuralNetLayersController.dispose();
    _epochsController.dispose();
    _batchSizeController.dispose();
    _lrController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _addFeature() {
    setState(() {
      _featureControllers.add(TextEditingController());
    });
  }

  void _removeFeature(int index) {
    if (_featureControllers.length > 1) {
      setState(() {
        _featureControllers[index].dispose();
        _featureControllers.removeAt(index);
      });
    }
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_systemNameController.text.trim().isEmpty || _inputDescController.text.trim().isEmpty || _outcomeController.text.trim().isEmpty) {
        _showError('Please fill all fields in Phase 1 before proceeding.');
        return;
      }
    } else if (_currentStep == 1) {
      if (_datasetNameController.text.trim().isEmpty) {
        _showError('Please enter a dataset name in Phase 2 before proceeding.');
        return;
      }
      bool hasEmptyFeature = _featureControllers.any((c) => c.text.trim().isEmpty);
      if (hasEmptyFeature) {
        _showError('Please fill or remove empty text features in Phase 2.');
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
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );
    if (result == null) return;

    final file = result.files.single;
    
    setState(() {
      _isUploading = true;
      _uploadedFileName = file.name;
      _uploadedFile = file;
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
        List<String> uploadedCols = List<String>.from(data['columns']);
        List<String> reqFeats = _featureControllers.map((c) => c.text.trim().toLowerCase()).where((f) => f.isNotEmpty).toList();
        List<String> allColsLower = uploadedCols.map((c) => c.toLowerCase()).toList();
        List<String> missing = [];
        
        for (var f in reqFeats) {
          if (!allColsLower.contains(f)) {
            missing.add(f);
          }
        }
        
        if (missing.isNotEmpty) {
          _showError('Schema Mismatch: The uploaded corpus is missing the following required features: ${missing.join(", ")}');
          setState(() {
            _uploadedFileName = null;
            _uploadedFile = null;
            _datasetLoaded = false;
          });
          return;
        }

        setState(() {
          _columns = uploadedCols;
          _datasetLoaded = true;
          if (_columns.isNotEmpty) {
            String firstReq = _featureControllers.first.text.trim().toLowerCase();
            String? foundTextCol;
            for (var c in _columns) {
              if (c.toLowerCase() == firstReq) {
                foundTextCol = c;
                break;
              }
            }
            _selectedTextCol = foundTextCol ?? _columns.first;
            _selectedLabelCol = _columns.length > 1 ? _columns[1] : _columns.first;
          }
        });
        _showSuccess('Corpus uploaded successfully!');
      } else {
        _showError('Upload failed: ${data['message']}');
        setState(() {
          _uploadedFileName = null;
          _uploadedFile = null;
        });
      }
    } catch (e) {
      _showError('Upload error: $e');
      setState(() {
        _uploadedFileName = null;
        _uploadedFile = null;
      });
    } finally {
      setState(() { _isUploading = false; });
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
            
            if (!requestSent) {
              requestSent = true;
              // 1. Start a fake progress timer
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
                // 3. Poll for real completion
                pollTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
                  try {
                    final response = await http.get(Uri.parse('${ApiConfig.mlBaseUrl}/status/$taskId/'));
                    if (response.statusCode == 200) {
                      final data = json.decode(response.body);
                      
                      if (data['status'] == 'finished') {
                        timer.cancel();
                        fakeProgressTimer?.cancel();
                        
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
                            errorMsg = data['data'].toString();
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
                          _showSuccess('NLP Model Trained Successfully! 🚀');
                          Provider.of<ProjectViewModel>(context, listen: false).fetchProjectDetail(widget.projectId);
                          if (mounted && Navigator.canPop(context)) {
                            Navigator.popUntil(context, (route) => route.isFirst || route.settings.name == '/project-detail');
                          }
                        } else {
                          _showError('Error: $errorMsg');
                        }
                      }
                    }
                  } catch (e) {
                    print('Polling error: $e');
                  }
                });
              }, (errorMsg) {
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
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
                        ),
                      ),
                      Text("$currentProgress%", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(currentStatusText, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text("The NLP engine is processing tokenization and modeling. Please wait.", 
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
      pollTimer?.cancel();
      fakeProgressTimer?.cancel();
    });
  }

  void _sendTrainRequest(BuildContext context, Function(String taskId) onSuccess, Function(String error) onError) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('${ApiConfig.mlBaseUrl}/train_nlp/'));
      
      // Basic Fields
      request.fields.addAll({
        'project_id': widget.projectId,
        'system_name': _systemNameController.text.trim(),
        'nlp_problem_type': 'classification',
        'nlp_text_col': _selectedTextCol ?? '',
        'nlp_label_col': _selectedLabelCol ?? '',
        'nlp_clean_lower': _cleanLower ? 'on' : 'off',
        'nlp_clean_punct': _cleanPunct ? 'on' : 'off',
        'nlp_clean_html': _cleanHtml ? 'on' : 'off',
        'nlp_clean_stop': _cleanStop ? 'on' : 'off',
        'nlp_model': _selectedAlgorithm,
        'nlp_epochs': _epochsController.text.trim(),
        'nlp_batch_size': _batchSizeController.text.trim(),
        'nlp_lr': _lrController.text.trim(),
      });

      // Hyperparameters
      switch (_selectedAlgorithm) {
        case 'naive_bayes':
          request.fields['hp_alpha'] = _naiveBayesAlphaController.text.trim();
          break;
        case 'svm':
          request.fields['hp_C'] = _svmCController.text.trim();
          break;
        case 'logistic_regression':
          request.fields['hp_C'] = _logisticRegressionCController.text.trim();
          break;
        case 'random_forest':
          request.fields['hp_n_estimators'] = _rfTreesController.text.trim();
          request.fields['hp_max_depth'] = _rfMaxDepthController.text.trim();
          break;
        case 'neural_net':
          request.fields['hp_hidden_layer_sizes'] = _neuralNetLayersController.text.trim();
          break;
      }

      // Add Dataset File
      if (_uploadedFile != null) {
        if (_uploadedFile!.bytes != null) {
          request.files.add(http.MultipartFile.fromBytes('nlp_dataset', _uploadedFile!.bytes!, filename: _uploadedFile!.name));
        } else if (_uploadedFile!.path != null) {
          request.files.add(await http.MultipartFile.fromPath('nlp_dataset', _uploadedFile!.path!));
        }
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
          onNext: _nextStep,
        ),
        Step2CorpusDefinition(
          datasetNameController: _datasetNameController,
          featureControllers: _featureControllers,
          datasetSource: _datasetSource,
          onDatasetSourceChanged: (val) {
            setState(() {
              _datasetSource = val;
            });
          },
          onAddFeature: () {
            setState(() {
              _featureControllers.add(TextEditingController());
            });
          },
          onRemoveFeature: (idx) {
            setState(() {
              _featureControllers.removeAt(idx);
            });
          },
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step3IngestionPreprocessing(
          uploadedFileName: _uploadedFileName,
          isUploading: _isUploading,
          onUploadPressed: _uploadDataset,
          datasetLoaded: _datasetLoaded,
          columns: _columns,
          selectedTextCol: _selectedTextCol,
          onTextColChanged: (val) => setState(() => _selectedTextCol = val),
          selectedLabelCol: _selectedLabelCol,
          onLabelColChanged: (val) => setState(() => _selectedLabelCol = val),
          cleanLower: _cleanLower,
          onCleanLowerChanged: (val) => setState(() => _cleanLower = val ?? true),
          cleanPunct: _cleanPunct,
          onCleanPunctChanged: (val) => setState(() => _cleanPunct = val ?? true),
          cleanHtml: _cleanHtml,
          onCleanHtmlChanged: (val) => setState(() => _cleanHtml = val ?? true),
          cleanStop: _cleanStop,
          onCleanStopChanged: (val) => setState(() => _cleanStop = val ?? true),
          selectedEmbedding: _selectedEmbedding,
          onEmbeddingChanged: (val) => setState(() {
            _selectedEmbedding = val ?? 'tfidf';
            if (_selectedEmbedding == 'word2vec') {
              _selectedAlgorithm = 'neural_net';
            } else {
              _selectedAlgorithm = 'naive_bayes';
            }
          }),
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step4ArchitectureSelection(
          selectedEmbedding: _selectedEmbedding,
          selectedAlgorithm: _selectedAlgorithm,
          onAlgorithmSelected: (val) => setState(() => _selectedAlgorithm = val),
          naiveBayesAlphaController: _naiveBayesAlphaController,
          svmCController: _svmCController,
          logisticRegressionCController: _logisticRegressionCController,
          rfTreesController: _rfTreesController,
          rfMaxDepthController: _rfMaxDepthController,
          neuralNetLayersController: _neuralNetLayersController,
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step5EngineExecution(
          epochsController: _epochsController,
          batchSizeController: _batchSizeController,
          lrController: _lrController,
          onPrev: _prevStep,
          onExecute: _executeEngine,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0ED), // warm coral/peach for unstructured studio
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
            if (isDesktop) const Text('Unstructured/NLP Data', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 14)),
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
                      _buildSidebarStep(1, 'CORPUS DEFINITION', 'Phase 02'),
                      _buildSidebarLine(),
                      _buildSidebarStep(2, 'PREPROCESSING', 'Phase 03'),
                      _buildSidebarLine(),
                      _buildSidebarStep(3, 'ARCHITECTURE', 'Phase 04'),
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
    Color color = isActive ? const Color(0xFF333333) : (isCompleted ? const Color(0xFFFFCDD2) : Colors.transparent);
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
