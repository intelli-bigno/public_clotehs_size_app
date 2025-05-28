import 'package:flutter/material.dart';
import 'package:ddundddun/constants/app_categories.dart';

class ShoppingMallFilter extends StatelessWidget {
  final List<String> selectedFilters;
  final Function(String) onFilterToggle;
  final double height;
  final Color? backgroundColor;
  final EdgeInsets? padding;

  const ShoppingMallFilter({
    super.key,
    required this.selectedFilters,
    required this.onFilterToggle,
    this.height = 40,
    this.backgroundColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: backgroundColor ?? Colors.grey[200],
      padding: padding ?? const EdgeInsets.all(3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: AppCategories.shoppingMalls
            .map((mall) => _buildFilterCheckbox(mall))
            .toList(),
      ),
    );
  }

  Widget _buildFilterCheckbox(String label) {
    return Row(
      children: [
        Checkbox(
          value: selectedFilters.contains(label),
          onChanged: (value) => onFilterToggle(label),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}