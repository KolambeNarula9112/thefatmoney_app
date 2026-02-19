class Circle {
  final String circleCode;
  final String circleName;

  Circle({required this.circleCode, required this.circleName});

  factory Circle.fromJson(Map<String, dynamic> json) {
    return Circle(
      circleCode: json['circlecode'] as String,
      circleName: json['circlename'] as String,
    );
  }
}
