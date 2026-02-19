import 'package:flutter/material.dart';

class ChipsList extends StatefulWidget {
  List<String> labels;
  Color color, textColor, selectedColor, selectedTextColor;
  double elevation, spacing, fontSize;
  EdgeInsetsGeometry chipPadding;
  int selected;
  final Function(int) notifyParent;

  ChipsList({
    super.key,
    required this.labels,
    required this.fontSize,
    required this.notifyParent,
    this.color = Colors.white,
    this.textColor = Colors.black,
    this.selectedColor = const Color(0XFF0069CA),
    this.selectedTextColor = Colors.white,
    this.chipPadding = const EdgeInsets.all(8),
    this.elevation = 6.0,
    this.spacing = 6.0,
    this.selected = 0,
  });

  @override
  State<ChipsList> createState() => _ChipsListState();
}

class _ChipsListState extends State<ChipsList> {
  String selected = '';

  @override
  void initState() {
    setState(() {
      selected = widget.labels[widget.selected];
    });
    super.initState();
  }

  Widget _buildChip(String label) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selected = label;
        });
        for (int i = 0; i < widget.labels.length; i++) {
          if (widget.labels[i] == label) {
            widget.notifyParent(i);
          }
        }
      },
      child: Chip(
        labelPadding: EdgeInsets.all(2),
        label: Text(
          label,
          style: TextStyle(
              color: selected == label
                  ? widget.selectedTextColor
                  : widget.textColor,
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w400),
        ),
        backgroundColor:
            selected == label ? widget.selectedColor : widget.color,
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
      children: <Widget>[for (var label in widget.labels) _buildChip(label)],
    );
  }
}
