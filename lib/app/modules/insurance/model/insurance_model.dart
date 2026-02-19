import 'package:flutter/material.dart';

class InsuranceCompany {
  final String name;
  final String fullName;
  final String description;
  final String logoAssetPath;
  final Color color;

  InsuranceCompany({
    required this.name,
    required this.fullName,
    required this.description,
    required this.logoAssetPath,
    required this.color,
  });
}
