import 'package:flutter/cupertino.dart';

class DynamicField {
  final String key;
  final String value;
  final bool isOptional;
  final TextEditingController controller;
  String? errorMessage;
  List<String>? options;
  String? selectedValue;

  DynamicField({
    required this.key,
    required this.value,
    required this.isOptional,
    this.errorMessage,
    this.options,
    this.selectedValue,
  }) : controller = TextEditingController();

  factory DynamicField.fromJson(Map<String, dynamic> json) {
    final String value = json['Value'] ?? '';
    final String data = json['data'] ?? '';
    List<String>? options;
    String? selectedValue;

    if (data.isNotEmpty && data.contains(',')) {
      options = data.split(',').map((e) => e.trim()).toList();
      selectedValue = null; 
    }

    return DynamicField(
      key: json['Key'] ?? '',
      value: value,
      isOptional: json['isOptional']?.toString().toLowerCase() == 'true',
      options: options,
      selectedValue: selectedValue,
    );
  }
}