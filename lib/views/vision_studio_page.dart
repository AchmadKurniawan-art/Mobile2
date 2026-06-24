import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:provider/provider.dart';
import '../viewmodels/project_viewmodel.dart';
import '../models/project_detail_model.dart';
import '../helpers/api_config.dart';

import 'vision_studio/step1_problem_framing.dart';
import 'vision_studio/step2_dataset_definition.dart';
import 'vision_studio/step3_data_ingestion.dart';
import 'vision_studio/step4_preprocessing.dart';
import 'vision_studio/step5_engine_execution.dart';

class VisionStudioPage extends StatefulWidget {
  final String projectId;
  final String projectName;

  const VisionStudioPage({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  State<VisionStudioPage> createState() => _VisionStudioPageState();
}

class _VisionStudioPageState extends State<VisionStudioPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Step 1 State
  String _selectedProblemType = 'classification';
  final TextEditingController _systemNameController = TextEditingController();
  final TextEditingController _inputDescController = TextEditingController();
  final TextEditingController _outcomeController = TextEditingController();

  // Step 2 State
  final TextEditingController _datasetNameController = TextEditingController();
  final List<TextEditingController> _classControllers = [];
  String _datasetSource = 'manual';

  // Step 3 State
  String? _uploadedFileName;
  PlatformFile? _uploadedFile;
  bool _isUploading = false;

  // Step 4 State
  final TextEditingController _resizeWController = TextEditingController(text: '224');
  final TextEditingController _resizeHController = TextEditingController(text: '224');
  String _selectedColorspace = 'rgb';
  bool _augFlipH = false;
  bool _augFlipV = false;
  bool _augRotate = false;
  bool _augJitter = false;
  bool _augShift = false;
  bool _augCrop = false;
  bool _augNoise = false;

  // Step 5 State
  final String _selectedArch = 'custom_cnn';
  final TextEditingController _epochsController = TextEditingController(text: '10');
  final TextEditingController _batchSizeController = TextEditingController(text: '32');
  final TextEditingController _lrController = TextEditingController(text: '0.001');
  final TextEditingController _dropoutController = TextEditingController(text: '0.25');
  String _selectedPooling = 'max';
  String _selectedOptimizer = 'adam';

  @override
  void initState() {
    super.initState();
    _classControllers.add(TextEditingController());
  }

  @override
  void dispose() {
    _systemNameController.dispose();
    _inputDescController.dispose();
    _outcomeController.dispose();
    _datasetNameController.dispose();
    for (var c in _classControllers) {
      c.dispose();
    }
    _resizeWController.dispose();
    _resizeHController.dispose();
    _epochsController.dispose();
    _batchSizeController.dispose();
    _lrController.dispose();
    _dropoutController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _addClass() {
    setState(() {
      _classControllers.add(TextEditingController());
    });
  }

  void _removeClass(int index) {
    if (_classControllers.length > 1) {
      setState(() {
        _classControllers[index].dispose();
        _classControllers.removeAt(index);
      });
    }
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_systemNameController.text.trim().isEmpty ||
          _inputDescController.text.trim().isEmpty ||
          _outcomeController.text.trim().isEmpty) {
        _showError('Please fill all fields in Phase 1 before proceeding.');
        return;
      }
    } else if (_currentStep == 1) {
      if (_datasetNameController.text.trim().isEmpty) {
        _showError('Please enter a dataset name in Phase 2 before proceeding.');
        return;
      }
      bool hasEmptyClass = _classControllers.any((c) => c.text.trim().isEmpty);
      if (hasEmptyClass) {
        _showError('Please fill or remove empty target classes in Phase 2.');
        return;
      }
    } else if (_currentStep == 2) {
      if (_uploadedFile == null) {
        _showError('Please upload a ZIP archive in Phase 3 before proceeding.');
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
      allowedExtensions: ['zip'],
    );
    if (result == null) return;

    final file = result.files.single;

    setState(() {
      _isUploading = true;
      _uploadedFileName = file.name;
      _uploadedFile = file;
    });

    // Just set file, actual upload happens during train
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _isUploading = false;
    });
    _showSuccess('Archive "${file.name}" selected successfully!');
  }

  void _executeEngine() {
    _startTrainingProcess(context);
  }

  void _startTrainingProcess(BuildContext context) async {
    int currentProgress = 0;
    String currentStatusText = "Initializing vision engine...";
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
              fakeProgressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
                if (currentProgress < 90) {
                  setDialogState(() {
                    currentProgress += 3;
                    if (currentProgress > 20) currentStatusText = "Preprocessing images...";
                    if (currentProgress > 40) currentStatusText = "Building CNN architecture...";
                    if (currentProgress > 60) currentStatusText = "Training neural network...";
                    if (currentProgress > 80) currentStatusText = "Evaluating model performance...";
                  });
                }
              });

              _sendTrainRequest(context, (taskId) {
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
                          Navigator.pop(context);
                        }

                        if (isSuccess) {
                          _showSuccess('Vision Model Trained Successfully! 🎯');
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
                    // Polling error, will retry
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
              title: const Text("Vision Training", style: TextStyle(fontWeight: FontWeight.bold)),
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
                  const Text("The vision engine is processing images and training the convolutional neural network. Please wait.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: Colors.black38),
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
      var request = http.MultipartRequest('POST', Uri.parse('${ApiConfig.mlBaseUrl}/train_vision/'));

      // Basic Fields
      request.fields.addAll({
        'project_id': widget.projectId,
        'system_name': _systemNameController.text.trim(),
        'cv_problem': _selectedProblemType,
        'input_data_kind': _inputDescController.text.trim(),
        'system_outcome': _outcomeController.text.trim(),
        'cv_resize_w': _resizeWController.text.trim(),
        'cv_resize_h': _resizeHController.text.trim(),
        'cv_colorspace': _selectedColorspace,
        'cv_aug_flip_h': _augFlipH ? 'on' : 'off',
        'cv_aug_flip_v': _augFlipV ? 'on' : 'off',
        'cv_aug_rotate': _augRotate ? 'on' : 'off',
        'cv_aug_jitter': _augJitter ? 'on' : 'off',
        'cv_aug_shift': _augShift ? 'on' : 'off',
        'cv_aug_crop': _augCrop ? 'on' : 'off',
        'cv_aug_noise': _augNoise ? 'on' : 'off',
        'cv_arch': _selectedArch,
        'cv_epochs': _epochsController.text.trim(),
        'cv_batch': _batchSizeController.text.trim(),
        'hp_lr': _lrController.text.trim(),
        'hp_dropout': _dropoutController.text.trim(),
        'hp_pooling': _selectedPooling,
        'hp_optimizer': _selectedOptimizer,
      });

      // Target classes
      for (var c in _classControllers) {
        String val = c.text.trim();
        if (val.isNotEmpty) {
          request.fields['required_classes[]'] = val;
        }
      }

      // Dataset file
      if (_uploadedFile != null) {
        if (_uploadedFile!.bytes != null) {
          request.files.add(http.MultipartFile.fromBytes('cv_dataset', _uploadedFile!.bytes!, filename: _uploadedFile!.name));
        } else if (_uploadedFile!.path != null) {
          request.files.add(await http.MultipartFile.fromPath('cv_dataset', _uploadedFile!.path!));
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
          onProblemTypeChanged: (val) => setState(() => _selectedProblemType = val),
          onNext: _nextStep,
        ),
        Step2DatasetDefinition(
          datasetNameController: _datasetNameController,
          classControllers: _classControllers,
          datasetSource: _datasetSource,
          onDatasetSourceChanged: (val) {
            setState(() {
              _datasetSource = val;
            });
          },
          onAddClass: () {
            setState(() {
              _classControllers.add(TextEditingController());
            });
          },
          onRemoveClass: (idx) {
            setState(() {
              _classControllers.removeAt(idx);
            });
          },
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step3DataIngestion(
          uploadedFileName: _uploadedFileName,
          isUploading: _isUploading,
          onUploadPressed: _uploadDataset,
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step4Preprocessing(
          resizeWController: _resizeWController,
          resizeHController: _resizeHController,
          selectedColorspace: _selectedColorspace,
          onColorspaceChanged: (val) => setState(() => _selectedColorspace = val ?? 'rgb'),
          augFlipH: _augFlipH,
          onFlipHChanged: (val) => setState(() => _augFlipH = val),
          augFlipV: _augFlipV,
          onFlipVChanged: (val) => setState(() => _augFlipV = val),
          augRotate: _augRotate,
          onRotateChanged: (val) => setState(() => _augRotate = val),
          augJitter: _augJitter,
          onJitterChanged: (val) => setState(() => _augJitter = val),
          augShift: _augShift,
          onShiftChanged: (val) => setState(() => _augShift = val),
          augCrop: _augCrop,
          onCropChanged: (val) => setState(() => _augCrop = val),
          augNoise: _augNoise,
          onNoiseChanged: (val) => setState(() => _augNoise = val),
          onPrev: _prevStep,
          onNext: _nextStep,
        ),
        Step5EngineExecution(
          epochsController: _epochsController,
          batchSizeController: _batchSizeController,
          lrController: _lrController,
          dropoutController: _dropoutController,
          selectedArch: _selectedArch,
          selectedPooling: _selectedPooling,
          onPoolingChanged: (val) => setState(() => _selectedPooling = val ?? 'max'),
          selectedOptimizer: _selectedOptimizer,
          onOptimizerChanged: (val) => setState(() => _selectedOptimizer = val ?? 'adam'),
          onPrev: _prevStep,
          onExecute: _executeEngine,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E0),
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
            if (isDesktop) const Text('Computer Vision', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 14)),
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
                      _buildSidebarStep(1, 'DATASET DEF.', 'Phase 02'),
                      _buildSidebarLine(),
                      _buildSidebarStep(2, 'DATA INGESTION', 'Phase 03'),
                      _buildSidebarLine(),
                      _buildSidebarStep(3, 'PREPROCESSING', 'Phase 04'),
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
    Color color = isActive ? const Color(0xFF333333) : (isCompleted ? const Color(0xFFFFE0B2) : Colors.transparent);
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
        ),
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
