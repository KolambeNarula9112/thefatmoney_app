class SMSData {
  String sender;
  DateTime time;
  String body;

  SMSData({
    required this.sender,
    required this.time,
    required this.body,
  });

  factory SMSData.fromJson(Map<String, dynamic> json) => SMSData(
    sender: json["sender"],
    time: DateTime.parse(json["time"]),
    body: json["body"],
  );

  Map<String, dynamic> toJson() => {
    "sender": sender,
    "time": time.toIso8601String(),
    "body": body,
  };
}