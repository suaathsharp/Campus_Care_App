import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../core/constants/app_colors.dart';

class CategoryData {
  CategoryData._();

  static final List<CategoryModel> categories = [
    CategoryModel(
      id: 'cat-hostel',
      title: 'Hostel Issues',
      description: 'Report water, electricity, or room maintenance issues.',
      icon: Icons.bed_rounded,
      iconColor: AppColors.hostelColor,
      iconBgColor: AppColors.hostelColor.withValues(alpha: 0.12),
    ),
    CategoryModel(
      id: 'cat-canteen',
      title: 'Canteen Issues',
      description: 'Report food quality, hygiene, or menu concerns.',
      icon: Icons.restaurant_rounded,
      iconColor: AppColors.canteenColor,
      iconBgColor: AppColors.canteenColor.withValues(alpha: 0.12),
    ),
    CategoryModel(
      id: 'cat-behavior',
      title: 'Behavior Issues',
      description: 'Report student misconduct or safety violations.',
      icon: Icons.shield_outlined,
      iconColor: AppColors.behaviorColor,
      iconBgColor: AppColors.behaviorColor.withValues(alpha: 0.12),
    ),
  ];
}