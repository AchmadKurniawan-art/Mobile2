class ProjectModel {
  final int id;
  final String projectId; // ID unik (seperti XDORP di gambar)
  final String projectName;
  final String createdDate;

  ProjectModel({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.createdDate,
  });

  /// Parse from local storage JSON format
  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] ?? 0,
      projectId: json['project_id'] ?? '', 
      projectName: json['nama_sistem'] ?? json['project_name'] ?? 'Untitled Project',
      createdDate: json['tanggal'] ?? json['created_at'] ?? '',
    );
  }

  /// Parse from Django API response format
  factory ProjectModel.fromApiJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['created_at_timestamp'] ?? 0,
      projectId: json['project_id'] ?? '',
      projectName: json['name'] ?? 'Untitled Project',
      createdDate: json['created_at_formatted'] ?? json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'project_name': projectName,
      'created_at': createdDate,
    };
  }
}

