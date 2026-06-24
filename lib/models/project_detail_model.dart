class ProjectDetailModel {
  final int id;
  final String projectId;
  final String name;
  final String createdAt;
  final List<SystemModel> systems;

  ProjectDetailModel({
    required this.id,
    required this.projectId,
    required this.name,
    required this.createdAt,
    required this.systems,
  });

  factory ProjectDetailModel.fromJson(Map<String, dynamic> json) {
    var systemsList = json['systems'] as List? ?? [];
    List<SystemModel> systems =
        systemsList.map((i) => SystemModel.fromJson(i)).toList();

    return ProjectDetailModel(
      id: json['project']['id'] ?? 0,
      projectId: json['project']['project_id'] ?? '',
      name: json['project']['name'] ?? '',
      createdAt: json['project']['created_at'] ?? '',
      systems: systems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'project': {
        'id': id,
        'project_id': projectId,
        'name': name,
        'created_at': createdAt,
      },
      'systems': systems.map((s) => s.toJson()).toList(),
    };
  }
}

class SystemModel {
  final int id;
  final String name;
  final String modality;
  final String problemType;
  final String algorithm;
  final String createdAt;
  final Map<String, dynamic> metrics;
  final List<String> requiredFeatures;
  final Map<String, dynamic> encMappings;
  final String targetColumn;
  final String datasetName;
  final List<RunModel> runs;

  SystemModel({
    required this.id,
    required this.name,
    required this.modality,
    required this.problemType,
    required this.algorithm,
    required this.createdAt,
    required this.metrics,
    required this.requiredFeatures,
    required this.encMappings,
    required this.targetColumn,
    required this.datasetName,
    required this.runs,
  });

  factory SystemModel.fromJson(Map<String, dynamic> json) {
    var runsList = json['runs'] as List? ?? [];
    List<RunModel> runs = runsList.map((r) => RunModel.fromJson(r)).toList();

    List<String> features = [];
    if (json['required_features'] is List) {
      features = (json['required_features'] as List).map((e) => e.toString()).toList();
    }

    return SystemModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unnamed',
      modality: json['modality'] ?? 'Unknown',
      problemType: json['problem_type'] ?? '',
      algorithm: json['algorithm'] ?? 'Unknown',
      createdAt: json['created_at'] ?? '',
      metrics: json['metrics'] is Map ? Map<String, dynamic>.from(json['metrics']) : {},
      requiredFeatures: features,
      encMappings: json['enc_mappings'] is Map ? Map<String, dynamic>.from(json['enc_mappings']) : {},
      targetColumn: json['target_column'] ?? '',
      datasetName: json['dataset_name'] ?? '',
      runs: runs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'modality': modality,
      'problem_type': problemType,
      'algorithm': algorithm,
      'created_at': createdAt,
      'metrics': metrics,
      'required_features': requiredFeatures,
      'enc_mappings': encMappings,
      'target_column': targetColumn,
      'dataset_name': datasetName,
      'runs': runs.map((r) => r.toJson()).toList(),
    };
  }
}

class RunModel {
  final int runNumber;
  final String algorithm;
  final String coreMetric;
  final Map<String, dynamic> metrics;
  final Map<String, dynamic> hyperparameters;
  final bool isBest;
  final String createdAt;

  RunModel({
    required this.runNumber,
    required this.algorithm,
    required this.coreMetric,
    required this.metrics,
    required this.hyperparameters,
    required this.isBest,
    required this.createdAt,
  });

  factory RunModel.fromJson(Map<String, dynamic> json) {
    return RunModel(
      runNumber: json['run_number'] ?? 0,
      algorithm: json['algorithm'] ?? '',
      coreMetric: json['core_metric'] ?? '',
      metrics: json['metrics'] is Map ? Map<String, dynamic>.from(json['metrics']) : {},
      hyperparameters: json['hyperparameters'] is Map ? Map<String, dynamic>.from(json['hyperparameters']) : {},
      isBest: json['is_best'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'run_number': runNumber,
      'algorithm': algorithm,
      'core_metric': coreMetric,
      'metrics': metrics,
      'hyperparameters': hyperparameters,
      'is_best': isBest,
      'created_at': createdAt,
    };
  }
}

