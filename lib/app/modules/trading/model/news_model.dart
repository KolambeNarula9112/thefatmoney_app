class TopStoriesModel {
  String? title;
  String? source;
  String? link;
  String? description;
  String? publishedDate;
  String? publishedTime;

  TopStoriesModel({
    this.title,
    this.source,
    this.link,
    this.description,
    this.publishedDate,
    this.publishedTime,
  });

  factory TopStoriesModel.fromJson(Map<String, dynamic> json) =>
      TopStoriesModel(
        title: json["title"],
        source: json["source"],
        link: json["link"],
        description: json["description"],
        publishedDate: json["publishedDate"],
        publishedTime: json["publishedTime"],
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "source": source,
        "link": link,
        "description": description,
        "publishedDate": publishedDate,
        "publishedTime": publishedTime,
      };
}
