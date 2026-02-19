import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/models/wallet/categories_model.dart';

class CategoryChips extends StatefulWidget {
  List<CategoryRow> categories;
  Color color, textColor, selectedColor, selectedTextColor;
  double elevation, spacing, fontSize;
  EdgeInsetsGeometry chipPadding;
  List<String>
      selectedIdentifiers; // Changed to List<String> for multiple selection
  List<String> categoryIdentifiers;
  final Function(List<String>)
      notifyParent; // Update function to handle multiple identifiers
  Set<String> selected;
  final Function(String) updateSelected;

  CategoryChips({
    super.key,
    required this.categories,
    required this.fontSize,
    required this.notifyParent,
    this.color = Colors.transparent,
    this.textColor = Colors.white,
    this.selectedColor = const Color(0XFF0069CA),
    this.selectedTextColor = Colors.white,
    this.chipPadding = const EdgeInsets.all(8),
    this.elevation = 6.0,
    this.spacing = 6.0,
    this.selectedIdentifiers = const [],
    required this.categoryIdentifiers,
    required this.selected,
    required this.updateSelected,
  });

  @override
  State<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<CategoryChips> {
  @override
  void initState() {
    super.initState();
  }

  Widget _buildChip(String label, String identifier) {
    return GestureDetector(
      onTap: () {
        widget.updateSelected(identifier);
        widget.notifyParent(widget.selected
            .toList()); // Notify parent with updated list of identifiers
      },
      child: label == ""
          ? const SizedBox()
          : Chip(
              labelPadding: const EdgeInsets.all(2),
              label: Text(
                label,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 12.0.sp,
                  color: widget.selected.contains(identifier)
                      ? widget.selectedTextColor
                      : widget.textColor,
                ),
              ),
              backgroundColor: widget.selected.contains(identifier)
                  ? widget.selectedColor
                  : widget.color,
              elevation: widget.elevation,
              shadowColor: Colors.grey[60],
              padding: widget.chipPadding,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: widget.spacing,
      runSpacing: 6.0,
      children: <Widget>[
        for (var category in widget.categories)
          _buildChip((category.name ?? ""), (category.identifier ?? ""))
      ],
    );
  }
}
