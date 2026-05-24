import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  const CategoryModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'iconCodePoint': icon.codePoint,
    'iconColor': iconColor.toARGB32(),
    'iconBgColor': iconBgColor.toARGB32(),
  };

  // Note: factory fromJson for CategoryModel would need specific logic for IconData
  // Since it's mostly used for static data, we might not need it for Firebase sync,
  // but toJson is provided for potential future use.
}