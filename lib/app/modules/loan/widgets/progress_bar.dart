import 'package:flutter/material.dart';

class StepProgressIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const StepProgressIndicator({
    Key? key,
    required this.currentStep,
    this.totalSteps = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 4.0),
            height: 5.0,
            decoration: BoxDecoration(
              color: index < currentStep ? Colors.blue : Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        );
      }),
    );
  }
}