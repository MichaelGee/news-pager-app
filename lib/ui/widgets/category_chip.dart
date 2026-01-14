import 'package:flutter/material.dart';
import '../../core/constants.dart';

/// Reusable category selection chip with Matrix theme
class CategoryChip extends StatelessWidget {
  final String category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.matrixGreen.withOpacity(0.1)
              : AppColors.surface,
          border: Border.all(
            color: isSelected ? AppColors.matrixGreen : AppColors.secondaryText,
            width: isSelected ? 2 : 1,
          ),
          borderRadius:
              BorderRadius.circular(0), // Sharp corners for Matrix theme
        ),
        child: Text(
          category.toUpperCase(),
          style: TextStyle(
            color: isSelected ? AppColors.matrixGreen : AppColors.secondaryText,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
