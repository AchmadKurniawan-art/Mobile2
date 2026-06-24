class ApiUserModel {
  final int id;
  final String name;
  final String email;

  ApiUserModel({required this.id, required this.name, required this.email});

  factory ApiUserModel.fromJson(Map<String, dynamic> json) {
    return ApiUserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}
