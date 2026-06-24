import 'package:flutter/material.dart';

class ModuleModel {
  final String number;
  final String title;
  final String description;
  final double progress;
  final Color statusColor;
  final String? routeName;

  ModuleModel({
    required this.number,
    required this.title,
    required this.description,
    this.progress = 0.0,
    this.statusColor = Colors.grey,
    this.routeName,
  });
}
