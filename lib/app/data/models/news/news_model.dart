class NewsModel {
    final bool? success;
    final int? count;
    final List<Item>? items;

    NewsModel({
        this.success,
        this.count,
        this.items,
    });

    factory NewsModel.fromJson(Map<String, dynamic> json) => NewsModel(
        success: json["success"],
        count: json["count"],
        items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "count": count,
        "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
    };
}

class Item {
    final String? title;
    final String? link;
    final String? pubDate;
    final String? content;
    final String? contentSnippet;
    final String? guid;
    final DateTime? isoDate;

    Item({
        this.title,
        this.link,
        this.pubDate,
        this.content,
        this.contentSnippet,
        this.guid,
        this.isoDate,
    });

    factory Item.fromJson(Map<String, dynamic> json) => Item(
        title: json["title"],
        link: json["link"],
        pubDate: json["pubDate"],
        content: json["content"],
        contentSnippet: json["contentSnippet"],
        guid: json["guid"],
        isoDate: json["isoDate"] == null ? null : DateTime.parse(json["isoDate"]),
    );

    Map<String, dynamic> toJson() => {
        "title": title,
        "link": link,
        "pubDate": pubDate,
        "content": content,
        "contentSnippet": contentSnippet,
        "guid": guid,
        "isoDate": isoDate?.toIso8601String(),
    };
}